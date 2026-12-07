<?php

namespace Database\Factories;

use App\Enums\RecordStatus;
use App\Models\RecyclingCentre;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<RecyclingCentre>
 */
class RecyclingCentreFactory extends Factory
{
    public function definition(): array
    {
        return [
            'centre_name' => '[Demo] '.fake()->company().' Recycling',
            'description' => 'Demonstration record.',
            'address' => 'Demo Address '.fake()->numberBetween(1, 99).', Shah Alam, Selangor',
            'latitude' => 3.07,
            'longitude' => 101.52,
            'phone' => '03-0000 0000',
            'opening_hours' => 'Mon–Sat 9:00–17:00',
            'status' => RecordStatus::Active,
        ];
    }
}
