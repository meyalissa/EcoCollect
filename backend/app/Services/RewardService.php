<?php

namespace App\Services;

use App\Enums\PickupStatus;
use App\Enums\RedemptionStatus;
use App\Enums\TransactionType;
use App\Exceptions\BusinessRuleException;
use App\Models\PickupItem;
use App\Models\PickupRequest;
use App\Models\Reward;
use App\Models\RewardRedemption;
use App\Models\RewardTransaction;
use App\Models\User;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Facades\DB;

class RewardService
{
    public function __construct(private readonly NotificationService $notifications) {}

    public function balance(User $user): int
    {
        return (int) RewardTransaction::where('user_id', $user->id)->sum('points');
    }

    /** Points for a pickup: Σ (verified kg × category points_per_kg), rounded. */
    public function calculatePoints(PickupRequest $pickup): int
    {
        $pickup->loadMissing('items.category');

        return (int) round($pickup->items->sum(
            fn (PickupItem $i) => (float) $i->actual_weight * $i->category->points_per_kg
        ));
    }

    /**
     * Award points for a verified pickup. Idempotent: a second call returns the
     * existing transaction instead of awarding again (also enforced by the
     * unique index on reward_transactions(pickup_request_id, transaction_type)).
     *
     * Must be called inside the verification transaction.
     */
    public function awardForPickup(PickupRequest $pickup): ?RewardTransaction
    {
        if ($pickup->status !== PickupStatus::Verified) {
            throw new BusinessRuleException('Points can only be awarded after the collection is verified.');
        }

        $existing = RewardTransaction::where('pickup_request_id', $pickup->id)
            ->where('transaction_type', TransactionType::Earned->value)
            ->first();
        if ($existing) {
            return $existing;
        }

        $points = $this->calculatePoints($pickup);
        if ($points <= 0) {
            return null;
        }

        $tx = new RewardTransaction;
        $tx->user_id = $pickup->user_id;
        $tx->pickup_request_id = $pickup->id;
        $tx->transaction_type = TransactionType::Earned;
        $tx->points = $points;
        $tx->description = sprintf('Verified collection %s (%.2f kg)', $pickup->request_code, $pickup->actual_weight);

        try {
            $tx->save();
        } catch (UniqueConstraintViolationException) {
            throw new BusinessRuleException('Points have already been awarded for this pickup.');
        }

        return $tx;
    }

    /**
     * Redeem a reward. Locks the member and reward rows so concurrent
     * redemptions cannot overspend points or stock.
     */
    public function redeem(User $user, Reward $reward): RewardRedemption
    {
        $redemption = DB::transaction(function () use ($user, $reward) {
            User::whereKey($user->id)->lockForUpdate()->first();
            /** @var Reward $reward */
            $reward = Reward::whereKey($reward->id)->lockForUpdate()->firstOrFail();

            if (! $reward->isAvailable()) {
                throw new BusinessRuleException('This reward is not available.', 409);
            }

            $balance = $this->balance($user);
            if ($balance < $reward->points_required) {
                throw new BusinessRuleException(
                    "Insufficient points: you have {$balance}, this reward needs {$reward->points_required}.", 422
                );
            }

            $reward->decrement('quantity_available');

            $redemption = new RewardRedemption;
            $redemption->user_id = $user->id;
            $redemption->reward_id = $reward->id;
            $redemption->points_used = $reward->points_required;
            $redemption->voucher_code = $this->voucherCode();
            $redemption->status = RedemptionStatus::Issued;
            $redemption->redeemed_at = now();
            $redemption->save();

            $tx = new RewardTransaction;
            $tx->user_id = $user->id;
            $tx->reward_redemption_id = $redemption->id;
            $tx->transaction_type = TransactionType::Redeemed;
            $tx->points = -$reward->points_required;
            $tx->description = 'Redeemed '.$reward->reward_name;
            $tx->save();

            return $redemption;
        });

        $this->notifications->notify(
            $user,
            'Reward redeemed',
            "You redeemed {$reward->reward_name}. Voucher code: {$redemption->voucher_code}.",
            'reward'
        );

        return $redemption->load('reward');
    }

    /** Manual correction / bonus (positive or negative). Never takes a balance below zero. */
    public function adjust(User $user, int $points, string $description): RewardTransaction
    {
        return DB::transaction(function () use ($user, $points, $description) {
            User::whereKey($user->id)->lockForUpdate()->first();
            if ($points === 0) {
                throw new BusinessRuleException('Adjustment must not be zero.', 422);
            }
            if ($this->balance($user) + $points < 0) {
                throw new BusinessRuleException('Adjustment would make the balance negative.', 422);
            }

            $tx = new RewardTransaction;
            $tx->user_id = $user->id;
            $tx->transaction_type = TransactionType::Adjustment;
            $tx->points = $points;
            $tx->description = $description;
            $tx->save();

            return $tx;
        });
    }

    private function voucherCode(): string
    {
        $alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
        do {
            $code = 'ECO-';
            for ($i = 0; $i < 8; $i++) {
                $code .= $alphabet[random_int(0, strlen($alphabet) - 1)];
            }
        } while (RewardRedemption::where('voucher_code', $code)->exists());

        return $code;
    }
}
