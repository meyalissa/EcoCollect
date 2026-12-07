<?php

namespace App\Http\Controllers\Api;

use App\Enums\UserRole;
use App\Enums\UserStatus;
use App\Exceptions\BusinessRuleException;
use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Rules\ImageReference;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class UserController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $this->authorize('viewAny', User::class);
        $request->validate([
            'role' => ['nullable', Rule::in(UserRole::values())],
            'status' => ['nullable', Rule::in(UserStatus::values())],
            'search' => ['nullable', 'string', 'max:100'],
        ]);

        $users = User::query()
            ->when($request->query('role'), fn ($q, $r) => $q->where('role', $r))
            ->when($request->query('status'), fn ($q, $s) => $q->where('status', $s))
            ->when($request->query('search'), fn ($q, $s) => $q->where(fn ($w) => $w
                ->where('name', 'like', "%{$s}%")->orWhere('email', 'like', "%{$s}%")))
            ->withSum('rewardTransactions as points_balance', 'points')
            ->orderBy('name')
            ->paginate($this->perPage());

        return $this->paginated($users, UserResource::class);
    }

    public function store(Request $request): JsonResponse
    {
        $this->authorize('create', User::class);
        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'max:255', 'unique:users,email'],
            'phone' => ['nullable', 'string', 'max:30'],
            'role' => ['required', Rule::in(UserRole::values())],
            'status' => ['nullable', Rule::in(UserStatus::values())],
            'profile_image' => ['nullable', new ImageReference],
        ]);

        $user = new User($data);
        $user->role = UserRole::from($data['role']);
        $user->status = UserStatus::from($data['status'] ?? 'active');
        $user->save();

        return $this->created(new UserResource($user), 'User created.');
    }

    public function show(Request $request, User $user): JsonResponse
    {
        $this->authorize('view', $user);
        $user->loadSum('rewardTransactions as points_balance', 'points');

        return $this->ok(new UserResource($user));
    }

    /** Self: name, phone, profile_image. Admin (on others): also email, role, status. */
    public function update(Request $request, User $user): JsonResponse
    {
        $this->authorize('update', $user);
        $canManage = $request->user()->can('manage', $user);

        $rules = [
            'name' => ['sometimes', 'string', 'max:255'],
            'phone' => ['sometimes', 'nullable', 'string', 'max:30'],
            'profile_image' => ['sometimes', 'nullable', new ImageReference],
        ];
        if ($canManage) {
            $rules += [
                'email' => ['sometimes', 'email', 'max:255', Rule::unique('users', 'email')->ignore($user->id)],
                'role' => ['sometimes', Rule::in(UserRole::values())],
                'status' => ['sometimes', Rule::in(UserStatus::values())],
            ];
        } elseif ($request->hasAny(['email', 'role', 'status'])) {
            throw new BusinessRuleException('You cannot change e-mail, role or status on this account.', 403);
        }

        $data = $request->validate($rules);
        $user->fill(collect($data)->only(['name', 'phone', 'profile_image', 'email'])->all());
        if (isset($data['role'])) {
            $user->role = UserRole::from($data['role']);
        }
        if (isset($data['status'])) {
            $user->status = UserStatus::from($data['status']);
        }
        $user->save();

        return $this->ok(new UserResource($user), 'User updated.');
    }

    public function destroy(Request $request, User $user): JsonResponse
    {
        $this->authorize('delete', $user);

        $hasHistory = $user->pickupRequests()->exists()
            || $user->assignments()->exists()
            || $user->rewardTransactions()->exists()
            || $user->collectionRecords()->exists();
        if ($hasHistory) {
            throw new BusinessRuleException('This user has recycling history and cannot be deleted. Suspend the account instead.');
        }

        $user->delete();

        return $this->ok(null, 'User deleted.');
    }
}
