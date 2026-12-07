<?php

namespace App\Http\Controllers\Api;

use App\Enums\TransactionType;
use App\Http\Controllers\Controller;
use App\Http\Resources\RewardTransactionResource;
use App\Models\RewardTransaction;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/** Admin: the full points ledger. */
class RewardTransactionController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $request->validate([
            'type' => ['nullable', Rule::in(TransactionType::values())],
            'user_id' => ['nullable', 'integer'],
        ]);

        $page = RewardTransaction::query()
            ->with(['user', 'pickupRequest'])
            ->when($request->query('type'), fn ($q, $t) => $q->where('transaction_type', $t))
            ->when($request->query('user_id'), fn ($q, $u) => $q->where('user_id', $u))
            ->orderByDesc('created_at')->orderByDesc('id')
            ->paginate($this->perPage());

        return $this->paginated($page, RewardTransactionResource::class);
    }
}
