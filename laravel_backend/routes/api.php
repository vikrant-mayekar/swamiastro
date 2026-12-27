<?php

use App\Http\Controllers\Api\AccountController;
use App\Http\Controllers\Api\AstroController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ConsultationController;
use App\Http\Controllers\Api\KundliController;
use App\Http\Controllers\Api\WalletMallController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    Route::get('/health', fn () => response()->json(['status' => 'ok', 'app' => 'Swami Astro API']));

    // Public Auth Routes
    Route::post('/auth/send-otp', [AuthController::class, 'sendOtp']);
    Route::post('/auth/verify-otp', [AuthController::class, 'verifyOtp']);
    Route::post('/auth/login', [AuthController::class, 'login']);
    Route::post('/auth/register', [AuthController::class, 'register']);
    Route::post('/auth/forgot-password', [AuthController::class, 'forgotPassword']);

    // Public Discovery Routes
    Route::get('/horoscopes', [AstroController::class, 'horoscopes']);
    Route::get('/panchang', [AstroController::class, 'panchang']);
    Route::get('/astrologers', [AstroController::class, 'astrologers']);
    Route::get('/astrologers/{id}', [AstroController::class, 'astrologerDetail']);
    Route::get('/blogs', [AstroController::class, 'blogs']);
    Route::get('/blogs/{id}', [AstroController::class, 'blogDetail']);
    Route::get('/astromall', [WalletMallController::class, 'astromall']);

    // Authenticated Seeker Routes (Sanctum)
    Route::middleware('auth:sanctum')->group(function () {
        Route::post('/auth/logout', [AuthController::class, 'logout']);
        Route::get('/home', [AstroController::class, 'home']);

        Route::get('/profile', [AccountController::class, 'profile']);
        Route::put('/profile', [AccountController::class, 'updateProfile']);

        Route::post('/astrologers/{id}/toggle-save', [AstroController::class, 'toggleSave']);
        Route::get('/saved-astrologers', [AstroController::class, 'savedAstrologers']);

        Route::get('/kundlis', [KundliController::class, 'index']);
        Route::post('/kundlis', [KundliController::class, 'store']);
        Route::post('/kundli-matching', [KundliController::class, 'matching']);

        Route::get('/consultations', [ConsultationController::class, 'index']);
        Route::post('/consultations/start', [ConsultationController::class, 'start']);
        Route::post('/consultations/{id}/message', [ConsultationController::class, 'sendMessage']);
        Route::post('/consultations/{id}/end', [ConsultationController::class, 'end']);

        Route::get('/bookings', [ConsultationController::class, 'bookings']);
        Route::post('/bookings', [ConsultationController::class, 'createBooking']);
        Route::post('/bookings/{id}/cancel', [ConsultationController::class, 'cancelBooking']);

        Route::get('/wallet', [WalletMallController::class, 'wallet']);
        Route::post('/wallet/recharge', [WalletMallController::class, 'recharge']);
        Route::get('/orders', [WalletMallController::class, 'orders']);
        Route::post('/astromall/order', [WalletMallController::class, 'placeOrder']);
        Route::post('/membership/activate', [WalletMallController::class, 'activateMembership']);
        Route::get('/questions', [WalletMallController::class, 'questions']);
        Route::post('/questions', [WalletMallController::class, 'submitQuestion']);

        Route::get('/notifications', [AccountController::class, 'notifications']);
        Route::post('/notifications/read-all', [AccountController::class, 'markAllRead']);
        Route::post('/reviews', [AccountController::class, 'submitReview']);
        Route::post('/support-tickets', [AccountController::class, 'submitTicket']);
    });
});
