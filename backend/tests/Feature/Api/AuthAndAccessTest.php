<?php

namespace Tests\Feature\Api;

use App\Auth\DevAuth;
use App\Auth\DevTokenVerifier;
use App\Enums\UserStatus;

/** Scenario 15: prevent unauthorised access; dev auth safety. */
class AuthAndAccessTest extends ApiTestCase
{
    public function test_dev_login_returns_a_working_token(): void
    {
        $token = $this->postJson('/api/dev/login', ['email' => 'member@test.my'])
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.user.role', 'member')
            ->json('data.token');

        $this->withToken($token)->getJson('/api/me')
            ->assertOk()
            ->assertJsonPath('data.email', 'member@test.my')
            ->assertJsonPath('data.points_balance', 0);
    }

    public function test_dev_login_for_unknown_email_is_404(): void
    {
        $this->postJson('/api/dev/login', ['email' => 'nobody@test.my'])->assertNotFound()->assertJsonPath('success', false);
    }

    public function test_protected_endpoints_require_a_token(): void
    {
        $this->getJson('/api/me')->assertUnauthorized()
            ->assertJson(['success' => false, 'data' => null]);
        $this->getJson('/api/pickups')->assertUnauthorized();
        $this->postJson('/api/pickups', [])->assertUnauthorized();
        $this->getJson('/api/notifications')->assertUnauthorized();
    }

    public function test_forged_or_garbage_tokens_are_rejected(): void
    {
        $token = app(DevTokenVerifier::class)->issue($this->member)['token'];
        $forged = preg_replace('/^dev\.\d+\./', 'dev.'.$this->admin->id.'.', $token);

        $this->withToken($forged)->getJson('/api/me')->assertUnauthorized();
        $this->withToken('not-a-token')->getJson('/api/me')->assertUnauthorized();
    }

    public function test_expired_tokens_are_rejected(): void
    {
        $token = app(DevTokenVerifier::class)->issue($this->member)['token'];
        $this->travel(25)->hours();

        $this->withToken($token)->getJson('/api/me')->assertUnauthorized();
    }

    public function test_suspended_users_are_blocked(): void
    {
        $this->member->status = UserStatus::Suspended;
        $this->member->save();

        $this->as($this->member)->getJson('/api/me')->assertForbidden();
    }

    public function test_dev_tokens_stop_working_outside_local_and_testing(): void
    {
        $token = app(DevTokenVerifier::class)->issue($this->member)['token'];
        $this->app['env'] = 'production';

        $this->assertFalse(DevAuth::enabled());
        $this->assertTrue(DevAuth::misconfigured());
        $this->withToken($token)->getJson('/api/me')->assertUnauthorized();
    }

    public function test_dev_auth_is_off_unless_explicitly_enabled(): void
    {
        config(['ecocollect.auth.dev_enabled' => false]);

        $this->assertFalse(DevAuth::enabled());
        $token = app(DevTokenVerifier::class)->issue($this->member)['token'];
        $this->withToken($token)->getJson('/api/me')->assertUnauthorized();
    }

    public function test_role_middleware_blocks_wrong_roles(): void
    {
        $this->as($this->member)->getJson('/api/dashboard/summary')->assertForbidden()->assertJsonPath('success', false);
        $this->as($this->operator)->getJson('/api/operators')->assertForbidden();
        $this->as($this->member)->postJson('/api/categories', ['category_name' => 'X', 'points_per_kg' => 1])->assertForbidden();
        $this->as($this->operator)->getJson('/api/reward-transactions')->assertForbidden();
        $this->as($this->admin)->getJson('/api/dashboard/summary')->assertOk()->assertJsonStructure(['data' => ['pickups_by_status']]);
    }

    public function test_unknown_endpoint_returns_json_404(): void
    {
        $this->getJson('/api/does-not-exist')->assertNotFound()->assertJson(['success' => false]);
        $this->getJson('/api/centres/999999')->assertNotFound()->assertJsonPath('message', 'Resource not found.');
    }
}
