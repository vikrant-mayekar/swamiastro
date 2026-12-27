<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('astrologers', function (Blueprint $table) {
            $table->foreignId('user_id')->nullable()->after('id')->constrained('users')->nullOnDelete();
            $table->string('avatar_url')->nullable()->after('slug');
            $table->unsignedInteger('call_rate_per_minute')->default(30)->after('price_per_min');
            $table->boolean('is_available')->default(true)->after('online');
        });
    }

    public function down(): void
    {
        Schema::table('astrologers', function (Blueprint $table) {
            $table->dropForeign(['user_id']);
            $table->dropColumn(['user_id', 'avatar_url', 'call_rate_per_minute', 'is_available']);
        });
    }
};
