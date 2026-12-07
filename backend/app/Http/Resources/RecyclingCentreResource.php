<?php

namespace App\Http\Resources;

use App\Models\RecyclingCentre;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin RecyclingCentre */
class RecyclingCentreResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'centre_name' => $this->centre_name,
            'description' => $this->description,
            'address' => $this->address,
            'latitude' => $this->latitude,
            'longitude' => $this->longitude,
            'phone' => $this->phone,
            'opening_hours' => $this->opening_hours,
            'image_url' => $this->image_url,
            'status' => $this->status->value,
            'distance_km' => $this->when(isset($this->distance_km), fn () => $this->distance_km),
            'categories' => CategoryResource::collection($this->whenLoaded('categories')),
        ];
    }
}
