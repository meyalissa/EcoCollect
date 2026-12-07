<?php

namespace App\Enums;

/**
 * Pickup request lifecycle.
 *
 *   pending → approved → assigned → collected → verified → completed
 *   pending|approved|assigned → rejected / cancelled (terminal)
 *
 * "assigned", "collected", "verified" and "completed" are only reachable through
 * their dedicated endpoints (assign / collect / verify) so the side effects —
 * assignment rows, collection records and point awards — always happen.
 */
enum PickupStatus: string
{
    case Pending = 'pending';
    case Approved = 'approved';
    case Assigned = 'assigned';
    case Collected = 'collected';
    case Verified = 'verified';
    case Completed = 'completed';
    case Rejected = 'rejected';
    case Cancelled = 'cancelled';

    /** @return list<string> */
    public static function values(): array
    {
        return array_column(self::cases(), 'value');
    }

    public function isFinal(): bool
    {
        return in_array($this, [self::Completed, self::Rejected, self::Cancelled], true);
    }

    /** Statuses a member may still cancel from. */
    public function memberCancellable(): bool
    {
        return in_array($this, [self::Pending, self::Approved], true);
    }

    /** Statuses in which the owner may still edit request details. */
    public function editable(): bool
    {
        return $this === self::Pending;
    }

    /** Statuses an admin may move to through the generic status endpoint. */
    public static function manuallySettable(): array
    {
        return [self::Approved->value, self::Rejected->value, self::Cancelled->value];
    }

    public function label(): string
    {
        return ucfirst($this->value);
    }
}
