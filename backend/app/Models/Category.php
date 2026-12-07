<?php

namespace App\Models;

use App\Enums\RecordStatus;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Category extends Model
{
    use HasFactory;

    protected $fillable = ['category_name', 'description', 'points_per_kg', 'co2_saved_per_kg', 'icon', 'status'];

    protected function casts(): array
    {
        return [
            'points_per_kg' => 'integer',
            'co2_saved_per_kg' => 'float',
            'status' => RecordStatus::class,
        ];
    }

    public function centres(): BelongsToMany
    {
        return $this->belongsToMany(RecyclingCentre::class, 'centre_categories');
    }

    public function pickupItems(): HasMany
    {
        return $this->hasMany(PickupItem::class);
    }

    public function scopeActive(Builder $query): Builder
    {
        return $query->where('status', RecordStatus::Active->value);
    }
}
