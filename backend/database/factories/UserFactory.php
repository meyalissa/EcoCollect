<?php

namespace Database\Factories;

use App\Enums\UserRole;
use App\Enums\UserStatus;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<User>
 */
class UserFactory extends Factory
{
    public function definition(): array
    {
        return [
            'name' => fake()->name(),
            'email' => fake()->unique()->safeEmail(),
            'phone' => '012-000 '.fake()->numerify('####'),
            'password' => null,
            'role' => UserRole::Member,
            'status' => UserStatus::Active,
        ];
    }

    public function member(): static
    {
        return $this->state(['role' => UserRole::Member]);
    }

    public function operator(): static
    {
        return $this->state(['role' => UserRole::Operator]);
    }

    public function admin(): static
    {
        return $this->state(['role' => UserRole::Admin]);
    }

    public function suspended(): static
    {
        return $this->state(['status' => UserStatus::Suspended]);
    }
}
