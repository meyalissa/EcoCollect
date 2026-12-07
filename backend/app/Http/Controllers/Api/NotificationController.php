<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\NotificationResource;
use App\Models\Notification;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/** Always scoped to the signed-in user: other users' notifications are 404. */
class NotificationController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $page = Notification::where('user_id', $user->id)
            ->when($request->boolean('unread'), fn ($q) => $q->where('is_read', false))
            ->orderByDesc('created_at')->orderByDesc('id')
            ->paginate($this->perPage());

        $response = $this->paginated($page, NotificationResource::class);
        $payload = $response->getData(true);
        $payload['data']['unread_count'] = Notification::where('user_id', $user->id)->where('is_read', false)->count();

        return response()->json($payload);
    }

    public function markRead(Request $request, int $notification): JsonResponse
    {
        $n = Notification::where('user_id', $request->user()->id)->findOrFail($notification);
        $n->is_read = true;
        $n->save();

        return $this->ok(new NotificationResource($n), 'Notification marked as read.');
    }

    public function markAllRead(Request $request): JsonResponse
    {
        $count = Notification::where('user_id', $request->user()->id)->where('is_read', false)->update(['is_read' => true]);

        return $this->ok(['updated' => $count], 'All notifications marked as read.');
    }
}
