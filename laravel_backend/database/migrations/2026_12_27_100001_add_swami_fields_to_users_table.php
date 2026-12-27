<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('phone', 20)->nullable()->unique()->after('name');
            $table->string('gender', 20)->default('Male')->after('password');
            $table->string('dob', 30)->default('14 Aug 1996')->after('gender');
            $table->string('tob', 20)->default('07:45 AM')->after('dob');
            $table->string('pob', 120)->default('Jaipur, Rajasthan')->after('tob');
            $table->string('rashi_id', 30)->default('leo')->after('pob');
            $table->string('language', 10)->default('en')->after('rashi_id');
            $table->string('theme_color', 20)->default('#F57C00')->after('language');
            $table->unsignedInteger('wallet_balance')->default(450)->after('theme_color');
            $table->boolean('has_daily_pass')->default(false)->after('wallet_balance');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn([
                'phone',
                'gender',
                'dob',
                'tob',
                'pob',
                'rashi_id',
                'language',
                'theme_color',
                'wallet_balance',
                'has_daily_pass',
            ]);
        });
    }
};
