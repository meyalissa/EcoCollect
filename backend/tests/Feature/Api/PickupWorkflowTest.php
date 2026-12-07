<?php

namespace Tests\Feature\Api;

use App\Enums\PickupStatus;
use App\Exceptions\BusinessRuleException;
use App\Models\CollectionRecord;
use App\Models\PickupRequest;
use App\Models\RewardTransaction;
use App\Services\RewardService;

/** Scenarios 4–10 and 14, plus ownership / role rules on pickups. */
class PickupWorkflowTest extends ApiTestCase
{
    public function test_member_can_submit_a_pickup_request(): void
    {
        $this->as($this->member)->postJson('/api/pickups', $this->pickupPayload())
            ->assertCreated()
            ->assertJsonPath('data.status', 'pending')
            ->assertJsonPath('data.estimated_weight', 5)
            ->assertJsonPath('data.estimated_points', 90) // 3×20 + 2×15
            ->assertJsonPath('data.items.0.category_name', 'Plastic')
            ->assertJsonPath('data.images.0.image_type', 'recyclable_material')
            ->assertJsonPath('data.timeline.0.status', 'pending');

        $pickup = PickupRequest::first();
        $this->assertMatchesRegularExpression('/^EC-\d{5}$/', $pickup->request_code);
        $this->assertDatabaseHas('notifications', ['user_id' => $this->admin->id, 'pickup_request_id' => $pickup->id]);
    }

    public function test_pickup_submission_is_validated(): void
    {
        $this->as($this->member)->postJson('/api/pickups', [])->assertUnprocessable()
            ->assertJsonValidationErrors(['collection_address', 'preferred_date', 'preferred_time', 'items']);

        $this->as($this->member)->postJson('/api/pickups', $this->pickupPayload([
            'preferred_date' => now()->subDay()->toDateString(),
            'images' => ['file:///etc/passwd'],
        ]))->assertUnprocessable()->assertJsonValidationErrors(['preferred_date', 'images.0']);

        // Below the 2 kg doorstep minimum.
        $this->as($this->member)->postJson('/api/pickups', $this->pickupPayload([
            'items' => [['category_id' => $this->categoryId('Glass'), 'estimated_weight' => 1]],
        ]))->assertUnprocessable()->assertJsonPath('success', false);
    }

    public function test_mass_assignment_of_protected_fields_is_ignored(): void
    {
        $this->as($this->member)->postJson('/api/pickups', $this->pickupPayload([
            'status' => 'completed',
            'user_id' => $this->otherMember->id,
            'actual_weight' => 999,
            'request_code' => 'HACK',
        ]))->assertCreated()->assertJsonPath('data.status', 'pending');

        $pickup = PickupRequest::first();
        $this->assertSame($this->member->id, $pickup->user_id);
        $this->assertNull($pickup->actual_weight);
        $this->assertNotSame('HACK', $pickup->request_code);
    }

    public function test_only_members_can_submit_pickups(): void
    {
        $this->as($this->operator)->postJson('/api/pickups', $this->pickupPayload())->assertForbidden();
        $this->as($this->admin)->postJson('/api/pickups', $this->pickupPayload())->assertForbidden();
    }

    public function test_member_sees_only_own_pickup_history(): void
    {
        $mine = $this->submitPickup();
        $theirs = $this->submitPickup($this->otherMember);

        $items = $this->as($this->member)->getJson('/api/pickups')->assertOk()->json('data.items');
        $this->assertSame([$mine->id], array_column($items, 'id'));

        // Even an explicit user_id filter cannot widen the scope.
        $items = $this->as($this->member)->getJson("/api/pickups?user_id={$this->otherMember->id}")->json('data.items');
        $this->assertSame([$mine->id], array_column($items, 'id'));

        $this->as($this->member)->getJson("/api/pickups/{$theirs->id}")->assertForbidden();
        $this->as($this->member)->putJson("/api/pickups/{$theirs->id}", ['notes' => 'x'])->assertForbidden();
        $this->as($this->member)->putJson("/api/pickups/{$theirs->id}/status", ['status' => 'cancelled'])->assertForbidden();
        $this->as($this->member)->deleteJson("/api/pickups/{$theirs->id}")->assertForbidden();

        $this->as($this->admin)->getJson('/api/pickups')->assertJsonPath('data.meta.total', 2);
        $this->as($this->admin)->getJson('/api/pickups?status=pending&user_id='.$this->otherMember->id)
            ->assertJsonPath('data.meta.total', 1);
    }

    public function test_full_workflow_assign_collect_verify_awards_points(): void
    {
        $pickup = $this->submitPickup();

        // 6. Assign an operator (requires approval first).
        $this->as($this->admin)->postJson("/api/pickups/{$pickup->id}/assign", ['operator_id' => $this->operator->id])
            ->assertStatus(409);
        $this->approveAndAssign($pickup);
        $this->assertSame(PickupStatus::Assigned, $pickup->fresh()->status);
        $this->as($this->operator)->getJson("/api/operators/{$this->operator->id}/assignments")
            ->assertOk()->assertJsonPath('data.items.0.id', $pickup->id);
        $this->as($this->operator)->getJson("/api/operators/{$this->operator->id}/assignments/{$pickup->id}")
            ->assertOk()->assertJsonPath('data.assignment.operator_id', $this->operator->id);

        // 7 + 8. Operator updates collection status and submits verification evidence.
        $recordId = $this->collect($pickup);
        $pickup->refresh();
        $this->assertSame(PickupStatus::Collected, $pickup->status);
        $this->assertEquals(5.5, $pickup->actual_weight);
        $this->assertDatabaseHas('collection_records', ['id' => $recordId, 'verification_status' => 'pending']);
        $this->assertDatabaseHas('pickup_images', ['pickup_request_id' => $pickup->id, 'image_type' => 'collection_verification']);
        $this->assertSame(0, app(RewardService::class)->balance($this->member), 'No points before verification');

        // 9 + 10. Admin approves verification → points awarded (3.5×20 + 2×15 = 100).
        $this->as($this->admin)->postJson("/api/collections/{$recordId}/verify", ['decision' => 'approved', 'notes' => 'OK'])
            ->assertOk()
            ->assertJsonPath('data.collection.verification_status', 'approved')
            ->assertJsonPath('data.pickup.status', 'completed')
            ->assertJsonPath('data.pickup.points_awarded', 100);

        $this->assertDatabaseHas('reward_transactions', [
            'user_id' => $this->member->id, 'pickup_request_id' => $pickup->id,
            'transaction_type' => 'earned', 'points' => 100,
        ]);
        $timeline = array_column($this->as($this->member)->getJson("/api/pickups/{$pickup->id}")->json('data.timeline'), 'status');
        $this->assertSame(['pending', 'approved', 'assigned', 'collected', 'verified', 'completed'], $timeline);

        // 11. Retrieve reward balance.
        $this->as($this->member)->getJson("/api/users/{$this->member->id}/rewards")
            ->assertOk()->assertJsonPath('data.points_balance', 100)->assertJsonPath('data.total_earned', 100);
        $this->as($this->member)->getJson("/api/users/{$this->member->id}/rewards/history")
            ->assertOk()->assertJsonPath('data.items.0.points', 100);
    }

    public function test_points_are_never_awarded_twice(): void
    {
        $pickup = $this->submitPickup();
        $this->approveAndAssign($pickup);
        $recordId = $this->collect($pickup);

        $this->as($this->admin)->postJson("/api/collections/{$recordId}/verify", ['decision' => 'approved'])->assertOk();
        $this->as($this->admin)->postJson("/api/collections/{$recordId}/verify", ['decision' => 'approved'])->assertStatus(409);

        // Calling the service again directly is idempotent too.
        $pickup->refresh();
        $pickup->status = PickupStatus::Verified;
        app(RewardService::class)->awardForPickup($pickup);

        $this->assertSame(1, RewardTransaction::where('pickup_request_id', $pickup->id)->count());
        $this->assertSame(100, app(RewardService::class)->balance($this->member));
    }

    public function test_rejected_verification_awards_no_points(): void
    {
        $pickup = $this->submitPickup();
        $this->approveAndAssign($pickup);
        $recordId = $this->collect($pickup);

        $this->as($this->admin)->postJson("/api/collections/{$recordId}/verify", ['decision' => 'rejected'])
            ->assertUnprocessable()->assertJsonValidationErrors(['notes']);
        $this->as($this->admin)->postJson("/api/collections/{$recordId}/verify", ['decision' => 'rejected', 'notes' => 'Contaminated'])
            ->assertOk()->assertJsonPath('data.pickup.status', 'rejected');

        $this->assertSame(0, RewardTransaction::count());
    }

    public function test_points_cannot_be_awarded_before_verification(): void
    {
        $pickup = $this->submitPickup();
        $this->expectException(BusinessRuleException::class);
        app(RewardService::class)->awardForPickup($pickup);
    }

    public function test_cancelled_requests_cannot_progress(): void
    {
        $pickup = $this->submitPickup();
        $this->as($this->member)->putJson("/api/pickups/{$pickup->id}/status", ['status' => 'cancelled', 'reason' => 'No longer needed'])
            ->assertOk()->assertJsonPath('data.status', 'cancelled');

        $this->as($this->admin)->putJson("/api/pickups/{$pickup->id}/status", ['status' => 'approved'])->assertStatus(409);
        $this->as($this->admin)->postJson("/api/pickups/{$pickup->id}/assign", ['operator_id' => $this->operator->id])->assertStatus(409);
        $this->assertSame(0, RewardTransaction::count());
    }

    public function test_dedicated_statuses_cannot_be_set_directly(): void
    {
        $pickup = $this->submitPickup();
        $this->as($this->admin)->putJson("/api/pickups/{$pickup->id}/status", ['status' => 'completed'])->assertForbidden();
        $this->as($this->member)->putJson("/api/pickups/{$pickup->id}/status", ['status' => 'approved'])->assertForbidden();
        $this->as($this->admin)->putJson("/api/pickups/{$pickup->id}/status", ['status' => 'rejected'])
            ->assertUnprocessable()->assertJsonValidationErrors(['reason']);
    }

    public function test_only_admin_assigns_and_only_to_operators(): void
    {
        $pickup = $this->submitPickup();
        $this->as($this->admin)->putJson("/api/pickups/{$pickup->id}/status", ['status' => 'approved'])->assertOk();

        $this->as($this->member)->postJson("/api/pickups/{$pickup->id}/assign", ['operator_id' => $this->operator->id])->assertForbidden();
        $this->as($this->operator)->postJson("/api/pickups/{$pickup->id}/assign", ['operator_id' => $this->operator->id])->assertForbidden();
        $this->as($this->admin)->postJson("/api/pickups/{$pickup->id}/assign", ['operator_id' => $this->member->id])->assertUnprocessable();
    }

    public function test_only_the_assigned_operator_can_update_progress(): void
    {
        $pickup = $this->submitPickup();
        $this->approveAndAssign($pickup);

        $payload = ['actual_weight' => 4];
        $this->as($this->otherOperator)->putJson("/api/pickups/{$pickup->id}/collect", $payload)->assertForbidden();
        $this->as($this->otherOperator)->getJson("/api/pickups/{$pickup->id}")->assertForbidden();
        $this->as($this->otherOperator)->getJson("/api/operators/{$this->operator->id}/assignments")->assertForbidden();
        $this->as($this->otherOperator)->putJson("/api/pickups/{$pickup->id}/status", ['status' => 'rejected', 'reason' => 'x'])->assertForbidden();
        $this->as($this->member)->putJson("/api/pickups/{$pickup->id}/collect", $payload)->assertForbidden();

        $this->as($this->operator)->putJson("/api/pickups/{$pickup->id}/collect", $payload)->assertOk();
        // Total split by estimates (3:2) when no per-category weights are given.
        $this->assertEqualsCanonicalizing([2.4, 1.6], $pickup->items()->pluck('actual_weight')->map(fn ($w) => (float) $w)->all());
        // Cannot collect twice.
        $this->as($this->operator)->putJson("/api/pickups/{$pickup->id}/collect", $payload)->assertStatus(409);
    }

    public function test_operator_sees_only_own_collections_and_cannot_verify(): void
    {
        $pickup = $this->submitPickup();
        $this->approveAndAssign($pickup);
        $recordId = $this->collect($pickup);

        $this->as($this->operator)->getJson('/api/collections')->assertOk()->assertJsonPath('data.meta.total', 1);
        $this->as($this->otherOperator)->getJson('/api/collections')->assertOk()->assertJsonPath('data.meta.total', 0);
        $this->as($this->otherOperator)->getJson("/api/collections/{$recordId}")->assertForbidden();
        $this->as($this->operator)->postJson("/api/collections/{$recordId}/verify", ['decision' => 'approved'])->assertForbidden();
        $this->as($this->member)->getJson('/api/collections')->assertForbidden();
        $this->assertSame('pending', CollectionRecord::find($recordId)->verification_status->value);
    }

    public function test_owner_can_edit_only_while_pending(): void
    {
        $pickup = $this->submitPickup();
        $this->as($this->member)->putJson("/api/pickups/{$pickup->id}", [
            'notes' => 'Updated',
            'items' => [['category_id' => $this->categoryId('Metal'), 'estimated_weight' => 4]],
        ])->assertOk()->assertJsonPath('data.notes', 'Updated')->assertJsonPath('data.estimated_points', 120);

        $this->as($this->admin)->putJson("/api/pickups/{$pickup->id}/status", ['status' => 'approved'])->assertOk();
        $this->as($this->member)->putJson("/api/pickups/{$pickup->id}", ['notes' => 'Again'])->assertStatus(409);
        $this->as($this->member)->deleteJson("/api/pickups/{$pickup->id}")->assertStatus(409);
    }
}
