<?php

namespace Database\Factories;

use App\Enums\RecordStatus;
use App\Models\Category;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Category>
 */
class CategoryFactory extends Factory
{
    public function definition(): array
    {
        return [
            'category_name' => fake()->unique()->word().' '.fake()->unique()->numberBetween(1, 99999),
            'description' => fake()->sentence(),
            'points_per_kg' => 10,
            'co2_saved_per_kg' => 1.5,
            'icon' => 'recycle',
            'status' => RecordStatus::Active,
        ];
    }
}
