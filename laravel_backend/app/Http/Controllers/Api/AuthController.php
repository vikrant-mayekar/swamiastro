<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Kundli;
use App\Models\User;
use App\Services\VedicAstroService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function sendOtp(Request $request): JsonResponse
    {
        $data = $request->validate([
            'phone' => ['required', 'string', 'min:10', 'max:20'],
        ]);

        return response()->json([
            'success' => true,
            'message' => 'OTP sent successfully',
            'phone' => $data['phone'],
            'demo_otp' => '1234',
        ]);
    }

    public function verifyOtp(Request $request): JsonResponse
    {
        $data = $request->validate([
            'phone' => ['required', 'string', 'min:10', 'max:20'],
            'otp' => ['required', 'string', 'size:4'],
        ]);

        if ($data['otp'] !== '1234') {
            return response()->json([
                'success' => false,
                'message' => 'Invalid OTP entered. Use 1234 for demo verification.',
            ], 422);
        }

        $cleanPhone = preg_replace('/\D/', '', $data['phone']);
        if (strlen($cleanPhone) > 10) {
            $cleanPhone = substr($cleanPhone, -10);
        }

        $user = User::where('phone', $cleanPhone)->first();
        $isNew = false;

        if (!$user) {
            $isNew = true;
            $user = User::create([
                'name' => 'Seeker '.substr($cleanPhone, -4),
                'phone' => $cleanPhone,
                'email' => "seeker{$cleanPhone}@swamiastro.in",
                'password' => Hash::make('password123'),
                'wallet_balance' => 450,
            ]);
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

        $cleanPhone = substr(preg_replace('/\D/', '', $data['phone']), -10);
        $user = User::where('phone', $cleanPhone)->first();

        if (!$user || !Hash::check($data['password'], $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid mobile number or password.',
            ], 401);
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
            'password' => ['nullable', 'string', 'min:4'],
            'gender' => ['nullable', 'string', 'in:Male,Female,Other'],
            'dob' => ['nullable', 'string', 'max:30'],
            'tob' => ['nullable', 'string', 'max:20'],
            'pob' => ['nullable', 'string', 'max:120'],
            'rashi_id' => ['nullable', 'string', 'max:30'],
        ]);

        $cleanPhone = substr(preg_replace('/\D/', '', $data['phone']), -10);
        $email = $data['email'] ?? "seeker{$cleanPhone}@swamiastro.in";

        $user = User::updateOrCreate(
            ['phone' => $cleanPhone],
            [
                'name' => $data['name'],
                'email' => $email,
                'password' => Hash::make($data['password'] ?? 'password123'),
                'gender' => $data['gender'] ?? 'Male',
                'dob' => $data['dob'] ?? '14 Aug 1996',
                'tob' => $data['tob'] ?? '07:45 AM',
                'pob' => $data['pob'] ?? 'Jaipur, Rajasthan',
                'rashi_id' => $data['rashi_id'] ?? 'leo',
                'wallet_balance' => 450,
            ]
        );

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
}
