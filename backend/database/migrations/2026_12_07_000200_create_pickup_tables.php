<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Pickup requests and everything attached to them.
 */
return new class extends Migration
{
    private const STATUSES = [
        'pending', 'approved', 'assigned', 'collected',
        'verified', 'completed', 'rejected', 'cancelled',
    ];

    public function up(): void
    {
        Schema::create('pickup_requests', function (Blueprint $table) {
            $table->id();
            $table->string('request_code', 40)->unique();
            // restrictOnDelete: a member with pickup history cannot be hard-deleted.
            $table->foreignId('user_id')->constrained('users')->restrictOnDelete();
            $table->string('collection_address', 500);
            $table->decimal('latitude', 10, 7)->nullable();
            $table->decimal('longitude', 10, 7)->nullable();
            $table->date('preferred_date');
            $table->string('preferred_time', 50);
            $table->text('notes')->nullable();
            $table->decimal('estimated_weight', 8, 2);
            $table->decimal('actual_weight', 8, 2)->nullable();
            $table->enum('status', self::STATUSES)->default('pending');
            // Reason shown to the member for rejected / cancelled requests.
            $table->string('status_reason', 500)->nullable();
            $table->timestamps();

            $table->index(['user_id', 'status']);
            $table->index(['status', 'preferred_date']);
        });

        Schema::create('pickup_items', function (Blueprint $table) {
            $table->id();
            $table->foreignId('pickup_request_id')->constrained('pickup_requests')->cascadeOnDelete();
            $table->foreignId('category_id')->constrained('categories')->restrictOnDelete();
            $table->decimal('estimated_weight', 8, 2);
            $table->decimal('actual_weight', 8, 2)->nullable();
            $table->timestamps();

            $table->unique(['pickup_request_id', 'category_id']);
        });

        Schema::create('pickup_images', function (Blueprint $table) {
            $table->id();
            $table->foreignId('pickup_request_id')->constrained('pickup_requests')->cascadeOnDelete();
            // A URL / object reference only. Files live in S3 from Phase 3.
            $table->string('image_url', 2048);
            $table->enum('image_type', ['recyclable_material', 'collection_verification']);
            $table->timestamps();

            $table->index(['pickup_request_id', 'image_type']);
        });

        Schema::create('pickup_assignments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('pickup_request_id')->unique()->constrained('pickup_requests')->cascadeOnDelete();
            $table->foreignId('operator_id')->constrained('users')->restrictOnDelete();
            $table->foreignId('assigned_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('assigned_at');
            $table->timestamps();

            $table->index('operator_id');
        });

        Schema::create('collection_records', function (Blueprint $table) {
            $table->id();
            $table->foreignId('pickup_request_id')->unique()->constrained('pickup_requests')->cascadeOnDelete();
            $table->foreignId('operator_id')->constrained('users')->restrictOnDelete();
            $table->timestamp('collected_at');
            $table->decimal('actual_weight', 8, 2);
            $table->text('verification_notes')->nullable();
            $table->string('verification_image', 2048)->nullable();
            $table->enum('verification_status', ['pending', 'approved', 'rejected'])->default('pending')->index();
            $table->foreignId('verified_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('verified_at')->nullable();
            $table->timestamps();
        });

        // Audit trail that drives the mobile tracking timeline.
        Schema::create('pickup_status_histories', function (Blueprint $table) {
            $table->id();
            $table->foreignId('pickup_request_id')->constrained('pickup_requests')->cascadeOnDelete();
            $table->enum('status', self::STATUSES);
            $table->foreignId('changed_by')->nullable()->constrained('users')->nullOnDelete();
            $table->string('note', 500)->nullable();
            $table->timestamp('created_at')->useCurrent();

            $table->index(['pickup_request_id', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pickup_status_histories');
        Schema::dropIfExists('collection_records');
        Schema::dropIfExists('pickup_assignments');
        Schema::dropIfExists('pickup_images');
        Schema::dropIfExists('pickup_items');
        Schema::dropIfExists('pickup_requests');
    }
};
