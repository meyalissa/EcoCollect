<?php

namespace App\Http\Resources;

use App\Enums\TransactionType;
use App\Models\PickupRequest;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin PickupRequest */
class PickupRequestResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'request_code' => $this->request_code,
            'status' => $this->status->value,
            'status_reason' => $this->status_reason,
            'collection_address' => $this->collection_address,
            'latitude' => $this->latitude,
            'longitude' => $this->longitude,
            'preferred_date' => $this->preferred_date?->format('Y-m-d'),
            'preferred_time' => $this->preferred_time,
            'notes' => $this->notes,
            'estimated_weight' => $this->estimated_weight,
            'actual_weight' => $this->actual_weight,
            'estimated_points' => $this->whenLoaded('items', fn () => $this->estimatedPoints()),
            'points_awarded' => $this->whenLoaded('rewardTransactions', fn () => (int) $this->rewardTransactions
                ->where('transaction_type', TransactionType::Earned)->sum('points')),
            'member' => $this->whenLoaded('user', fn () => [
                'id' => $this->user->id,
                'name' => $this->user->name,
                'phone' => $this->user->phone,
            ]),
            'items' => $this->whenLoaded('items', fn () => $this->items->map(fn ($i) => [
                'category_id' => $i->category_id,
                'category_name' => $i->category?->category_name,
                'points_per_kg' => $i->category?->points_per_kg,
                'estimated_weight' => $i->estimated_weight,
                'actual_weight' => $i->actual_weight,
            ])->values()),
            'images' => $this->whenLoaded('images', fn () => $this->images->map(fn ($img) => [
                'id' => $img->id,
                'image_url' => $img->image_url,
                'image_type' => $img->image_type->value,
            ])->values()),
            'assignment' => $this->whenLoaded('assignment', fn () => $this->assignment ? [
                'operator_id' => $this->assignment->operator_id,
                'operator_name' => $this->assignment->operator?->name,
                'operator_phone' => $this->assignment->operator?->phone,
                'assigned_at' => $this->assignment->assigned_at?->toIso8601String(),
            ] : null),
            'collection' => $this->whenLoaded('collectionRecord', fn () => $this->collectionRecord
                ? (new CollectionRecordResource($this->collectionRecord))->resolve($request) : null),
            'timeline' => $this->whenLoaded('statusHistories', fn () => $this->statusHistories->map(fn ($h) => [
                'status' => $h->status->value,
                'note' => $h->note,
                'changed_by' => $h->changed_by,
                'at' => $h->created_at?->toIso8601String(),
            ])->values()),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
