<?php

namespace App\Models;

use App\Enums\ImageType;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Stores a URL / object key only — never file bytes. */
class PickupImage extends Model
{
    protected $fillable = ['image_url', 'image_type'];

    protected function casts(): array
    {
        return ['image_type' => ImageType::class];
    }

    public function pickupRequest(): BelongsTo
    {
        return $this->belongsTo(PickupRequest::class);
    }
}
