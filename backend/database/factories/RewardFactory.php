<?php

namespace Database\Factories;

use App\Enums\RecordStatus;
use App\Enums\RewardType;
use App\Models\Reward;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Reward>
 */
class RewardFactory extends Factory
{
    public function definition(): array
    {
        return [
            'reward_name' => 'Demo reward '.fake()->unique()->numberBetween(1, 99999),
            'description' => 'Demonstration reward.',
            'reward_type' => RewardType::Merchandise,
            'partner' => 'EcoCollect',
            'points_required' => 100,
            'quantity_available' => 10,
            'status' => RecordStatus::Active,
        ];
    }
}
