<?php

namespace App\Http\Resources;

use App\Models\RewardRedemption;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin RewardRedemption */
class RewardRedemptionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'reward_id' => $this->reward_id,
            'reward_name' => $this->whenLoaded('reward', fn () => $this->reward->reward_name),
            'points_used' => $this->points_used,
            'voucher_code' => $this->voucher_code,
            'status' => $this->status->value,
            'redeemed_at' => $this->redeemed_at?->toIso8601String(),
        ];
    }
}
