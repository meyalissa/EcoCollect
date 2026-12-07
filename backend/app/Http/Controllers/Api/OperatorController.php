<?php

namespace App\Http\Controllers\Api;

use App\Enums\PickupStatus;
use App\Enums\UserRole;
use App\Http\Controllers\Controller;
use App\Http\Resources\PickupRequestResource;
use App\Http\Resources\UserResource;
use App\Models\PickupRequest;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpKernel\Exception\AccessDeniedHttpException;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

class OperatorController extends Controller
{
    /** Admin: operators with workload counts (for the assign dialog). */
    public function index(Request $request): JsonResponse
    {
        $operators = User::where('role', UserRole::Operator->value)
            ->when($request->query('status'), fn ($q, $s) => $q->where('status', $s))
            ->withCount([
                'assignments as active_jobs_count' => fn ($q) => $q->whereHas('pickupRequest',
                    fn ($p) => $p->where('status', PickupStatus::Assigned->value)),
                'collectionRecords as completed_jobs_count',
            ])
            ->orderBy('name')
            ->get();

        return $this->ok(UserResource::collection($operators)->resolve($request));
    }

    /** Admin or the operator themself. Filter: ?status=assigned,collected */
    public function assignments(Request $request, User $operator): JsonResponse
    {
        $this->ensureCanSee($request->user(), $operator);

        $statuses = array_filter(explode(',', (string) $request->query('status')));
        $jobs = PickupRequest::query()
            ->with(['user', 'items.category', 'assignment.operator', 'rewardTransactions'])
            ->whereHas('assignment', fn ($a) => $a->where('operator_id', $operator->id))
            ->when($statuses, fn ($q) => $q->whereIn('status', $statuses))
            ->orderBy('preferred_date')
            ->orderBy('id')
            ->paginate($this->perPage());

        return $this->paginated($jobs, PickupRequestResource::class);
    }

    public function assignment(Request $request, User $operator, PickupRequest $pickup): JsonResponse
    {
        $this->ensureCanSee($request->user(), $operator);
        if ($pickup->assignment?->operator_id !== $operator->id) {
            throw new NotFoundHttpException('This pickup is not assigned to that operator.');
        }

        return $this->ok((new PickupRequestResource($pickup->load(PickupRequestController::DETAIL_RELATIONS)))->resolve($request));
    }

    private function ensureCanSee(User $actor, User $operator): void
    {
        if ($operator->role !== UserRole::Operator) {
            throw new NotFoundHttpException('Operator not found.');
        }
        if (! $actor->isAdmin() && $actor->id !== $operator->id) {
            throw new AccessDeniedHttpException('You can only view your own assignments.');
        }
    }
}
