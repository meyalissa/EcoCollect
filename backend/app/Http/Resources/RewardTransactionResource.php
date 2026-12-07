<?php

namespace App\Http\Resources;

use App\Models\RewardTransaction;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin RewardTransaction */
class RewardTransactionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'user_name' => $this->whenLoaded('user', fn () => $this->user->name),
            'transaction_type' => $this->transaction_type->value,
            'points' => $this->points,
            'description' => $this->description,
            'pickup_request_id' => $this->pickup_request_id,
            'request_code' => $this->whenLoaded('pickupRequest', fn () => $this->pickupRequest?->request_code),
            'reward_redemption_id' => $this->reward_redemption_id,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
