<?php

namespace App\Models;

use App\Enums\RecordStatus;
use App\Enums\RewardType;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Reward extends Model
{
    use HasFactory;

    protected $fillable = [
        'reward_name', 'description', 'reward_type', 'partner',
        'points_required', 'image_url', 'quantity_available', 'status',
    ];

    protected function casts(): array
    {
        return [
            'points_required' => 'integer',
            'quantity_available' => 'integer',
            'reward_type' => RewardType::class,
            'status' => RecordStatus::class,
        ];
    }

    public function redemptions(): HasMany
    {
        return $this->hasMany(RewardRedemption::class);
    }

    public function isAvailable(): bool
    {
        return $this->status === RecordStatus::Active && $this->quantity_available > 0;
    }

    public function scopeActive(Builder $query): Builder
    {
        return $query->where('status', RecordStatus::Active->value);
    }
}
