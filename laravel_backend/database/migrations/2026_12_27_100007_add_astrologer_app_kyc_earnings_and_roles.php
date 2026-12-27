<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('role', 20)->default('customer')->after('id');
        });

        Schema::table('astrologers', function (Blueprint $table) {
            $table->string('city', 120)->nullable()->after('title');
            $table->string('verification_status', 24)->default('approved')->after('verified');
            $table->text('verification_note')->nullable()->after('verification_status');
            $table->string('availability_state', 24)->default('online')->after('is_available');
            $table->unsignedTinyInteger('commission_rate')->default(25)->after('video_price_per_min');
            $table->string('gov_id_number', 60)->nullable()->after('next_available');
            $table->string('gov_id_doc')->nullable()->after('gov_id_number');
            $table->string('cert_doc')->nullable()->after('gov_id_doc');
            $table->string('pan_number', 30)->nullable()->after('cert_doc');
            $table->string('bank_account_name', 120)->nullable()->after('pan_number');
            $table->string('bank_account_number', 40)->nullable()->after('bank_account_name');
            $table->string('bank_ifsc', 20)->nullable()->after('bank_account_number');
            $table->boolean('push_notifications')->default(true)->after('bank_ifsc');
            $table->boolean('call_alerts')->default(true)->after('push_notifications');
            $table->boolean('chat_alerts')->default(true)->after('call_alerts');
        });

        Schema::create('astrologer_payouts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('astrologer_id')->constrained('astrologers')->cascadeOnDelete();
            $table->string('payout_code', 30)->unique();
            $table->unsignedInteger('gross_amount');
            $table->unsignedInteger('commission_amount');
            $table->unsignedInteger('net_amount');
            $table->string('bank_summary');
            $table->string('status', 24)->default('Processing'); // Processing | Settled | Rejected
            $table->timestamp('processed_at')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('astrologer_payouts');

        Schema::table('astrologers', function (Blueprint $table) {
            $table->dropColumn([
                'city',
                'verification_status',
                'verification_note',
                'availability_state',
                'commission_rate',
                'gov_id_number',
                'gov_id_doc',
                'cert_doc',
                'pan_number',
                'bank_account_name',
                'bank_account_number',
                'bank_ifsc',
                'push_notifications',
                'call_alerts',
                'chat_alerts',
            ]);
        });

        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn('role');
        });
    }
};
