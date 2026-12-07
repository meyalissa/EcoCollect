<?php

namespace App\Models;

use App\Enums\TransactionType;
use App\Enums\UserRole;
use App\Enums\UserStatus;
use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;

/**
 * Members, operators and admins share one table, separated by `role`.
 *
 * `role` and `status` are deliberately NOT fillable: they can only be changed
 * through explicit admin code paths, never by mass assignment.
 */
class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasFactory;

    protected $fillable = ['name', 'email', 'phone', 'profile_image', 'password', 'firebase_uid'];

    protected $hidden = ['password', 'remember_token', 'firebase_uid'];

    protected function casts(): array
    {
        return [
            'password' => 'hashed',
            'role' => UserRole::class,
            'status' => UserStatus::class,
        ];
    }

    public function isRole(UserRole ...$roles): bool
    {
        return in_array($this->role, $roles, true);
    }

    public function isAdmin(): bool
    {
        return $this->role === UserRole::Admin;
    }

    public function isOperator(): bool
    {
        return $this->role === UserRole::Operator;
    }

    public function isMember(): bool
    {
        return $this->role === UserRole::Member;
    }

    public function isActive(): bool
    {
        return $this->status === UserStatus::Active;
    }

    public function pickupRequests(): HasMany
    {
        return $this->hasMany(PickupRequest::class);
    }

    /** Assignments where this user is the operator. */
    public function assignments(): HasMany
    {
        return $this->hasMany(PickupAssignment::class, 'operator_id');
    }

    public function assignedPickups(): BelongsToMany
    {
        return $this->belongsToMany(PickupRequest::class, 'pickup_assignments', 'operator_id', 'pickup_request_id')
            ->withPivot(['assigned_by', 'assigned_at']);
    }

    public function collectionRecords(): HasMany
    {
        return $this->hasMany(CollectionRecord::class, 'operator_id');
    }

    public function rewardTransactions(): HasMany
    {
        return $this->hasMany(RewardTransaction::class);
    }

    public function rewardRedemptions(): HasMany
    {
        return $this->hasMany(RewardRedemption::class);
    }

    public function notifications(): HasMany
    {
        return $this->hasMany(Notification::class);
    }

    /** Current points balance: the ledger sum. */
    public function pointsBalance(): int
    {
        return (int) $this->rewardTransactions()->sum('points');
    }

    public function pointsEarned(): int
    {
        return (int) $this->rewardTransactions()
            ->where('transaction_type', TransactionType::Earned->value)->sum('points');
    }
}
