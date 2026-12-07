<?php

namespace App\Http\Controllers\Api;

use App\Enums\PickupStatus;
use App\Exceptions\BusinessRuleException;
use App\Http\Controllers\Controller;
use App\Http\Requests\AssignPickupRequest;
use App\Http\Requests\CollectPickupRequest;
use App\Http\Requests\StorePickupRequest;
use App\Http\Requests\UpdatePickupRequest;
use App\Http\Requests\UpdatePickupStatusRequest;
use App\Http\Resources\CollectionRecordResource;
use App\Http\Resources\PickupRequestResource;
use App\Models\PickupRequest;
use App\Models\User;
use App\Services\PickupService;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class PickupRequestController extends Controller
{
    public const DETAIL_RELATIONS = [
        'user', 'items.category', 'images', 'assignment.operator',
        'collectionRecord.operator', 'statusHistories', 'rewardTransactions',
    ];

    private const LIST_RELATIONS = ['user', 'items.category', 'assignment.operator', 'rewardTransactions'];

    public function __construct(private readonly PickupService $pickups) {}

    /**
     * Admin: all requests (filters: status, user_id, operator_id, search, from, to).
     * Member: own requests only. Operator: requests assigned to them.
     */
    public function index(Request $request): JsonResponse
    {
        $request->validate([
            'status' => ['nullable', 'string'],
            'user_id' => ['nullable', 'integer'],
            'operator_id' => ['nullable', 'integer'],
            'search' => ['nullable', 'string', 'max:100'],
            'from' => ['nullable', 'date_format:Y-m-d'],
            'to' => ['nullable', 'date_format:Y-m-d'],
        ]);
        $statuses = array_filter(explode(',', (string) $request->query('status')));
        foreach ($statuses as $s) {
            if (! in_array($s, PickupStatus::values(), true)) {
                return $this->validationError('status', "Unknown status '{$s}'.");
            }
        }

        $user = $request->user();
        $query = PickupRequest::query()->with(self::LIST_RELATIONS);
        $this->scopeFor($query, $user);

        $query
            ->when($statuses, fn ($q) => $q->whereIn('status', $statuses))
            ->when($user->isAdmin() && $request->query('user_id'), fn ($q) => $q->where('user_id', $request->query('user_id')))
            ->when($user->isAdmin() && $request->query('operator_id'), fn ($q) => $q->whereHas('assignment',
                fn ($a) => $a->where('operator_id', $request->query('operator_id'))))
            ->when($request->query('search'), fn ($q, $s) => $q->where(fn ($w) => $w
                ->where('request_code', 'like', "%{$s}%")->orWhere('collection_address', 'like', "%{$s}%")))
            ->when($request->query('from'), fn ($q, $d) => $q->whereDate('preferred_date', '>=', $d))
            ->when($request->query('to'), fn ($q, $d) => $q->whereDate('preferred_date', '<=', $d))
            ->orderByDesc('created_at')->orderByDesc('id');

        return $this->paginated($query->paginate($this->perPage()), PickupRequestResource::class);
    }

    public function store(StorePickupRequest $request): JsonResponse
    {
        $this->authorize('create', PickupRequest::class);
        $pickup = $this->pickups->create($request->user(), $request->validated());

        return $this->created($this->detail($pickup), 'Pickup request submitted.');
    }

    public function show(PickupRequest $pickup): JsonResponse
    {
        $this->authorize('view', $pickup);

        return $this->ok($this->detail($pickup));
    }

    public function update(UpdatePickupRequest $request, PickupRequest $pickup): JsonResponse
    {
        $this->authorize('update', $pickup);
        $pickup = $this->pickups->update($pickup, $request->validated());

        return $this->ok($this->detail($pickup), 'Pickup request updated.');
    }

    public function updateStatus(UpdatePickupStatusRequest $request, PickupRequest $pickup): JsonResponse
    {
        $to = PickupStatus::from($request->validated('status'));
        $this->authorize('changeStatus', [$pickup, $to]);

        $pickup = $this->pickups->changeStatus($pickup, $to, $request->user(), $request->validated('reason'));

        return $this->ok($this->detail($pickup), "Pickup request {$to->value}.");
    }

    public function destroy(Request $request, PickupRequest $pickup): JsonResponse
    {
        $this->authorize('delete', $pickup);

        $deletable = $request->user()->isAdmin()
            ? [PickupStatus::Pending, PickupStatus::Cancelled, PickupStatus::Rejected]
            : [PickupStatus::Pending, PickupStatus::Cancelled];
        if (! in_array($pickup->status, $deletable, true) || $pickup->collectionRecord()->exists()) {
            throw new BusinessRuleException("A {$pickup->status->value} request cannot be deleted. Cancel it instead.");
        }

        $pickup->delete();

        return $this->ok(null, 'Pickup request deleted.');
    }

    public function assign(AssignPickupRequest $request, PickupRequest $pickup): JsonResponse
    {
        $this->authorize('assign', PickupRequest::class);
        $operator = User::findOrFail($request->validated('operator_id'));

        $pickup = $this->pickups->assign($pickup, $operator, $request->user());

        return $this->ok($this->detail($pickup), "Assigned to {$operator->name}.");
    }

    public function collect(CollectPickupRequest $request, PickupRequest $pickup): JsonResponse
    {
        $this->authorize('collect', $pickup);
        $record = $this->pickups->collect($pickup, $request->user(), $request->validated());

        return $this->ok([
            'pickup' => $this->detail($pickup),
            'collection' => (new CollectionRecordResource($record->load('operator', 'pickupRequest')))->resolve($request),
        ], 'Collection recorded. Awaiting admin verification.');
    }

    // ---------------------------------------------------------------------

    public static function scopeFor(Builder $query, User $user): Builder
    {
        return match (true) {
            $user->isAdmin() => $query,
            $user->isOperator() => $query->whereHas('assignment', fn ($a) => $a->where('operator_id', $user->id)),
            default => $query->where('user_id', $user->id),
        };
    }

    private function detail(PickupRequest $pickup): array
    {
        return (new PickupRequestResource($pickup->fresh(self::DETAIL_RELATIONS)))->resolve(request());
    }

    private function validationError(string $field, string $message): JsonResponse
    {
        return response()->json([
            'success' => false,
            'message' => $message,
            'data' => null,
            'errors' => [$field => [$message]],
        ], 422);
    }
}
