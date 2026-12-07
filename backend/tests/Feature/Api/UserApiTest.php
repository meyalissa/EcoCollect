<?php

namespace Tests\Feature\Api;

/** Scenario 1 (create and retrieve users) and 16 (other users' records). */
class UserApiTest extends ApiTestCase
{
    public function test_admin_can_create_and_retrieve_users(): void
    {
        $id = $this->as($this->admin)->postJson('/api/users', [
            'name' => 'New Operator',
            'email' => 'new.op@test.my',
            'phone' => '012-000 9999',
            'role' => 'operator',
        ])->assertCreated()
            ->assertJsonPath('data.role', 'operator')
            ->assertJsonPath('data.status', 'active')
            ->json('data.id');

        $this->as($this->admin)->getJson("/api/users/{$id}")->assertOk()->assertJsonPath('data.email', 'new.op@test.my');
        $this->as($this->admin)->getJson('/api/users?role=operator')->assertOk()
            ->assertJsonPath('data.meta.total', 3)
            ->assertJsonStructure(['data' => ['items' => [['id', 'name', 'email', 'role', 'status']], 'meta']]);
    }

    public function test_user_creation_is_validated(): void
    {
        $this->as($this->admin)->postJson('/api/users', ['email' => 'member@test.my', 'role' => 'superuser'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['name', 'email', 'role']);
    }

    public function test_members_cannot_list_or_create_users(): void
    {
        $this->as($this->member)->getJson('/api/users')->assertForbidden();
        $this->as($this->member)->postJson('/api/users', ['name' => 'X', 'email' => 'x@test.my', 'role' => 'admin'])->assertForbidden();
    }

    public function test_user_can_view_and_update_self_but_not_others(): void
    {
        $this->as($this->member)->getJson("/api/users/{$this->member->id}")->assertOk();
        $this->as($this->member)->putJson("/api/users/{$this->member->id}", ['name' => 'Renamed'])
            ->assertOk()->assertJsonPath('data.name', 'Renamed');

        $this->as($this->member)->getJson("/api/users/{$this->otherMember->id}")->assertForbidden();
        $this->as($this->member)->putJson("/api/users/{$this->otherMember->id}", ['name' => 'Hacked'])->assertForbidden();
        $this->assertNotSame('Hacked', $this->otherMember->fresh()->name);
    }

    public function test_user_cannot_escalate_own_role(): void
    {
        $this->as($this->member)->putJson("/api/users/{$this->member->id}", ['role' => 'admin'])->assertForbidden();
        $this->assertSame('member', $this->member->fresh()->role->value);
    }

    public function test_admin_can_suspend_but_not_delete_users_with_history(): void
    {
        $this->submitPickup();

        $this->as($this->admin)->deleteJson("/api/users/{$this->member->id}")->assertStatus(409);
        $this->as($this->admin)->putJson("/api/users/{$this->member->id}", ['status' => 'suspended'])
            ->assertOk()->assertJsonPath('data.status', 'suspended');
        $this->as($this->admin)->deleteJson("/api/users/{$this->otherMember->id}")->assertOk();
    }
}
