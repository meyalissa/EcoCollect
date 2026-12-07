<?php

namespace App\Models;

use App\Enums\VerificationStatus;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class CollectionRecord extends Model
{
    protected $fillable = ['operator_id', 'collected_at', 'actual_weight', 'verification_notes', 'verification_image'];

    protected function casts(): array
    {
        return [
            'collected_at' => 'datetime',
            'verified_at' => 'datetime',
            'actual_weight' => 'float',
            'verification_status' => VerificationStatus::class,
        ];
    }

    public function pickupRequest(): BelongsTo
    {
        return $this->belongsTo(PickupRequest::class);
    }

    public function operator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'operator_id');
    }

    public function verifier(): BelongsTo
    {
        return $this->belongsTo(User::class, 'verified_by');
    }
}
