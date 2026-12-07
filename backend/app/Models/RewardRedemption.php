<?php

namespace App\Models;

use App\Enums\RedemptionStatus;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;

/** Created only by RewardService — nothing is mass-assignable from requests. */
class RewardRedemption extends Model
{
    protected $guarded = ['*'];

    protected function casts(): array
    {
        return [
            'points_used' => 'integer',
            'redeemed_at' => 'datetime',
            'status' => RedemptionStatus::class,
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function reward(): BelongsTo
    {
        return $this->belongsTo(Reward::class);
    }

    public function transaction(): HasOne
    {
        return $this->hasOne(RewardTransaction::class);
    }
}
