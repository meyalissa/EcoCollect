<?php

namespace App\Http\Resources;

use App\Models\Reward;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin Reward */
class RewardResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'reward_name' => $this->reward_name,
            'description' => $this->description,
            'reward_type' => $this->reward_type->value,
            'partner' => $this->partner,
            'points_required' => $this->points_required,
            'image_url' => $this->image_url,
            'quantity_available' => $this->quantity_available,
            'status' => $this->status->value,
            'available' => $this->isAvailable(),
        ];
    }
}
