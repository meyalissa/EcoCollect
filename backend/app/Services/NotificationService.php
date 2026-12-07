<?php

namespace App\Services;

use App\Enums\UserRole;
use App\Enums\UserStatus;
use App\Models\Notification;
use App\Models\PickupRequest;
use App\Models\User;

/**
 * In-app notifications stored in MySQL. Phase 3 can additionally push these
 * through Firebase Cloud Messaging from this single place.
 */
class NotificationService
{
    public function notify(User|int $user, string $title, string $message, string $type = 'general', ?PickupRequest $pickup = null): Notification
    {
        $n = new Notification([
            'title' => $title,
            'message' => $message,
            'type' => $type,
            'pickup_request_id' => $pickup?->id,
        ]);
        $n->user_id = $user instanceof User ? $user->id : $user;
        $n->save();

        return $n;
    }

    public function notifyAdmins(string $title, string $message, string $type = 'general', ?PickupRequest $pickup = null): void
    {
        User::where('role', UserRole::Admin->value)
            ->where('status', UserStatus::Active->value)
            ->pluck('id')
            ->each(fn (int $id) => $this->notify($id, $title, $message, $type, $pickup));
    }
}
