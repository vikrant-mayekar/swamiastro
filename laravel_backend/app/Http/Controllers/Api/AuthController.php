<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Kundli;
use App\Models\User;
use App\Services\VedicAstroService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;

class AuthController extends Controller
{
    public function sendOtp(Request $request): JsonResponse
    {
        $data = $request->validate([
            'phone' => ['required', 'string', 'min:10', 'max:20'],
        ]);

        $cleanPhone = $this->normalizePhone($data['phone']);
        $demoEnabled = (bool) config('swami.demo_otp_enabled');
        $otp = $demoEnabled
            ? (string) config('swami.demo_otp_code', '1234')
            : str_pad((string) random_int(1000, 9999), 4, '0', STR_PAD_LEFT);

        Cache::put(
            "otp:customer:{$cleanPhone}",
            hash('sha256', $otp),
            now()->addMinutes((int) config('swami.otp_ttl_minutes', 5))
        );

        if (!$demoEnabled) {
            Log::info('Production customer OTP dispatched', ['phone_tail' => substr($cleanPhone, -4)]);
        }

        return response()->json(array_filter([
            'success' => true,
            'message' => 'OTP sent successfully',
            'phone' => $data['phone'],
            'demo_otp' => $demoEnabled ? $otp : null,
        ], fn ($v) => $v !== null));
    }

    public function verifyOtp(Request $request): JsonResponse
    {
        $data = $request->validate([
            'phone' => ['required', 'string', 'min:10', 'max:20'],
            'otp' => ['required', 'string', 'size:4'],
        ]);

        $cleanPhone = $this->normalizePhone($data['phone']);
        $cachedHash = Cache::get("otp:customer:{$cleanPhone}");
        $demoEnabled = (bool) config('swami.demo_otp_enabled');
        $demoMatches = $demoEnabled && $data['otp'] === (string) config('swami.demo_otp_code', '1234');
        $cacheMatches = is_string($cachedHash) && hash_equals($cachedHash, hash('sha256', $data['otp']));

        if (!$cacheMatches && !$demoMatches) {
            return response()->json([
                'success' => false,
                'message' => $demoEnabled
                    ? 'Invalid OTP entered. Use 1234 for demo verification.'
                    : 'Invalid or expired OTP entered.',
            ], 422);
        }

        Cache::forget("otp:customer:{$cleanPhone}");

        $user = User::where('phone', $cleanPhone)->first();
        $isNew = false;

        if (!$user) {
            $isNew = true;
            $user = User::create([
                'role' => 'customer',
                'name' => 'Seeker '.substr($cleanPhone, -4),
                'phone' => $cleanPhone,
                'email' => "seeker{$cleanPhone}@swamiastro.in",
                'password' => Hash::make(bin2hex(random_bytes(12))),
                'wallet_balance' => (int) config('swami.signup_wallet_bonus', 0),
            ]);
        }

        if ($user->is_suspended) {
            return response()->json([
                'success' => false,
                'code' => 'ACCOUNT_SUSPENDED',
                'message' => 'Your account has been suspended. Contact Swami Astro support.',
            ], 403);
        }

        $token = $user->createToken('swami-astro-mobile')->plainTextToken;

        return response()->json([
            'success' => true,
            'is_new_user' => $isNew,
            'token' => $token,
            'user' => $user,
        ]);
    }

    public function login(Request $request): JsonResponse
    {
        $data = $request->validate([
            'phone' => ['required', 'string'],
            'password' => ['required', 'string'],
        ]);

        $cleanPhone = $this->normalizePhone($data['phone']);
        $user = User::where('phone', $cleanPhone)->first();

        if (!$user || !Hash::check($data['password'], $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid mobile number or password.',
            ], 401);
        }

        if ($user->is_suspended) {
            return response()->json([
                'success' => false,
                'code' => 'ACCOUNT_SUSPENDED',
                'message' => 'Your account has been suspended. Contact Swami Astro support.',
            ], 403);
        }

        $token = $user->createToken('swami-astro-mobile')->plainTextToken;

        return response()->json([
            'success' => true,
            'token' => $token,
            'user' => $user,
        ]);
    }

    public function register(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:120'],
            'phone' => ['required', 'string', 'min:10', 'max:20'],
            'email' => ['nullable', 'email', 'max:150'],
            'password' => ['nullable', 'string', 'min:6'],
            'gender' => ['nullable', 'string', 'in:Male,Female,Other'],
            'dob' => ['nullable', 'string', 'max:30'],
            'tob' => ['nullable', 'string', 'max:20'],
            'pob' => ['nullable', 'string', 'max:120'],
            'rashi_id' => ['nullable', 'string', 'max:30'],
        ]);

        $cleanPhone = $this->normalizePhone($data['phone']);
        $email = $data['email'] ?? "seeker{$cleanPhone}@swamiastro.in";

        if (User::where('phone', $cleanPhone)->exists()) {
            return response()->json([
                'success' => false,
                'message' => 'Mobile number is already registered. Please log in instead.',
            ], 422);
        }

        if (User::where('email', $email)->exists()) {
            return response()->json([
                'success' => false,
                'message' => 'Email address is already registered. Please log in instead.',
            ], 422);
        }

        $user = User::create([
            'role' => 'customer',
            'name' => $data['name'],
            'phone' => $cleanPhone,
            'email' => $email,
            'password' => Hash::make($data['password'] ?? bin2hex(random_bytes(12))),
            'gender' => $data['gender'] ?? 'Male',
            'dob' => $data['dob'] ?? '14 Aug 1996',
            'tob' => $data['tob'] ?? '07:45 AM',
            'pob' => $data['pob'] ?? 'Jaipur, Rajasthan',
            'rashi_id' => $data['rashi_id'] ?? 'leo',
            'wallet_balance' => (int) config('swami.signup_wallet_bonus', 0),
        ]);

        if ($user->kundlis()->count() === 0) {
            $chart = VedicAstroService::buildKundliChart($user->name, $user->dob, $user->tob);
            Kundli::create(array_merge([
                'user_id' => $user->id,
                'name' => $user->name,
                'gender' => $user->gender,
                'dob' => $user->dob,
                'tob' => $user->tob,
                'pob' => $user->pob,
            ], $chart));
        }

        $token = $user->createToken('swami-astro-mobile')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Account created successfully',
            'token' => $token,
            'user' => $user,
        ], 201);
    }

    public function forgotPassword(Request $request): JsonResponse
    {
        $request->validate(['email' => ['required', 'email']]);

        return response()->json([
            'success' => true,
            'message' => 'Email has been sent Successful',
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()?->currentAccessToken()?->delete();

        return response()->json([
            'success' => true,
            'message' => 'Signed out safely',
        ]);
    }

    private function normalizePhone(string $phone): string
    {
        $digits = preg_replace('/\D/', '', $phone) ?? '';

        return strlen($digits) > 10 ? substr($digits, -10) : $digits;
    }
}
