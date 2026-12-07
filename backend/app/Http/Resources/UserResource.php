<?php

namespace App\Http\Resources;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin User */
class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'phone' => $this->phone,
            'role' => $this->role->value,
            'status' => $this->status->value,
            'profile_image' => $this->profile_image,
            'firebase_linked' => $this->firebase_uid !== null,
            'points_balance' => $this->when(isset($this->points_balance), fn () => (int) $this->points_balance),
            'active_jobs' => $this->when(isset($this->active_jobs_count), fn () => (int) $this->active_jobs_count),
            'completed_jobs' => $this->when(isset($this->completed_jobs_count), fn () => (int) $this->completed_jobs_count),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
