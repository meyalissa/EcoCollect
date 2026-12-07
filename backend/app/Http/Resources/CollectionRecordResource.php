<?php

namespace App\Http\Resources;

use App\Models\CollectionRecord;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin CollectionRecord */
class CollectionRecordResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'pickup_request_id' => $this->pickup_request_id,
            'request_code' => $this->whenLoaded('pickupRequest', fn () => $this->pickupRequest->request_code),
            'operator_id' => $this->operator_id,
            'operator_name' => $this->whenLoaded('operator', fn () => $this->operator?->name),
            'collected_at' => $this->collected_at?->toIso8601String(),
            'actual_weight' => $this->actual_weight,
            'verification_notes' => $this->verification_notes,
            'verification_image' => $this->verification_image,
            'verification_status' => $this->verification_status->value,
            'verified_by' => $this->verified_by,
            'verified_at' => $this->verified_at?->toIso8601String(),
        ];
    }
}
