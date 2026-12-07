<?php

namespace App\Policies;

use App\Enums\PickupStatus;
use App\Models\PickupRequest;
use App\Models\User;

class PickupRequestPolicy
{
    /** Admin: everything. Member: own requests. Operator: requests assigned to them. */
    public function view(User $user, PickupRequest $pickup): bool
    {
        return $user->isAdmin()
            || ($user->isMember() && $pickup->isOwnedBy($user))
            || ($user->isOperator() && $pickup->isAssignedTo($user));
    }

    /** Only members submit pickup requests. */
    public function create(User $user): bool
    {
        return $user->isMember();
    }

    /** Only the owning member edits request details. */
    public function update(User $user, PickupRequest $pickup): bool
    {
        return $user->isMember() && $pickup->isOwnedBy($user);
    }

    /**
     * Admin: approve / reject / cancel.
     * Owner member: cancel only.
     * Assigned operator: reject only ("unable to collect").
     */
    public function changeStatus(User $user, PickupRequest $pickup, PickupStatus $to): bool
    {
        if ($user->isAdmin()) {
            return in_array($to->value, PickupStatus::manuallySettable(), true);
        }
        if ($user->isMember()) {
            return $pickup->isOwnedBy($user) && $to === PickupStatus::Cancelled;
        }
        if ($user->isOperator()) {
            return $pickup->isAssignedTo($user) && $to === PickupStatus::Rejected;
        }

        return false;
    }

    public function assign(User $user): bool
    {
        return $user->isAdmin();
    }

    /** Only the operator assigned to this request can record the collection. */
    public function collect(User $user, PickupRequest $pickup): bool
    {
        return $user->isOperator() && $pickup->isAssignedTo($user);
    }

    /**
     * Owner may delete a request that never progressed (pending / cancelled);
     * admin may also remove rejected ones. Anything with a collection record
     * is kept for the audit trail.
     */
    public function delete(User $user, PickupRequest $pickup): bool
    {
        if ($user->isAdmin()) {
            return true;
        }

        return $user->isMember() && $pickup->isOwnedBy($user);
    }
}
