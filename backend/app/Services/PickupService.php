<?php

namespace App\Services;

use App\Enums\ImageType;
use App\Enums\PickupStatus;
use App\Enums\UserRole;
use App\Enums\UserStatus;
use App\Enums\VerificationStatus;
use App\Exceptions\BusinessRuleException;
use App\Models\Category;
use App\Models\CollectionRecord;
use App\Models\PickupAssignment;
use App\Models\PickupImage;
use App\Models\PickupRequest;
use App\Models\PickupStatusHistory;
use App\Models\User;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;

/**
 * All pickup state changes go through here so every transition is validated,
 * logged in pickup_status_histories and wrapped in a DB transaction.
 */
class PickupService
{
    public function __construct(
        private readonly RewardService $rewards,
        private readonly NotificationService $notifications,
    ) {}

    /**
     * @param  array{collection_address:string, latitude?:float, longitude?:float, preferred_date:string,
     *               preferred_time:string, notes?:string, items:list<array{category_id:int, estimated_weight:float}>,
     *               images?:list<string>}  $data
     */
    public function create(User $member, array $data): PickupRequest
    {
        $pickup = DB::transaction(function () use ($member, $data) {
            $pickup = new PickupRequest(Arr::except($data, ['items', 'images']));
            $pickup->user_id = $member->id;
            $pickup->status = PickupStatus::Pending;
            $pickup->estimated_weight = $this->totalEstimated($data['items']);
            // Temporary unique code; replaced with the id-based code below.
            $pickup->request_code = 'TMP-'.bin2hex(random_bytes(8));
            $pickup->save();

            $pickup->request_code = sprintf('EC-%05d', $pickup->id);
            $pickup->save();

            $this->syncItems($pickup, $data['items']);
            $this->addImages($pickup, $data['images'] ?? [], ImageType::RecyclableMaterial);
            $this->log($pickup, PickupStatus::Pending, $member, 'Request submitted');

            return $pickup;
        });

        $this->notifications->notify($member, 'Pickup request submitted',
            "Your request {$pickup->request_code} is waiting for approval.", 'pickup', $pickup);
        $this->notifications->notifyAdmins('New pickup request',
            "{$member->name} submitted {$pickup->request_code}.", 'pickup', $pickup);

        return $pickup;
    }

    /** Owner edits — only while the request is still pending. */
    public function update(PickupRequest $pickup, array $data): PickupRequest
    {
        return DB::transaction(function () use ($pickup, $data) {
            $pickup = $this->lock($pickup);
            if (! $pickup->status->editable()) {
                throw new BusinessRuleException("Only pending requests can be edited (current status: {$pickup->status->value}).");
            }

            $pickup->fill(Arr::except($data, ['items', 'images']));
            if (array_key_exists('items', $data)) {
                $pickup->estimated_weight = $this->totalEstimated($data['items']);
                $pickup->items()->delete();
                $this->syncItems($pickup, $data['items']);
            }
            if (array_key_exists('images', $data)) {
                $pickup->images()->where('image_type', ImageType::RecyclableMaterial->value)->delete();
                $this->addImages($pickup, $data['images'], ImageType::RecyclableMaterial);
            }
            $pickup->save();

            return $pickup;
        });
    }

    /**
     * Generic status endpoint: approve / reject / cancel only.
     * Who may request which target is decided by PickupRequestPolicy::changeStatus;
     * this method enforces which *current* statuses allow the move.
     */
    public function changeStatus(PickupRequest $pickup, PickupStatus $to, User $actor, ?string $reason = null): PickupRequest
    {
        $pickup = DB::transaction(function () use ($pickup, $to, $actor, $reason) {
            $pickup = $this->lock($pickup);
            $from = $pickup->status;

            $allowedFrom = match ($to) {
                PickupStatus::Approved => [PickupStatus::Pending],
                PickupStatus::Rejected => $actor->isOperator()
                    ? [PickupStatus::Assigned]
                    : [PickupStatus::Pending, PickupStatus::Approved, PickupStatus::Assigned],
                PickupStatus::Cancelled => $actor->isMember()
                    ? [PickupStatus::Pending, PickupStatus::Approved]
                    : [PickupStatus::Pending, PickupStatus::Approved, PickupStatus::Assigned],
                default => throw new BusinessRuleException(
                    "Status '{$to->value}' cannot be set directly; use the assign, collect or verify endpoint.", 422
                ),
            };

            if (! in_array($from, $allowedFrom, true)) {
                throw new BusinessRuleException("Cannot change a {$from->value} request to {$to->value}.");
            }
            if ($to === PickupStatus::Rejected && blank($reason)) {
                throw new BusinessRuleException('A reason is required when rejecting a request.', 422);
            }

            $pickup->status = $to;
            $pickup->status_reason = in_array($to, [PickupStatus::Rejected, PickupStatus::Cancelled], true) ? $reason : null;
            $pickup->save();
            $this->log($pickup, $to, $actor, $reason);

            return $pickup;
        });

        $message = match ($to) {
            PickupStatus::Approved => "Your request {$pickup->request_code} was approved. An operator will be assigned soon.",
            PickupStatus::Rejected => "Your request {$pickup->request_code} was rejected".($reason ? ": {$reason}" : '.'),
            PickupStatus::Cancelled => "Request {$pickup->request_code} was cancelled.",
        };
        if (! $pickup->isOwnedBy($actor)) {
            $this->notifications->notify($pickup->user_id, 'Pickup '.$to->label(), $message, 'pickup', $pickup);
        }
        if ($actor->isOperator() || ($actor->isMember() && $to === PickupStatus::Cancelled)) {
            $this->notifications->notifyAdmins('Pickup '.$to->label(), "{$actor->name}: {$pickup->request_code} → {$to->value}".($reason ? " ({$reason})" : ''), 'pickup', $pickup);
        }

        return $pickup;
    }

    /** Admin assigns (or re-assigns) an operator. */
    public function assign(PickupRequest $pickup, User $operator, User $admin): PickupRequest
    {
        if ($operator->role !== UserRole::Operator || $operator->status !== UserStatus::Active) {
            throw new BusinessRuleException('The selected user is not an active operator.', 422);
        }

        $previousOperatorId = $pickup->assignment?->operator_id;

        $pickup = DB::transaction(function () use ($pickup, $operator, $admin) {
            $pickup = $this->lock($pickup);
            if (! in_array($pickup->status, [PickupStatus::Approved, PickupStatus::Assigned], true)) {
                throw new BusinessRuleException("Only approved requests can be assigned (current status: {$pickup->status->value}).");
            }

            $assignment = PickupAssignment::firstOrNew(['pickup_request_id' => $pickup->id]);
            $assignment->pickup_request_id = $pickup->id;
            $assignment->operator_id = $operator->id;
            $assignment->assigned_by = $admin->id;
            $assignment->assigned_at = now();
            $assignment->save();

            $pickup->status = PickupStatus::Assigned;
            $pickup->save();
            $this->log($pickup, PickupStatus::Assigned, $admin, "Assigned to {$operator->name}");

            return $pickup;
        });

        $this->notifications->notify($operator, 'New collection job',
            "You have been assigned {$pickup->request_code} on {$pickup->preferred_date->format('d M Y')} ({$pickup->preferred_time}).", 'assignment', $pickup);
        if ($previousOperatorId && $previousOperatorId !== $operator->id) {
            $this->notifications->notify($previousOperatorId, 'Job reassigned',
                "{$pickup->request_code} has been reassigned to another operator.", 'assignment', $pickup);
        }
        $this->notifications->notify($pickup->user_id, 'Operator assigned',
            "{$operator->name} will collect {$pickup->request_code}.", 'pickup', $pickup);

        return $pickup;
    }

    /**
     * Assigned operator records the collection. Weights per category may be
     * given explicitly; otherwise the total is split by the declared estimates.
     *
     * @param  array{actual_weight?:float, items?:list<array{category_id:int, actual_weight:float}>,
     *               verification_notes?:string, verification_image?:string}  $data
     */
    public function collect(PickupRequest $pickup, User $operator, array $data): CollectionRecord
    {
        $record = DB::transaction(function () use ($pickup, $operator, $data) {
            $pickup = $this->lock($pickup);
            if ($pickup->status !== PickupStatus::Assigned) {
                throw new BusinessRuleException("Only assigned requests can be marked as collected (current status: {$pickup->status->value}).");
            }

            $total = $this->applyActualWeights($pickup, $data);

            $record = new CollectionRecord([
                'collected_at' => now(),
                'actual_weight' => $total,
                'verification_notes' => $data['verification_notes'] ?? null,
                'verification_image' => $data['verification_image'] ?? null,
            ]);
            $record->operator_id = $operator->id;
            $record->pickup_request_id = $pickup->id;
            $record->verification_status = VerificationStatus::Pending;
            $record->save();

            if (! empty($data['verification_image'])) {
                $this->addImages($pickup, [$data['verification_image']], ImageType::CollectionVerification);
            }

            $pickup->actual_weight = $total;
            $pickup->status = PickupStatus::Collected;
            $pickup->save();
            $this->log($pickup, PickupStatus::Collected, $operator, sprintf('Collected %.2f kg', $total));

            return $record;
        });

        $pickup->refresh();
        $this->notifications->notify($pickup->user_id, 'Materials collected',
            sprintf('%s collected %.2f kg for %s. Points are credited after verification.', $operator->name, $record->actual_weight, $pickup->request_code),
            'pickup', $pickup);
        $this->notifications->notifyAdmins('Collection awaiting verification',
            "{$pickup->request_code} was collected by {$operator->name}.", 'verification', $pickup);

        return $record;
    }

    /**
     * Admin verifies a collection record. Approval moves the pickup to
     * verified, awards points exactly once, then completes it — all atomically.
     */
    public function verify(CollectionRecord $record, User $admin, VerificationStatus $decision, ?string $notes = null): CollectionRecord
    {
        $points = 0;

        $record = DB::transaction(function () use ($record, $admin, $decision, $notes, &$points) {
            /** @var CollectionRecord $record */
            $record = CollectionRecord::whereKey($record->id)->lockForUpdate()->firstOrFail();
            $pickup = $this->lock($record->pickupRequest);

            if ($record->verification_status !== VerificationStatus::Pending || $pickup->status !== PickupStatus::Collected) {
                throw new BusinessRuleException('This collection has already been verified.');
            }
            if ($decision === VerificationStatus::Pending) {
                throw new BusinessRuleException('Decision must be approved or rejected.', 422);
            }
            if ($decision === VerificationStatus::Rejected && blank($notes)) {
                throw new BusinessRuleException('Notes are required when rejecting a collection.', 422);
            }

            $record->verification_status = $decision;
            $record->verified_by = $admin->id;
            $record->verified_at = now();
            if (filled($notes)) {
                $record->verification_notes = trim(($record->verification_notes ? $record->verification_notes."\n" : '').'Admin: '.$notes);
            }
            $record->save();

            if ($decision === VerificationStatus::Rejected) {
                $pickup->status = PickupStatus::Rejected;
                $pickup->status_reason = $notes;
                $pickup->save();
                $this->log($pickup, PickupStatus::Rejected, $admin, 'Verification rejected: '.$notes);

                return $record;
            }

            $pickup->status = PickupStatus::Verified;
            $pickup->save();
            $this->log($pickup, PickupStatus::Verified, $admin, $notes ?: 'Collection verified');

            $tx = $this->rewards->awardForPickup($pickup);
            $points = $tx?->points ?? 0;

            $pickup->status = PickupStatus::Completed;
            $pickup->save();
            $this->log($pickup, PickupStatus::Completed, $admin, "{$points} points credited");

            return $record;
        });

        $pickup = $record->pickupRequest()->first();
        if ($decision === VerificationStatus::Approved) {
            $this->notifications->notify($pickup->user_id, 'Points credited',
                "{$pickup->request_code} was verified. +{$points} points added to your balance.", 'reward', $pickup);
        } else {
            $this->notifications->notify($pickup->user_id, 'Collection not verified',
                "{$pickup->request_code} could not be verified: {$notes}", 'pickup', $pickup);
        }
        $this->notifications->notify($record->operator_id, 'Collection '.($decision === VerificationStatus::Approved ? 'verified' : 'rejected'),
            "{$pickup->request_code} verification: {$decision->value}.", 'verification', $pickup);

        return $record;
    }

    // ---------------------------------------------------------------------

    private function lock(PickupRequest $pickup): PickupRequest
    {
        return PickupRequest::whereKey($pickup->id)->lockForUpdate()->firstOrFail();
    }

    private function totalEstimated(array $items): float
    {
        $total = round(array_sum(array_column($items, 'estimated_weight')), 2);
        $min = (float) config('ecocollect.min_pickup_kg');
        if ($total < $min) {
            throw new BusinessRuleException("Doorstep pickups need at least {$min} kg in total.", 422);
        }

        return $total;
    }

    private function syncItems(PickupRequest $pickup, array $items): void
    {
        $active = Category::active()->whereIn('id', array_column($items, 'category_id'))->pluck('id')->all();
        foreach ($items as $item) {
            if (! in_array((int) $item['category_id'], $active, true)) {
                throw new BusinessRuleException('Category '.$item['category_id'].' is not accepted at the moment.', 422);
            }
            $pickup->items()->create([
                'category_id' => $item['category_id'],
                'estimated_weight' => $item['estimated_weight'],
            ]);
        }
    }

    private function addImages(PickupRequest $pickup, array $urls, ImageType $type): void
    {
        foreach ($urls as $url) {
            $pickup->images()->save(new PickupImage(['image_url' => $url, 'image_type' => $type]));
        }
    }

    /** Sets pickup_items.actual_weight and returns the total. */
    private function applyActualWeights(PickupRequest $pickup, array $data): float
    {
        $items = $pickup->items()->get();
        $max = (float) config('ecocollect.max_pickup_kg');

        if (! empty($data['items'])) {
            $given = collect($data['items'])->keyBy(fn ($i) => (int) $i['category_id']);
            $unknown = $given->keys()->diff($items->pluck('category_id'));
            if ($unknown->isNotEmpty()) {
                throw new BusinessRuleException('Category '.$unknown->first().' is not part of this request.', 422);
            }
            foreach ($items as $item) {
                $item->actual_weight = round((float) ($given[$item->category_id]['actual_weight'] ?? 0), 2);
                $item->save();
            }
            $total = round($items->sum('actual_weight'), 2);
        } else {
            $total = round((float) $data['actual_weight'], 2);
            $estimated = $items->sum('estimated_weight') ?: 1;
            $remaining = $total;
            foreach ($items->values() as $index => $item) {
                $share = $index === $items->count() - 1
                    ? $remaining
                    : round($total * $item->estimated_weight / $estimated, 2);
                $remaining = round($remaining - $share, 2);
                $item->actual_weight = $share;
                $item->save();
            }
        }

        if ($total <= 0 || $total > $max) {
            throw new BusinessRuleException("Actual weight must be between 0.01 and {$max} kg.", 422);
        }

        return $total;
    }

    private function log(PickupRequest $pickup, PickupStatus $status, ?User $actor, ?string $note = null): void
    {
        $history = new PickupStatusHistory(['status' => $status, 'changed_by' => $actor?->id, 'note' => $note]);
        $history->pickup_request_id = $pickup->id;
        $history->created_at = now();
        $history->save();
    }
}
