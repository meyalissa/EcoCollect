<?php

namespace Tests\Feature\Api;

use App\Auth\DevTokenVerifier;
use App\Models\Category;
use App\Models\PickupRequest;
use App\Models\User;
use Database\Seeders\CatalogueSeeder;
use Database\Seeders\RewardSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

abstract class ApiTestCase extends TestCase
{
    use RefreshDatabase;

    protected User $admin;

    protected User $member;

    protected User $otherMember;

    protected User $operator;

    protected User $otherOperator;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed([CatalogueSeeder::class, RewardSeeder::class]);

        $this->admin = User::factory()->admin()->create(['email' => 'admin@test.my']);
        $this->member = User::factory()->member()->create(['email' => 'member@test.my']);
        $this->otherMember = User::factory()->member()->create(['email' => 'member2@test.my']);
        $this->operator = User::factory()->operator()->create(['email' => 'op@test.my']);
        $this->otherOperator = User::factory()->operator()->create(['email' => 'op2@test.my']);
    }

    /** Authenticate through the real bearer-token path (dev verifier). */
    protected function as(User $user): static
    {
        $token = app(DevTokenVerifier::class)->issue($user)['token'];

        return $this->withToken($token);
    }

    protected function guest(): static
    {
        return $this->withoutToken();
    }

    protected function categoryId(string $name): int
    {
        return Category::where('category_name', $name)->value('id');
    }

    protected function pickupPayload(array $overrides = []): array
    {
        return array_merge([
            'collection_address' => 'No. 1, Jalan Ujian 1/1, Seksyen 7, Shah Alam',
            'latitude' => 3.07,
            'longitude' => 101.52,
            'preferred_date' => now()->addDays(2)->toDateString(),
            'preferred_time' => '10:00 AM – 12:00 PM',
            'notes' => 'Test',
            'items' => [
                ['category_id' => $this->categoryId('Plastic'), 'estimated_weight' => 3],  // 20 pts/kg
                ['category_id' => $this->categoryId('Paper'), 'estimated_weight' => 2],    // 15 pts/kg
            ],
            'images' => ['https://example.com/recyclables.jpg'],
        ], $overrides);
    }

    protected function submitPickup(?User $member = null, array $overrides = []): PickupRequest
    {
        $id = $this->as($member ?? $this->member)
            ->postJson('/api/pickups', $this->pickupPayload($overrides))
            ->assertCreated()
            ->json('data.id');

        return PickupRequest::findOrFail($id);
    }

    protected function approveAndAssign(PickupRequest $pickup, ?User $operator = null): void
    {
        $this->as($this->admin)->putJson("/api/pickups/{$pickup->id}/status", ['status' => 'approved'])->assertOk();
        $this->as($this->admin)->postJson("/api/pickups/{$pickup->id}/assign", [
            'operator_id' => ($operator ?? $this->operator)->id,
        ])->assertOk();
    }

    /** Returns the collection record id. */
    protected function collect(PickupRequest $pickup, ?User $operator = null): int
    {
        return $this->as($operator ?? $this->operator)->putJson("/api/pickups/{$pickup->id}/collect", [
            'items' => [
                ['category_id' => $this->categoryId('Plastic'), 'actual_weight' => 3.5],
                ['category_id' => $this->categoryId('Paper'), 'actual_weight' => 2],
            ],
            'verification_notes' => 'Weighed on site',
            'verification_image' => 'https://example.com/proof.jpg',
        ])->assertOk()->json('data.collection.id');
    }
}
