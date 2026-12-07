<?php

namespace App\Http\Requests;

use App\Rules\ImageReference;
use Illuminate\Foundation\Http\FormRequest;

class StorePickupRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true; // Policy check happens in the controller.
    }

    public function rules(): array
    {
        return [
            'collection_address' => ['required', 'string', 'min:10', 'max:500'],
            'latitude' => ['nullable', 'numeric', 'between:-90,90', 'required_with:longitude'],
            'longitude' => ['nullable', 'numeric', 'between:-180,180', 'required_with:latitude'],
            'preferred_date' => ['required', 'date_format:Y-m-d', 'after_or_equal:today', 'before_or_equal:+60 days'],
            'preferred_time' => ['required', 'string', 'max:50'],
            'notes' => ['nullable', 'string', 'max:1000'],
            'items' => ['required', 'array', 'min:1', 'max:10'],
            'items.*.category_id' => ['required', 'integer', 'distinct', 'exists:categories,id'],
            'items.*.estimated_weight' => ['required', 'numeric', 'min:0.1', 'max:500'],
            'images' => ['nullable', 'array', 'max:5'],
            'images.*' => [new ImageReference],
        ];
    }
}
