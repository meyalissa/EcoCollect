<?php

namespace App\Http\Controllers\Api;

use App\Enums\VerificationStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\VerifyCollectionRequest;
use App\Http\Resources\CollectionRecordResource;
use App\Http\Resources\PickupRequestResource;
use App\Models\CollectionRecord;
use App\Services\PickupService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpKernel\Exception\AccessDeniedHttpException;

class CollectionController extends Controller
{
    /** Admin: all records. Operator: their own. Filter: ?verification_status=pending */
    public function index(Request $request): JsonResponse
    {
        $request->validate(['verification_status' => ['nullable', Rule::in(VerificationStatus::values())]]);
        $user = $request->user();

        $records = CollectionRecord::query()
            ->with(['operator', 'pickupRequest'])
            ->when($user->isOperator(), fn ($q) => $q->where('operator_id', $user->id))
            ->when($request->query('verification_status'), fn ($q, $s) => $q->where('verification_status', $s))
            ->orderByDesc('collected_at')->orderByDesc('id')
            ->paginate($this->perPage());

        return $this->paginated($records, CollectionRecordResource::class);
    }

    public function show(Request $request, CollectionRecord $collection): JsonResponse
    {
        $user = $request->user();
        if ($user->isOperator() && $collection->operator_id !== $user->id) {
            throw new AccessDeniedHttpException('You can only view your own collections.');
        }

        return $this->ok([
            ...(new CollectionRecordResource($collection->load(['operator', 'pickupRequest'])))->resolve($request),
            'pickup' => (new PickupRequestResource($collection->pickupRequest->load(PickupRequestController::DETAIL_RELATIONS)))->resolve($request),
        ]);
    }

    public function verify(VerifyCollectionRequest $request, CollectionRecord $collection, PickupService $pickups): JsonResponse
    {
        $decision = VerificationStatus::from($request->validated('decision'));
        $record = $pickups->verify($collection, $request->user(), $decision, $request->validated('notes'));
        $pickup = $record->pickupRequest()->first()->load(PickupRequestController::DETAIL_RELATIONS);

        return $this->ok([
            'collection' => (new CollectionRecordResource($record->load(['operator', 'pickupRequest'])))->resolve($request),
            'pickup' => (new PickupRequestResource($pickup))->resolve($request),
        ], $decision === VerificationStatus::Approved
            ? 'Collection verified and points credited.'
            : 'Collection rejected. No points awarded.');
    }
}
