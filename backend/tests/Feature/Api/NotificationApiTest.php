<?php

namespace Tests\Feature\Api;

use App\Models\Notification;

class NotificationApiTest extends ApiTestCase
{
    public function test_user_lists_and_marks_own_notifications(): void
    {
        $this->submitPickup();

        $data = $this->as($this->member)->getJson('/api/notifications')->assertOk()->json('data');
        $this->assertSame(1, $data['unread_count']);
        $id = $data['items'][0]['id'];

        $this->as($this->member)->putJson("/api/notifications/{$id}/read")->assertOk()->assertJsonPath('data.is_read', true);
        $this->as($this->member)->getJson('/api/notifications?unread=1')->assertJsonPath('data.meta.total', 0);
    }

    public function test_user_cannot_touch_another_users_notifications(): void
    {
        $this->submitPickup();
        $adminNote = Notification::where('user_id', $this->admin->id)->first();

        $this->as($this->member)->putJson("/api/notifications/{$adminNote->id}/read")->assertNotFound();
        $this->assertFalse($adminNote->fresh()->is_read);
    }

    public function test_mark_all_read(): void
    {
        $this->submitPickup();
        $this->submitPickup();
        $this->as($this->member)->putJson('/api/notifications/read-all')->assertOk()->assertJsonPath('data.updated', 2);
    }
}
