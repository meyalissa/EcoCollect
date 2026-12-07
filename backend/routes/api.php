<?php

use App\Auth\DevAuth;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\CollectionController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\DevAuthController;
use App\Http\Controllers\Api\MeController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\OperatorController;
use App\Http\Controllers\Api\PickupRequestController;
use App\Http\Controllers\Api\RecyclingCentreController;
use App\Http\Controllers\Api\RewardController;
use App\Http\Controllers\Api\RewardTransactionController;
use App\Http\Controllers\Api\UserController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| EcoCollect API (prefix /api) — every response: { success, message, data }
|--------------------------------------------------------------------------
*/

Route::get('/', fn () => response()->json([
    'success' => true,
    'message' => 'EcoCollect API',
    'data' => ['version' => '2.0', 'auth_driver' => config('ecocollect.auth.driver'), 'dev_auth' => DevAuth::enabled()],
]));

// ---- Local development login (never registered outside local/testing) ----
if (DevAuth::enabled()) {
    Route::post('dev/login', [DevAuthController::class, 'login'])->middleware('throttle:30,1');
}

// ---- Public catalogue (optional auth: admins can see inactive records) ----
Route::middleware('api.auth:optional')->group(function () {
    Route::get('centres', [RecyclingCentreController::class, 'index']);
    Route::get('centres/{centre}', [RecyclingCentreController::class, 'show']);
    Route::get('categories', [CategoryController::class, 'index']);
    Route::get('categories/{category}', [CategoryController::class, 'show']);
    Route::get('rewards', [RewardController::class, 'index']);
    Route::get('rewards/{reward}', [RewardController::class, 'show'])->whereNumber('reward');
});

// ---- Authenticated ----
Route::middleware(['api.auth', 'throttle:120,1'])->group(function () {
    Route::get('me', [MeController::class, 'show']);

    // Users (policy-controlled: admin, or self for show/update)
    Route::get('users', [UserController::class, 'index']);
    Route::post('users', [UserController::class, 'store']);
    Route::get('users/{user}', [UserController::class, 'show']);
    Route::put('users/{user}', [UserController::class, 'update']);
    Route::delete('users/{user}', [UserController::class, 'destroy']);
    Route::get('users/{user}/rewards', [RewardController::class, 'userSummary']);
    Route::get('users/{user}/rewards/history', [RewardController::class, 'userHistory']);

    // Pickup requests (scoped per role; policy-controlled)
    Route::get('pickups', [PickupRequestController::class, 'index']);
    Route::post('pickups', [PickupRequestController::class, 'store']);
    Route::get('pickups/{pickup}', [PickupRequestController::class, 'show']);
    Route::put('pickups/{pickup}', [PickupRequestController::class, 'update']);
    Route::put('pickups/{pickup}/status', [PickupRequestController::class, 'updateStatus']);
    Route::delete('pickups/{pickup}', [PickupRequestController::class, 'destroy']);
    Route::put('pickups/{pickup}/collect', [PickupRequestController::class, 'collect'])->middleware('role:operator');

    // Operators
    Route::get('operators/{operator}/assignments', [OperatorController::class, 'assignments'])->middleware('role:admin,operator');
    Route::get('operators/{operator}/assignments/{pickup}', [OperatorController::class, 'assignment'])->middleware('role:admin,operator');

    // Collections
    Route::get('collections', [CollectionController::class, 'index'])->middleware('role:admin,operator');
    Route::get('collections/{collection}', [CollectionController::class, 'show'])->middleware('role:admin,operator');

    // Rewards
    Route::post('rewards/{reward}/redeem', [RewardController::class, 'redeem'])->middleware('role:member');

    // Notifications (own only)
    Route::get('notifications', [NotificationController::class, 'index']);
    Route::put('notifications/read-all', [NotificationController::class, 'markAllRead']);
    Route::put('notifications/{notification}/read', [NotificationController::class, 'markRead'])->whereNumber('notification');

    // ---- Admin only ----
    Route::middleware('role:admin')->group(function () {
        Route::get('dashboard/summary', [DashboardController::class, 'summary']);
        Route::get('operators', [OperatorController::class, 'index']);
        Route::post('pickups/{pickup}/assign', [PickupRequestController::class, 'assign']);
        Route::post('collections/{collection}/verify', [CollectionController::class, 'verify']);
        Route::get('reward-transactions', [RewardTransactionController::class, 'index']);

        Route::post('centres', [RecyclingCentreController::class, 'store']);
        Route::put('centres/{centre}', [RecyclingCentreController::class, 'update']);
        Route::delete('centres/{centre}', [RecyclingCentreController::class, 'destroy']);

        Route::post('categories', [CategoryController::class, 'store']);
        Route::put('categories/{category}', [CategoryController::class, 'update']);
        Route::delete('categories/{category}', [CategoryController::class, 'destroy']);

        Route::post('rewards', [RewardController::class, 'store']);
        Route::put('rewards/{reward}', [RewardController::class, 'update']);
        Route::delete('rewards/{reward}', [RewardController::class, 'destroy']);
    });
});

Route::fallback(fn () => response()->json([
    'success' => false, 'message' => 'Endpoint not found.', 'data' => null,
], 404));
