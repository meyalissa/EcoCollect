<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Reward catalogue, redemptions, the points ledger and in-app notifications.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('rewards', function (Blueprint $table) {
            $table->id();
            $table->string('reward_name');
            $table->text('description')->nullable();
            // Matches the mobile catalogue filters.
            $table->enum('reward_type', ['recycling_voucher', 'merchandise', 'shopping_voucher', 'lifestyle'])
                ->default('merchandise');
            $table->string('partner')->nullable();
            $table->unsignedInteger('points_required');
            $table->string('image_url', 2048)->nullable();
            $table->unsignedInteger('quantity_available')->default(0);
            $table->enum('status', ['active', 'inactive'])->default('active')->index();
            $table->timestamps();
        });

        Schema::create('reward_redemptions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->restrictOnDelete();
            $table->foreignId('reward_id')->constrained('rewards')->restrictOnDelete();
            $table->unsignedInteger('points_used');
            $table->string('voucher_code', 32)->unique();
            $table->enum('status', ['issued', 'used', 'cancelled'])->default('issued');
            $table->timestamp('redeemed_at');
            $table->timestamps();

            $table->index(['user_id', 'redeemed_at']);
        });

        // The ledger. Balance = SUM(points): earned is positive, redeemed is
        // negative, adjustment may be either.
        Schema::create('reward_transactions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->restrictOnDelete();
            $table->foreignId('pickup_request_id')->nullable()->constrained('pickup_requests')->nullOnDelete();
            $table->foreignId('reward_redemption_id')->nullable()->constrained('reward_redemptions')->nullOnDelete();
            $table->enum('transaction_type', ['earned', 'redeemed', 'adjustment']);
            $table->integer('points');
            $table->string('description');
            $table->timestamps();

            $table->index(['user_id', 'created_at']);
            // Database-level guard against awarding points twice for one pickup.
            // (NULL pickup ids are not considered duplicates.)
            $table->unique(['pickup_request_id', 'transaction_type'], 'reward_tx_pickup_type_unique');
        });

        Schema::create('notifications', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('title');
            $table->text('message');
            $table->string('type', 50)->default('general');
            // Lets the app open the related request when tapped.
            $table->foreignId('pickup_request_id')->nullable()->constrained('pickup_requests')->nullOnDelete();
            $table->boolean('is_read')->default(false);
            $table->timestamps();

            $table->index(['user_id', 'is_read']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('notifications');
        Schema::dropIfExists('reward_transactions');
        Schema::dropIfExists('reward_redemptions');
        Schema::dropIfExists('rewards');
    }
};
