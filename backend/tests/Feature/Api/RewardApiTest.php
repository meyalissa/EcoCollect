<?php

namespace Tests\Feature\Api;

use App\Models\Reward;
use App\Models\RewardRedemption;
use App\Services\RewardService;

/** Scenarios 11–13 and 16 for rewards. */
class RewardApiTest extends ApiTestCase
{
    private function giveMemberPoints(int $points): void
    {
        app(RewardService::class)->adjust($this->member, $points, 'Test balance');
    }

    public function test_reward_catalogue_is_public(): void
    {
        $this->getJson('/api/rewards')->assertOk()->assertJsonStructure(['data' => [['id', 'reward_name', 'points_required', 'available']]]);
        $this->getJson('/api/rewards?type=merchandise')->assertOk();
    }

    public function test_member_can_redeem_with_enough_points(): void
    {
        $this->giveMemberPoints(600);
        $reward = Reward::where('reward_name', 'RM5 Recycling Voucher')->first();
        $stock = $reward->quantity_available;

        $this->as($this->member)->postJson("/api/rewards/{$reward->id}/redeem")
            ->assertCreated()
            ->assertJsonPath('data.points_balance', 100)
            ->assertJsonPath('data.redemption.points_used', 500)
            ->assertJsonPath('data.redemption.status', 'issued');

        $this->assertMatchesRegularExpression('/^ECO-[A-Z2-9]{8}$/', RewardRedemption::first()->voucher_code);
        $this->assertSame($stock - 1, $reward->fresh()->quantity_available);
        $this->assertDatabaseHas('reward_transactions', ['user_id' => $this->member->id, 'transaction_type' => 'redeemed', 'points' => -500]);
        $this->as($this->member)->getJson("/api/users/{$this->member->id}/rewards")
            ->assertJsonPath('data.points_balance', 100)
            ->assertJsonPath('data.total_redeemed', 500)
            ->assertJsonCount(1, 'data.redemptions');
    }

    public function test_redemption_rejected_when_points_insufficient(): void
    {
        $this->giveMemberPoints(100);
        $reward = Reward::where('reward_name', 'RM5 Recycling Voucher')->first();
        $stock = $reward->quantity_available;

        $this->as($this->member)->postJson("/api/rewards/{$reward->id}/redeem")
            ->assertUnprocessable()
            ->assertJsonPath('success', false)
            ->assertJsonPath('message', 'Insufficient points: you have 100, this reward needs 500.');

        $this->assertSame(0, RewardRedemption::count());
        $this->assertSame($stock, $reward->fresh()->quantity_available);
        $this->assertSame(100, app(RewardService::class)->balance($this->member));
    }

    public function test_unavailable_rewards_cannot_be_redeemed(): void
    {
        $this->giveMemberPoints(5000);
        $outOfStock = Reward::where('quantity_available', 0)->first();
        $this->as($this->member)->postJson("/api/rewards/{$outOfStock->id}/redeem")->assertStatus(409);

        $inactive = Reward::where('reward_name', 'Bamboo Cutlery Set')->first();
        $inactive->update(['status' => 'inactive']);
        $this->as($this->member)->postJson("/api/rewards/{$inactive->id}/redeem")->assertStatus(409);

        $this->assertSame(5000, app(RewardService::class)->balance($this->member));
    }

    public function test_only_members_redeem(): void
    {
        $reward = Reward::first();
        $this->as($this->operator)->postJson("/api/rewards/{$reward->id}/redeem")->assertForbidden();
        $this->as($this->admin)->postJson("/api/rewards/{$reward->id}/redeem")->assertForbidden();
        $this->guest()->postJson("/api/rewards/{$reward->id}/redeem")->assertUnauthorized();
    }

    public function test_users_cannot_view_another_users_rewards(): void
    {
        $this->as($this->otherMember)->getJson("/api/users/{$this->member->id}/rewards")->assertForbidden();
        $this->as($this->otherMember)->getJson("/api/users/{$this->member->id}/rewards/history")->assertForbidden();
        $this->as($this->admin)->getJson("/api/users/{$this->member->id}/rewards")->assertOk();
    }

    public function test_admin_manages_rewards(): void
    {
        $id = $this->as($this->admin)->postJson('/api/rewards', [
            'reward_name' => 'Test Mug', 'reward_type' => 'merchandise', 'points_required' => 50, 'quantity_available' => 5,
        ])->assertCreated()->json('data.id');
        $this->as($this->admin)->putJson("/api/rewards/{$id}", ['status' => 'inactive'])->assertOk();
        $this->guest()->getJson("/api/rewards/{$id}")->assertNotFound();
        $this->as($this->member)->postJson('/api/rewards', [])->assertForbidden();
    }
}
