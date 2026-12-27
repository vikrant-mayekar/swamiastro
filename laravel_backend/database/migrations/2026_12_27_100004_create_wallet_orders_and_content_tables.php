<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('wallet_transactions', function (Blueprint $table) {
            $table->id();
            $table->string('txn_id', 30)->unique();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('title');
            $table->string('subtitle');
            $table->unsignedInteger('amount');
            $table->unsignedInteger('bonus')->default(0);
            $table->string('type', 20); // credit | debit
            $table->string('status', 20); // Success | Failed
            $table->string('method', 50);
            $table->string('reason')->nullable();
            $table->timestamps();
        });

        Schema::create('mall_items', function (Blueprint $table) {
            $table->id();
            $table->string('title');
            $table->string('category', 30);
            $table->string('subtitle');
            $table->unsignedInteger('price');
            $table->unsignedInteger('original_price');
            $table->string('duration_or_spec', 60);
            $table->string('badge', 30)->nullable();
            $table->timestamps();
        });

        Schema::create('mall_orders', function (Blueprint $table) {
            $table->id();
            $table->string('order_code', 30)->unique();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('title');
            $table->string('category', 30);
            $table->unsignedInteger('amount');
            $table->string('status', 20)->default('Confirmed');
            $table->timestamps();
        });

        Schema::create('asked_questions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('category', 50);
            $table->text('question');
            $table->string('status', 30)->default('Under Review');
            $table->text('answer')->nullable();
            $table->timestamps();
        });

        Schema::create('blog_posts', function (Blueprint $table) {
            $table->id();
            $table->string('title');
            $table->string('excerpt');
            $table->string('author');
            $table->unsignedInteger('views')->default(100);
            $table->unsignedSmallInteger('read_mins')->default(4);
            $table->string('category', 50);
            $table->string('published_label', 30);
            $table->json('sections');
            $table->timestamps();
        });

        Schema::create('user_notifications', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('title');
            $table->text('body');
            $table->string('type', 30);
            $table->boolean('unread')->default(true);
            $table->string('time_label', 30)->default('Just now');
            $table->timestamps();
        });

        Schema::create('support_tickets', function (Blueprint $table) {
            $table->id();
            $table->string('ticket_code', 30)->unique();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('subject');
            $table->text('message');
            $table->string('status', 30)->default('Open');
            $table->timestamps();
        });

        Schema::create('app_reviews', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->unsignedTinyInteger('rating');
            $table->text('comment')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('app_reviews');
        Schema::dropIfExists('support_tickets');
        Schema::dropIfExists('user_notifications');
        Schema::dropIfExists('blog_posts');
        Schema::dropIfExists('asked_questions');
        Schema::dropIfExists('mall_orders');
        Schema::dropIfExists('mall_items');
        Schema::dropIfExists('wallet_transactions');
    }
};
