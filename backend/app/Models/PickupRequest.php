<?php

namespace App\Models;

use App\Enums\ImageType;
use App\Enums\PickupStatus;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

/**
 * `user_id`, `request_code`, `status` and `actual_weight` are not fillable:
 * they are set only by PickupService.
 */
class PickupRequest extends Model
{
    use HasFactory;

    protected $fillable = [
        'collection_address', 'latitude', 'longitude', 'preferred_date',
        'preferred_time', 'notes', 'estimated_weight',
    ];

    protected function casts(): array
    {
        return [
            'latitude' => 'float',
            'longitude' => 'float',
            'preferred_date' => 'date:Y-m-d',
            'estimated_weight' => 'float',
            'actual_weight' => 'float',
            'status' => PickupStatus::class,
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function items(): HasMany
    {
        return $this->hasMany(PickupItem::class);
    }

    public function images(): HasMany
    {
        return $this->hasMany(PickupImage::class);
    }

    public function materialImages(): HasMany
    {
        return $this->images()->where('image_type', ImageType::RecyclableMaterial->value);
    }

    public function assignment(): HasOne
    {
        return $this->hasOne(PickupAssignment::class);
    }

    public function collectionRecord(): HasOne
    {
        return $this->hasOne(CollectionRecord::class);
    }

    public function statusHistories(): HasMany
    {
        return $this->hasMany(PickupStatusHistory::class)->orderBy('created_at')->orderBy('id');
    }

    public function rewardTransactions(): HasMany
    {
        return $this->hasMany(RewardTransaction::class);
    }

    public function isOwnedBy(User $user): bool
    {
        return $this->user_id === $user->id;
    }

    public function isAssignedTo(User $user): bool
    {
        return $this->assignment !== null && $this->assignment->operator_id === $user->id;
    }

    /** Estimated points from the declared category weights. */
    public function estimatedPoints(): int
    {
        return (int) round($this->items->sum(
            fn (PickupItem $i) => $i->estimated_weight * ($i->category?->points_per_kg ?? 0)
        ));
    }
}
