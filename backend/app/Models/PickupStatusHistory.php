<?php

namespace App\Models;

use App\Enums\PickupStatus;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PickupStatusHistory extends Model
{
    public const UPDATED_AT = null;

    protected $fillable = ['status', 'changed_by', 'note'];

    protected function casts(): array
    {
        return ['status' => PickupStatus::class, 'created_at' => 'datetime'];
    }

    public function pickupRequest(): BelongsTo
    {
        return $this->belongsTo(PickupRequest::class);
    }

    public function changer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'changed_by');
    }
}
