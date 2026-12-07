<?php

namespace App\Http\Concerns;

use Illuminate\Http\JsonResponse;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Pagination\LengthAwarePaginator;

/** Every API response uses the envelope { success, message, data }. */
trait ApiResponse
{
    protected function ok(mixed $data = null, string $message = 'OK', int $status = 200): JsonResponse
    {
        if ($data instanceof JsonResource) {
            $data = $data->resolve(request());
        }

        return response()->json(['success' => true, 'message' => $message, 'data' => $data], $status);
    }

    protected function created(mixed $data = null, string $message = 'Created.'): JsonResponse
    {
        return $this->ok($data, $message, 201);
    }

    /** @param class-string<JsonResource> $resource */
    protected function paginated(LengthAwarePaginator $page, string $resource, string $message = 'OK'): JsonResponse
    {
        return $this->ok([
            'items' => $resource::collection($page->getCollection())->resolve(request()),
            'meta' => [
                'current_page' => $page->currentPage(),
                'per_page' => $page->perPage(),
                'total' => $page->total(),
                'last_page' => $page->lastPage(),
            ],
        ], $message);
    }

    protected function perPage(): int
    {
        return max(1, min(100, (int) request()->query('per_page', 20)));
    }
}
