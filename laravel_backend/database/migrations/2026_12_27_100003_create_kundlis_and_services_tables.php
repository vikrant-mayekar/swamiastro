<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('kundlis', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('name');
            $table->string('gender', 20)->default('Male');
            $table->string('dob', 30);
            $table->string('tob', 20);
            $table->string('pob', 120);
            $table->string('lagna_sign', 30);
            $table->string('moon_sign', 30);
            $table->string('nakshatra', 50);
            $table->json('lagna_houses');
            $table->json('navamsa_houses');
            $table->json('planets');
            $table->json('dashas');
            $table->timestamps();
        });

        Schema::create('consultations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('astrologer_id')->constrained('astrologers')->cascadeOnDelete();
            $table->string('mode', 20)->default('chat');
            $table->unsignedInteger('duration_mins')->default(1);
            $table->unsignedInteger('cost')->default(0);
            $table->string('status', 20)->default('Active');
            $table->text('last_message')->nullable();
            $table->json('messages');
            $table->timestamps();
        });

        Schema::create('bookings', function (Blueprint $table) {
            $table->id();
            $table->string('booking_code', 30)->unique();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('astrologer_id')->constrained('astrologers')->cascadeOnDelete();
            $table->string('mode', 20);
            $table->string('date', 40);
            $table->string('slot', 30);
            $table->unsignedInteger('duration_mins')->default(15);
            $table->unsignedInteger('price');
            $table->string('status', 20)->default('Upcoming');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('bookings');
        Schema::dropIfExists('consultations');
        Schema::dropIfExists('kundlis');
    }
};
