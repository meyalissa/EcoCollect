<?php

namespace App\Http\Requests;

use App\Rules\ImageReference;
use Illuminate\Foundation\Http\FormRequest;

class UpdatePickupRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'collection_address' => ['sometimes', 'string', 'min:10', 'max:500'],
            'latitude' => ['sometimes', 'nullable', 'numeric', 'between:-90,90'],
            'longitude' => ['sometimes', 'nullable', 'numeric', 'between:-180,180'],
            'preferred_date' => ['sometimes', 'date_format:Y-m-d', 'after_or_equal:today', 'before_or_equal:+60 days'],
            'preferred_time' => ['sometimes', 'string', 'max:50'],
            'notes' => ['sometimes', 'nullable', 'string', 'max:1000'],
            'items' => ['sometimes', 'array', 'min:1', 'max:10'],
            'items.*.category_id' => ['required_with:items', 'integer', 'distinct', 'exists:categories,id'],
            'items.*.estimated_weight' => ['required_with:items', 'numeric', 'min:0.1', 'max:500'],
            'images' => ['sometimes', 'array', 'max:5'],
            'images.*' => [new ImageReference],
        ];
    }
}
