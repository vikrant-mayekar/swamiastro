<?php

use App\Http\Controllers\Api\AccountController;
use App\Http\Controllers\Api\AdminPortalController;
use App\Http\Controllers\Api\AstroController;
use App\Http\Controllers\Api\AstrologerAuthController;
use App\Http\Controllers\Api\AstrologerPortalController;
use App\Http\Controllers\Api\AstrologerWorkspaceController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ConsultationController;
use App\Http\Controllers\Api\KundliController;
use App\Http\Controllers\Api\WalletMallController;
use App\Http\Middleware\RejectSuspendedUsers;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    Route::get('/health', function () {
        $dbConnected = false;
        try {
            DB::connection()->getPdo();
            $dbConnected = true;
        } catch (\Throwable) {
            $dbConnected = false;
        }

        return response()->json([
            'status' => $dbConnected ? 'ok' : 'degraded',
            'app' => 'Swami Astro API',
            'database' => $dbConnected ? 'connected' : 'error',
            'environment' => app()->environment(),
            'timestamp' => now()->toIso8601String(),
        ], $dbConnected ? 200 : 503);
    });

    // Rate-Limited Public Auth Routes
    Route::middleware('throttle:30,1')->group(function () {
        Route::post('/auth/send-otp', [AuthController::class, 'sendOtp']);
        Route::post('/auth/verify-otp', [AuthController::class, 'verifyOtp']);
        Route::post('/auth/login', [AuthController::class, 'login']);
        Route::post('/auth/register', [AuthController::class, 'register']);
        Route::post('/auth/forgot-password', [AuthController::class, 'forgotPassword']);

        Route::post('/astrologer/auth/send-otp', [AstrologerAuthController::class, 'sendOtp']);
        Route::post('/astrologer/auth/verify-otp', [AstrologerAuthController::class, 'verifyOtp']);
        Route::post('/astrologer/auth/login', [AstrologerAuthController::class, 'login']);
        Route::post('/astrologer/auth/register', [AstrologerAuthController::class, 'register']);
    });
    Route::get('/astrologer/docs/{filename}', [AstrologerPortalController::class, 'docMedia']);

    // Public Discovery Routes
    Route::get('/horoscopes', [AstroController::class, 'horoscopes']);
    Route::get('/panchang', [AstroController::class, 'panchang']);
    Route::get('/astrologers', [AstroController::class, 'astrologers']);
    Route::get('/astrologers/{id}', [AstroController::class, 'astrologerDetail']);
    Route::get('/blogs', [AstroController::class, 'blogs']);
    Route::get('/blogs/{id}', [AstroController::class, 'blogDetail']);
    Route::get('/astromall', [WalletMallController::class, 'astromall']);

    // Authenticated Seeker, Acharya & Admin Routes (Sanctum + Active User Check)
    Route::middleware(['auth:sanctum', RejectSuspendedUsers::class])->group(function () {
        Route::post('/auth/logout', [AuthController::class, 'logout']);
        Route::get('/home', [AstroController::class, 'home']);

        Route::get('/profile', [AccountController::class, 'profile']);
        Route::put('/profile', [AccountController::class, 'updateProfile']);

        Route::post('/astrologers/{id}/toggle-save', [AstroController::class, 'toggleSave']);
        Route::get('/saved-astrologers', [AstroController::class, 'savedAstrologers']);

        Route::get('/kundlis', [KundliController::class, 'index']);
        Route::post('/kundlis', [KundliController::class, 'store']);
        Route::post('/kundli-matching', [KundliController::class, 'matching']);

        Route::get('/rtc/config', [ConsultationController::class, 'rtcConfig']);
        Route::get('/consultations', [ConsultationController::class, 'index']);
        Route::get('/consultations/media/{filename}', [ConsultationController::class, 'media']);
        Route::post('/consultations/start', [ConsultationController::class, 'start']);
        Route::get('/consultations/{id}/sync', [ConsultationController::class, 'sync']);
        Route::post('/consultations/{id}/message', [ConsultationController::class, 'sendMessage']);
        Route::post('/consultations/{id}/typing', [ConsultationController::class, 'typing']);
        Route::post('/consultations/{id}/read', [ConsultationController::class, 'markRead']);
        Route::post('/consultations/{id}/signal', [ConsultationController::class, 'sendSignal']);
        Route::post('/consultations/{id}/tick', [ConsultationController::class, 'tick']);
        Route::post('/consultations/{id}/timeout', [ConsultationController::class, 'timeout']);
        Route::post('/consultations/{id}/end', [ConsultationController::class, 'end']);

        // Astrologer Workspace Consultation Routes
        Route::get('/astrologer/consultations', [AstrologerWorkspaceController::class, 'consultations']);
        Route::post('/astrologer/consultations/{id}/accept', [AstrologerWorkspaceController::class, 'accept']);
        Route::post('/astrologer/consultations/{id}/reject', [AstrologerWorkspaceController::class, 'reject']);
        Route::post('/astrologer/consultations/{id}/message', [AstrologerWorkspaceController::class, 'sendMessage']);
        Route::post('/astrologer/consultations/{id}/typing', [AstrologerWorkspaceController::class, 'typing']);
        Route::post('/astrologer/consultations/{id}/end', [AstrologerWorkspaceController::class, 'end']);

        // Astrologer App Portal & KYC Routes
        Route::get('/astrologer/me', [AstrologerAuthController::class, 'me']);
        Route::post('/astrologer/verification/resubmit', [AstrologerAuthController::class, 'resubmitVerification']);
        Route::post('/astrologer/availability', [AstrologerPortalController::class, 'updateAvailability']);
        Route::get('/astrologer/dashboard', [AstrologerPortalController::class, 'dashboard']);
        Route::get('/astrologer/customers', [AstrologerPortalController::class, 'customers']);
        Route::get('/astrologer/earnings', [AstrologerPortalController::class, 'earnings']);
        Route::post('/astrologer/payouts', [AstrologerPortalController::class, 'requestPayout']);
        Route::get('/astrologer/analytics', [AstrologerPortalController::class, 'analytics']);
        Route::put('/astrologer/profile', [AstrologerPortalController::class, 'updateProfile']);

        // Admin Control Center & RBAC Routes (Permission-Enforced)
        Route::get('/admin/overview', [AdminPortalController::class, 'overview']);
        Route::get('/admin/astrologers', [AdminPortalController::class, 'astrologers']);
        Route::post('/admin/astrologers/{id}/verify', [AdminPortalController::class, 'verifyAstrologer']);
        Route::put('/admin/astrologers/{id}/settings', [AdminPortalController::class, 'updateAstrologerSettings']);
        Route::get('/admin/payouts', [AdminPortalController::class, 'payouts']);
        Route::post('/admin/payouts/{id}/process', [AdminPortalController::class, 'processPayout']);
        Route::get('/admin/users', [AdminPortalController::class, 'users']);
        Route::post('/admin/users/{id}/wallet', [AdminPortalController::class, 'adjustUserWallet']);
        Route::post('/admin/users/{id}/suspend', [AdminPortalController::class, 'toggleUserSuspend']);
        Route::get('/admin/consultations', [AdminPortalController::class, 'consultations']);
        Route::post('/admin/consultations/{id}/force-end', [AdminPortalController::class, 'forceEndConsultation']);
        Route::get('/admin/content', [AdminPortalController::class, 'content']);
        Route::post('/admin/blogs', [AdminPortalController::class, 'storeBlog']);
        Route::delete('/admin/blogs/{id}', [AdminPortalController::class, 'deleteBlog']);
        Route::post('/admin/astromall', [AdminPortalController::class, 'storeMallItem']);
        Route::delete('/admin/astromall/{id}', [AdminPortalController::class, 'deleteMallItem']);
        Route::get('/admin/support', [AdminPortalController::class, 'support']);
        Route::post('/admin/questions/{id}/answer', [AdminPortalController::class, 'answerQuestion']);
        Route::post('/admin/tickets/{id}/status', [AdminPortalController::class, 'updateTicketStatus']);
        Route::post('/admin/notifications/broadcast', [AdminPortalController::class, 'broadcastNotification']);
        Route::get('/admin/roles', [AdminPortalController::class, 'rolesIndex']);
        Route::post('/admin/roles', [AdminPortalController::class, 'storeRole']);
        Route::put('/admin/roles/{id}', [AdminPortalController::class, 'updateRole']);
        Route::delete('/admin/roles/{id}', [AdminPortalController::class, 'deleteRole']);
        Route::post('/admin/users/{id}/roles', [AdminPortalController::class, 'assignUserRoles']);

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
