<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Recycling centres, categories and the centre ↔ category pivot.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('recycling_centres', function (Blueprint $table) {
            $table->id();
            $table->string('centre_name');
            $table->text('description')->nullable();
            $table->string('address', 500);
            $table->decimal('latitude', 10, 7);
            $table->decimal('longitude', 10, 7);
            $table->string('phone', 30)->nullable();
            $table->string('opening_hours')->nullable();
            $table->string('image_url', 2048)->nullable();
            $table->enum('status', ['active', 'inactive'])->default('active')->index();
            $table->timestamps();

            $table->index(['latitude', 'longitude']);
        });

        Schema::create('categories', function (Blueprint $table) {
            $table->id();
            $table->string('category_name', 100)->unique();
            $table->text('description')->nullable();
            $table->unsignedInteger('points_per_kg');
            // Used by the mobile "environmental impact" card.
            $table->decimal('co2_saved_per_kg', 6, 2)->default(0);
            $table->string('icon', 100)->nullable();
            $table->enum('status', ['active', 'inactive'])->default('active')->index();
            $table->timestamps();
        });

        Schema::create('centre_categories', function (Blueprint $table) {
            $table->id();
            $table->foreignId('recycling_centre_id')->constrained('recycling_centres')->cascadeOnDelete();
            $table->foreignId('category_id')->constrained('categories')->cascadeOnDelete();

            $table->unique(['recycling_centre_id', 'category_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('centre_categories');
        Schema::dropIfExists('categories');
        Schema::dropIfExists('recycling_centres');
    }
};
