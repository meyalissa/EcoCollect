<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Services\RewardService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MeController extends Controller
{
    public function show(Request $request, RewardService $rewards): JsonResponse
    {
        $user = $request->user();
        $user->points_balance = $rewards->balance($user);

        return $this->ok(new UserResource($user));
    }
}
