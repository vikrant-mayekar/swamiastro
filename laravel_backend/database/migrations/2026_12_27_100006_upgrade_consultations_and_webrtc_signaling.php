<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('consultations', function (Blueprint $table) {
            $table->string('call_state', 24)->default('connected')->after('status');
            $table->unsignedInteger('rate_per_min')->default(20)->after('cost');
            $table->boolean('user_typing')->default(false)->after('last_message');
            $table->boolean('astro_typing')->default(false)->after('user_typing');
            $table->unsignedInteger('unread_user_count')->default(0)->after('astro_typing');
            $table->unsignedInteger('unread_astro_count')->default(0)->after('unread_user_count');
            $table->json('rtc_offer')->nullable()->after('messages');
            $table->json('rtc_answer')->nullable()->after('rtc_offer');
            $table->string('end_reason', 50)->nullable()->after('rtc_answer');
            $table->timestamp('accepted_at')->nullable()->after('end_reason');
            $table->timestamp('last_billed_at')->nullable()->after('accepted_at');
            $table->timestamp('ended_at')->nullable()->after('last_billed_at');
        });

        Schema::create('consultation_messages', function (Blueprint $table) {
            $table->id();
            $table->foreignId('consultation_id')->constrained('consultations')->cascadeOnDelete();
            $table->string('sender_role', 16); // user | astro | system
            $table->string('message_type', 20)->default('text'); // text | image | document | audio
            $table->text('body');
            $table->string('attachment_name')->nullable();
            $table->string('attachment_url')->nullable();
            $table->unsignedInteger('attachment_size')->nullable();
            $table->unsignedInteger('duration_secs')->nullable();
            $table->timestamp('read_at')->nullable();
            $table->timestamps();
        });

        Schema::create('rtc_signals', function (Blueprint $table) {
            $table->id();
            $table->foreignId('consultation_id')->constrained('consultations')->cascadeOnDelete();
            $table->string('sender_role', 16); // user | astro
            $table->string('signal_type', 24); // offer | answer | ice_candidate | hangup | renegotiate
            $table->json('payload');
            $table->boolean('consumed')->default(false);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('rtc_signals');
        Schema::dropIfExists('consultation_messages');

        Schema::table('consultations', function (Blueprint $table) {
            $table->dropColumn([
                'call_state',
                'rate_per_min',
                'user_typing',
                'astro_typing',
                'unread_user_count',
                'unread_astro_count',
                'rtc_offer',
                'rtc_answer',
                'end_reason',
                'accepted_at',
                'last_billed_at',
                'ended_at',
            ]);
        });
    }
};
