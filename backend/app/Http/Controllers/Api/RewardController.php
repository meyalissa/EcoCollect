<?php

namespace App\Http\Controllers\Api;

use App\Enums\RecordStatus;
use App\Enums\RewardType;
use App\Enums\TransactionType;
use App\Exceptions\BusinessRuleException;
use App\Http\Controllers\Controller;
use App\Http\Resources\RewardRedemptionResource;
use App\Http\Resources\RewardResource;
use App\Http\Resources\RewardTransactionResource;
use App\Models\Reward;
use App\Models\User;
use App\Rules\ImageReference;
use App\Services\RewardService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpKernel\Exception\AccessDeniedHttpException;

class RewardController extends Controller
{
    public function __construct(private readonly RewardService $rewards) {}

    /** Public catalogue. ?type=merchandise ; admins: ?status=all */
    public function index(Request $request): JsonResponse
    {
        $request->validate(['type' => ['nullable', Rule::in(RewardType::values())]]);
        $includeInactive = $request->user()?->isAdmin() && $request->query('status') === 'all';

        $rewards = Reward::query()
            ->when(! $includeInactive, fn ($q) => $q->active())
            ->when($request->query('type'), fn ($q, $t) => $q->where('reward_type', $t))
            ->orderBy('points_required')
            ->get();

        return $this->ok(RewardResource::collection($rewards)->resolve($request));
    }

    public function show(Request $request, Reward $reward): JsonResponse
    {
        if ($reward->status !== RecordStatus::Active && ! $request->user()?->isAdmin()) {
            abort(404);
        }

        return $this->ok(new RewardResource($reward));
    }

    public function store(Request $request): JsonResponse
    {
        $reward = Reward::create($request->validate($this->rules()));

        return $this->created(new RewardResource($reward->refresh()), 'Reward created.');
    }

    public function update(Request $request, Reward $reward): JsonResponse
    {
        $reward->update($request->validate($this->rules($reward)));

        return $this->ok(new RewardResource($reward), 'Reward updated.');
    }

    public function destroy(Reward $reward): JsonResponse
    {
        if ($reward->redemptions()->exists()) {
            throw new BusinessRuleException('This reward has been redeemed before. Set it to inactive instead.');
        }
        $reward->delete();

        return $this->ok(null, 'Reward deleted.');
    }

    /** Members only (route middleware). */
    public function redeem(Request $request, Reward $reward): JsonResponse
    {
        $redemption = $this->rewards->redeem($request->user(), $reward);

        return $this->created([
            'redemption' => (new RewardRedemptionResource($redemption))->resolve($request),
            'points_balance' => $this->rewards->balance($request->user()),
        ], 'Reward redeemed.');
    }

    /** GET /users/{id}/rewards — balance summary and redemptions. */
    public function userSummary(Request $request, User $user): JsonResponse
    {
        $this->ensureCanView($request->user(), $user);

        $earned = (int) $user->rewardTransactions()->where('transaction_type', TransactionType::Earned->value)->sum('points');
        $redeemed = (int) -$user->rewardTransactions()->where('transaction_type', TransactionType::Redeemed->value)->sum('points');

        return $this->ok([
            'user_id' => $user->id,
            'points_balance' => $this->rewards->balance($user),
            'total_earned' => $earned,
            'total_redeemed' => $redeemed,
            'redemptions' => RewardRedemptionResource::collection(
                $user->rewardRedemptions()->with('reward')->latest('redeemed_at')->get()
            )->resolve($request),
        ]);
    }

    /** GET /users/{id}/rewards/history — the points ledger. ?type=earned|redeemed|adjustment */
    public function userHistory(Request $request, User $user): JsonResponse
    {
        $this->ensureCanView($request->user(), $user);
        $request->validate(['type' => ['nullable', Rule::in(TransactionType::values())]]);

        $page = $user->rewardTransactions()
            ->with('pickupRequest')
            ->when($request->query('type'), fn ($q, $t) => $q->where('transaction_type', $t))
            ->orderByDesc('created_at')->orderByDesc('id')
            ->paginate($this->perPage());

        return $this->paginated($page, RewardTransactionResource::class);
    }

    private function ensureCanView(User $actor, User $target): void
    {
        if (! $actor->can('viewRewards', $target)) {
            throw new AccessDeniedHttpException("You cannot view another user's rewards.");
        }
    }

    private function rules(?Reward $reward = null): array
    {
        $req = $reward ? 'sometimes' : 'required';

        return [
            'reward_name' => [$req, 'string', 'max:255'],
            'description' => ['nullable', 'string', 'max:2000'],
            'reward_type' => [$req, Rule::in(RewardType::values())],
            'partner' => ['nullable', 'string', 'max:255'],
            'points_required' => [$req, 'integer', 'min:1', 'max:1000000'],
            'image_url' => ['nullable', new ImageReference],
            'quantity_available' => [$req, 'integer', 'min:0', 'max:1000000'],
            'status' => ['sometimes', Rule::in(RecordStatus::values())],
        ];
    }
}
