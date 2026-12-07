<?php

namespace App\Http\Controllers\Api;

use App\Enums\PickupStatus;
use App\Enums\TransactionType;
use App\Enums\UserRole;
use App\Enums\VerificationStatus;
use App\Http\Controllers\Controller;
use App\Models\CollectionRecord;
use App\Models\PickupItem;
use App\Models\PickupRequest;
use App\Models\RewardRedemption;
use App\Models\RewardTransaction;
use App\Models\User;
use Illuminate\Http\JsonResponse;

/** Admin dashboard KPIs (feeds the admin_web overview page). */
class DashboardController extends Controller
{
    public function summary(): JsonResponse
    {
        $byStatus = PickupRequest::query()
            ->selectRaw('status, COUNT(*) as total')
            ->groupBy('status')
            ->pluck('total', 'status');

        $byCategory = PickupItem::query()
            ->join('categories', 'categories.id', '=', 'pickup_items.category_id')
            ->join('pickup_requests', 'pickup_requests.id', '=', 'pickup_items.pickup_request_id')
            ->where('pickup_requests.status', PickupStatus::Completed->value)
            ->selectRaw('categories.category_name as category, SUM(pickup_items.actual_weight) as kg')
            ->groupBy('categories.category_name')
            ->orderByDesc('kg')
            ->get()
            ->map(fn ($r) => ['category' => $r->category, 'kg' => round((float) $r->kg, 2)]);

        return $this->ok([
            'members' => User::where('role', UserRole::Member->value)->count(),
            'operators' => User::where('role', UserRole::Operator->value)->count(),
            'pickups_total' => (int) $byStatus->sum(),
            'pickups_by_status' => collect(PickupStatus::values())->mapWithKeys(fn ($s) => [$s => (int) ($byStatus[$s] ?? 0)]),
            'awaiting_verification' => CollectionRecord::where('verification_status', VerificationStatus::Pending->value)->count(),
            'kg_collected' => round((float) PickupRequest::where('status', PickupStatus::Completed->value)->sum('actual_weight'), 2),
            'kg_by_category' => $byCategory,
            'points_issued' => (int) RewardTransaction::where('transaction_type', TransactionType::Earned->value)->sum('points'),
            'points_redeemed' => (int) -RewardTransaction::where('transaction_type', TransactionType::Redeemed->value)->sum('points'),
            'redemptions' => RewardRedemption::count(),
        ]);
    }
}
