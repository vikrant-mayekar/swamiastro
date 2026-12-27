<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('astrologers', function (Blueprint $table) {
            $table->id();
            $table->string('slug')->unique();
            $table->string('name');
            $table->string('title');
            $table->unsignedSmallInteger('experience_years');
            $table->json('specializations');
            $table->json('languages');
            $table->decimal('rating', 3, 1)->default(4.8);
            $table->unsignedInteger('reviews_count')->default(0);
            $table->unsignedInteger('consultations_count')->default(0);
            $table->unsignedInteger('price_per_min');
            $table->unsignedInteger('video_price_per_min');
            $table->boolean('online')->default(true);
            $table->string('status_text', 20)->default('Online');
            $table->boolean('verified')->default(true);
            $table->boolean('is_celebrity')->default(false);
            $table->json('modes');
            $table->text('bio');
            $table->string('credentials');
            $table->json('avatar_config');
            $table->string('next_available')->default('Available Now');
            $table->timestamps();
        });

        Schema::create('astrologer_reviews', function (Blueprint $table) {
            $table->id();
            $table->foreignId('astrologer_id')->constrained('astrologers')->cascadeOnDelete();
            $table->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('author_name');
            $table->unsignedTinyInteger('rating');
            $table->string('date_label');
            $table->text('comment');
            $table->string('tag', 50);
            $table->timestamps();
        });

        Schema::create('saved_astrologers', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('astrologer_id')->constrained('astrologers')->cascadeOnDelete();
            $table->timestamps();
            $table->unique(['user_id', 'astrologer_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('saved_astrologers');
        Schema::dropIfExists('astrologer_reviews');
        Schema::dropIfExists('astrologers');
    }
};
