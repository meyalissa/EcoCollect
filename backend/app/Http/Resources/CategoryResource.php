<?php

namespace App\Http\Resources;

use App\Models\Category;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin Category */
class CategoryResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'category_name' => $this->category_name,
            'description' => $this->description,
            'points_per_kg' => $this->points_per_kg,
            'co2_saved_per_kg' => $this->co2_saved_per_kg,
            'icon' => $this->icon,
            'status' => $this->status->value,
        ];
    }
}
