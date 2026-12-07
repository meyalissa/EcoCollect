<?php

namespace Tests\Feature\Api;

use App\Models\RecyclingCentre;

/** Scenarios 2 and 3: centres and categories. */
class CatalogueApiTest extends ApiTestCase
{
    public function test_centres_are_public_and_include_categories(): void
    {
        $this->getJson('/api/centres')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(RecyclingCentre::count(), 'data')
            ->assertJsonStructure(['data' => [['id', 'centre_name', 'address', 'latitude', 'longitude', 'categories']]]);
    }

    public function test_centres_can_be_filtered_by_category_and_search(): void
    {
        $electronics = $this->categoryId('Electronics');
        $names = collect($this->getJson("/api/centres?category_id={$electronics}")->assertOk()->json('data'))->pluck('centre_name');
        $this->assertContains('E-Waste Collection Point i-City', $names);
        $this->assertNotContains('Klang Valley Paper & Board Depot', $names);

        $this->getJson('/api/centres?category=Cardboard')->assertOk();
        $this->getJson('/api/centres?search=Setia')->assertOk()->assertJsonCount(1, 'data');
    }

    public function test_centres_sort_by_distance_when_location_given(): void
    {
        $data = $this->getJson('/api/centres?lat=3.1095&lng=101.4615')->assertOk()->json('data');
        $this->assertSame('Setia Alam Eco Drop-Off', $data[0]['centre_name']);
        $this->assertEquals(0.0, $data[0]['distance_km']);
        $this->assertGreaterThan($data[0]['distance_km'], $data[1]['distance_km']);
    }

    public function test_inactive_centres_are_hidden_from_public(): void
    {
        $centre = RecyclingCentre::first();
        $this->as($this->admin)->putJson("/api/centres/{$centre->id}", ['status' => 'inactive'])->assertOk();

        $this->guest()->getJson("/api/centres/{$centre->id}")->assertNotFound();
        $this->as($this->admin)->getJson("/api/centres/{$centre->id}")->assertOk();
    }

    public function test_admin_centre_crud(): void
    {
        $id = $this->as($this->admin)->postJson('/api/centres', [
            'centre_name' => 'Test Centre',
            'address' => 'Jalan Ujian, Shah Alam',
            'latitude' => 3.1,
            'longitude' => 101.5,
            'category_ids' => [$this->categoryId('Glass')],
        ])->assertCreated()->assertJsonPath('data.categories.0.category_name', 'Glass')->json('data.id');

        $this->as($this->admin)->deleteJson("/api/centres/{$id}")->assertOk();
        $this->as($this->member)->postJson('/api/centres', [])->assertForbidden();
    }

    public function test_categories_are_public(): void
    {
        $this->getJson('/api/categories')
            ->assertOk()
            ->assertJsonCount(6, 'data')
            ->assertJsonFragment(['category_name' => 'Metal', 'points_per_kg' => 30]);
    }

    public function test_admin_category_crud_and_validation(): void
    {
        $this->as($this->admin)->postJson('/api/categories', ['category_name' => 'Plastic', 'points_per_kg' => 5])
            ->assertUnprocessable()->assertJsonValidationErrors(['category_name']);

        $id = $this->as($this->admin)->postJson('/api/categories', ['category_name' => 'Textiles', 'points_per_kg' => 8])
            ->assertCreated()->json('data.id');
        $this->as($this->admin)->putJson("/api/categories/{$id}", ['points_per_kg' => 9])
            ->assertOk()->assertJsonPath('data.points_per_kg', 9);
        $this->as($this->admin)->deleteJson("/api/categories/{$id}")->assertOk();
    }

    public function test_category_in_use_cannot_be_deleted(): void
    {
        $this->submitPickup();
        $this->as($this->admin)->deleteJson('/api/categories/'.$this->categoryId('Plastic'))->assertStatus(409);
    }
}
