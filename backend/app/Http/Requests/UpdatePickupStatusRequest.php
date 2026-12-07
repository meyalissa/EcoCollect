<?php

namespace App\Http\Requests;

use App\Enums\PickupStatus;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdatePickupStatusRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'status' => ['required', Rule::in(PickupStatus::values())],
            'reason' => ['nullable', 'string', 'max:500', 'required_if:status,rejected'],
        ];
    }
}
