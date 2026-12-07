<?php

namespace App\Http\Requests;

use App\Rules\ImageReference;
use Illuminate\Foundation\Http\FormRequest;

class CollectPickupRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'actual_weight' => ['required_without:items', 'nullable', 'numeric', 'min:0.01', 'max:500'],
            'items' => ['required_without:actual_weight', 'array', 'min:1'],
            'items.*.category_id' => ['required_with:items', 'integer', 'distinct'],
            'items.*.actual_weight' => ['required_with:items', 'numeric', 'min:0', 'max:500'],
            'verification_notes' => ['nullable', 'string', 'max:1000'],
            'verification_image' => ['nullable', new ImageReference],
        ];
    }
}
