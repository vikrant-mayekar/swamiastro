<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Astrologer;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class AstrologerAuthController extends Controller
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
            "otp:astrologer:{$cleanPhone}",
            hash('sha256', $otp),
            now()->addMinutes((int) config('swami.otp_ttl_minutes', 5))
        );

        if (!$demoEnabled) {
            Log::info('Production Acharya OTP dispatched', ['phone_tail' => substr($cleanPhone, -4)]);
        }

        return response()->json(array_filter([
            'success' => true,
            'message' => 'OTP sent to Acharya mobile number.',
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
        $cachedHash = Cache::get("otp:astrologer:{$cleanPhone}");
        $demoEnabled = (bool) config('swami.demo_otp_enabled');
        $demoMatches = $demoEnabled && $data['otp'] === (string) config('swami.demo_otp_code', '1234');
        $cacheMatches = is_string($cachedHash) && hash_equals($cachedHash, hash('sha256', $data['otp']));

        if (!$cacheMatches && !$demoMatches) {
            return response()->json([
                'success' => false,
                'message' => $demoEnabled
                    ? 'Invalid OTP entered. Use 1234 for verification.'
                    : 'Invalid or expired OTP entered.',
            ], 422);
        }

        Cache::forget("otp:astrologer:{$cleanPhone}");
        $user = User::where('phone', $cleanPhone)->first();

        if (!$user) {
            return response()->json([
                'success' => false,
                'requires_registration' => true,
                'message' => 'No Acharya account found for this number. Please complete astrologer registration.',
            ], 404);
        }

        $astro = Astrologer::where('user_id', $user->id)->first();
        $isStaffOrAdmin = in_array($user->role, ['admin', 'super_admin'], true) || $user->rbacRoles()->exists();

        if ($user->is_suspended) {
            return response()->json([
                'success' => false,
                'message' => 'This account has been suspended by Swami Astro Admin.',
            ], 403);
        }

        if (($user->role !== 'astrologer' || !$astro) && !$isStaffOrAdmin) {
            return response()->json([
                'success' => false,
                'message' => 'This mobile number belongs to a Customer account. Please use an Acharya or Admin account.',
            ], 403);
        }

        $token = $user->createToken('swami-astro-acharya')->plainTextToken;

        return response()->json([
            'success' => true,
            'token' => $token,
            'user' => $user,
            'astrologer' => $astro,
            'roles' => $user->roleSlugs(),
            'permissions' => $user->effectivePermissions(),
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

        $astro = Astrologer::where('user_id', $user->id)->first();
        $isStaffOrAdmin = in_array($user->role, ['admin', 'super_admin'], true) || $user->rbacRoles()->exists();

        if ($user->is_suspended) {
            return response()->json([
                'success' => false,
                'message' => 'This account has been suspended by Swami Astro Admin.',
            ], 403);
        }

        if (($user->role !== 'astrologer' || !$astro) && !$isStaffOrAdmin) {
            return response()->json([
                'success' => false,
                'message' => 'Access denied. Please use a registered Astrologer or Admin account.',
            ], 403);
        }

        $token = $user->createToken('swami-astro-acharya')->plainTextToken;

        return response()->json([
            'success' => true,
            'token' => $token,
            'user' => $user,
            'astrologer' => $astro,
            'roles' => $user->roleSlugs(),
            'permissions' => $user->effectivePermissions(),
        ]);
    }

    public function register(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'min:2', 'max:120'],
            'phone' => ['required', 'string', 'min:10', 'max:20'],
            'email' => ['required', 'email', 'max:120'],
            'password' => ['required', 'string', 'min:6'],
            'otp' => ['nullable', 'string', 'size:4'],
            'dob' => ['required', 'string', 'max:40'],
            'gender' => ['required', 'in:Male,Female,Other'],
            'city' => ['required', 'string', 'max:120'],
            'languages' => ['required', 'array', 'min:1'],
            'languages.*' => ['string', 'max:40'],
            'specializations' => ['required', 'array', 'min:1'],
            'specializations.*' => ['string', 'max:60'],
            'experience_years' => ['required', 'integer', 'min:0', 'max:70'],
            'bio' => ['required', 'string', 'min:20', 'max:1500'],
            'price_per_min' => ['required', 'integer', 'min:5', 'max:500'],
            'call_rate_per_minute' => ['required', 'integer', 'min:5', 'max:500'],
            'video_price_per_min' => ['required', 'integer', 'min:5', 'max:500'],
            'gov_id_number' => ['required', 'string', 'min:4', 'max:60'],
            'pan_number' => ['required', 'string', 'min:6', 'max:20'],
            'bank_account_name' => ['required', 'string', 'min:2', 'max:120'],
            'bank_account_number' => ['required', 'string', 'min:6', 'max:40'],
            'bank_ifsc' => ['required', 'string', 'min:6', 'max:20'],
            'avatar_base64' => ['nullable', 'string'],
            'gov_id_doc_base64' => ['nullable', 'string'],
            'cert_doc_base64' => ['nullable', 'string'],
        ]);

        if (!empty($data['otp'])) {
            $cleanPhoneForOtp = $this->normalizePhone($data['phone']);
            $cachedHash = Cache::get("otp:astrologer:{$cleanPhoneForOtp}");
            $demoEnabled = (bool) config('swami.demo_otp_enabled');
            $demoMatches = $demoEnabled && $data['otp'] === (string) config('swami.demo_otp_code', '1234');
            $cacheMatches = is_string($cachedHash) && hash_equals($cachedHash, hash('sha256', $data['otp']));
            if (!$cacheMatches && !$demoMatches) {
                return response()->json([
                    'success' => false,
                    'message' => $demoEnabled
                        ? 'Invalid OTP entered. Use 1234 to submit application.'
                        : 'Invalid or expired OTP entered.',
                ], 422);
            }
            Cache::forget("otp:astrologer:{$cleanPhoneForOtp}");
        }

        $cleanPhone = $this->normalizePhone($data['phone']);
        if (User::where('phone', $cleanPhone)->exists()) {
            return response()->json([
                'success' => false,
                'message' => 'An account with this mobile number already exists.',
            ], 422);
        }
        if (User::where('email', $data['email'])->exists()) {
            return response()->json([
                'success' => false,
                'message' => 'An account with this email already exists.',
            ], 422);
        }

        [$user, $astro] = DB::transaction(function () use ($data, $cleanPhone) {
            $user = User::create([
                'role' => 'astrologer',
                'name' => $data['name'],
                'phone' => $cleanPhone,
                'email' => $data['email'],
                'password' => Hash::make($data['password']),
                'gender' => $data['gender'],
                'dob' => $data['dob'],
                'pob' => $data['city'],
                'wallet_balance' => 0,
            ]);

            $slug = Str::slug($data['name']).'-'.random_int(100, 999);
            $avatarUrl = $this->storeBase64Doc($data['avatar_base64'] ?? null, "avatar_{$user->id}");
            $govDoc = $this->storeBase64Doc($data['gov_id_doc_base64'] ?? null, "govid_{$user->id}");
            $certDoc = $this->storeBase64Doc($data['cert_doc_base64'] ?? null, "cert_{$user->id}");

            $astro = Astrologer::create([
                'user_id' => $user->id,
                'slug' => $slug,
                'avatar_url' => $avatarUrl,
                'name' => $data['name'],
                'title' => ($data['specializations'][0] ?? 'Vedic Astrology').' Acharya',
                'city' => $data['city'],
                'experience_years' => $data['experience_years'],
                'specializations' => array_values($data['specializations']),
                'languages' => array_values($data['languages']),
                'rating' => 5.0,
                'reviews_count' => 0,
                'consultations_count' => 0,
                'price_per_min' => $data['price_per_min'],
                'call_rate_per_minute' => $data['call_rate_per_minute'],
                'video_price_per_min' => $data['video_price_per_min'],
                'commission_rate' => 25,
                'online' => false,
                'is_available' => false,
                'availability_state' => 'offline',
                'status_text' => 'Under Review',
                'verified' => false,
                'verification_status' => 'under_review',
                'verification_note' => 'Application submitted. Our Acharya onboarding desk reviews documents within 24 hours.',
                'is_celebrity' => false,
                'modes' => ['chat', 'call', 'video'],
                'bio' => $data['bio'],
                'credentials' => 'Certified Vedic Scholar • '.$data['city'],
                'avatar_config' => [
                    'bg' => '#FFF0DF',
                    'skin' => '#E6A97E',
                    'hair' => '#3B2A1E',
                    'robe' => '#F05A00',
                    'isFemale' => $data['gender'] === 'Female',
                    'hasTilak' => true,
                    'hasBeard' => $data['gender'] === 'Male',
                ],
                'next_available' => 'Pending KYC Approval',
                'gov_id_number' => $data['gov_id_number'],
                'gov_id_doc' => $govDoc,
                'cert_doc' => $certDoc,
                'pan_number' => strtoupper($data['pan_number']),
                'bank_account_name' => $data['bank_account_name'],
                'bank_account_number' => $data['bank_account_number'],
                'bank_ifsc' => strtoupper($data['bank_ifsc']),
            ]);

            return [$user, $astro];
        });

        $token = $user->createToken('swami-astro-acharya')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Acharya application submitted for verification.',
            'token' => $token,
            'user' => $user,
            'astrologer' => $astro,
            'roles' => $user->roleSlugs(),
            'permissions' => $user->effectivePermissions(),
        ], 201);
    }

    public function me(Request $request): JsonResponse
    {
        $user = $request->user();
        $astro = Astrologer::where('user_id', $user->id)->first();
        $isStaffOrAdmin = in_array($user->role, ['admin', 'super_admin'], true) || $user->rbacRoles()->exists();

        if (($user->role !== 'astrologer' || !$astro) && !$isStaffOrAdmin) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        return response()->json([
            'success' => true,
            'user' => $user,
            'astrologer' => $astro,
            'roles' => $user->roleSlugs(),
            'permissions' => $user->effectivePermissions(),
        ]);
    }

    public function resubmitVerification(Request $request): JsonResponse
    {
        $user = $request->user();
        $astro = Astrologer::where('user_id', $user->id)->first();
        if ($user->role !== 'astrologer' || !$astro) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        $data = $request->validate([
            'gov_id_number' => ['nullable', 'string', 'min:4', 'max:60'],
            'pan_number' => ['nullable', 'string', 'min:6', 'max:20'],
            'bank_account_name' => ['nullable', 'string', 'max:120'],
            'bank_account_number' => ['nullable', 'string', 'max:40'],
            'bank_ifsc' => ['nullable', 'string', 'max:20'],
            'bio' => ['nullable', 'string', 'min:20', 'max:1500'],
            'gov_id_doc_base64' => ['nullable', 'string'],
            'cert_doc_base64' => ['nullable', 'string'],
        ]);

        $updates = array_filter([
            'gov_id_number' => $data['gov_id_number'] ?? null,
            'pan_number' => isset($data['pan_number']) ? strtoupper($data['pan_number']) : null,
            'bank_account_name' => $data['bank_account_name'] ?? null,
            'bank_account_number' => $data['bank_account_number'] ?? null,
            'bank_ifsc' => isset($data['bank_ifsc']) ? strtoupper($data['bank_ifsc']) : null,
            'bio' => $data['bio'] ?? null,
        ], fn ($v) => $v !== null);

        if (!empty($data['gov_id_doc_base64'])) {
            $updates['gov_id_doc'] = $this->storeBase64Doc($data['gov_id_doc_base64'], "govid_{$user->id}");
        }
        if (!empty($data['cert_doc_base64'])) {
            $updates['cert_doc'] = $this->storeBase64Doc($data['cert_doc_base64'], "cert_{$user->id}");
        }

        $updates['verification_status'] = 'under_review';
        $updates['verification_note'] = 'Updated documents received and queued for review.';
        $updates['verified'] = false;
        $astro->update($updates);

        return response()->json([
            'success' => true,
            'message' => 'Documents resubmitted successfully.',
            'astrologer' => $astro->fresh(),
        ]);
    }

    private function normalizePhone(string $phone): string
    {
        $digits = preg_replace('/\D/', '', $phone) ?? '';

        return strlen($digits) > 10 ? substr($digits, -10) : $digits;
    }

    private function storeBase64Doc(?string $encoded, string $prefix): ?string
    {
        if (empty($encoded)) {
            return null;
        }
        $raw = base64_decode($encoded, true);
        if ($raw === false || strlen($raw) === 0) {
            return null;
        }
        $filename = $prefix.'_'.Str::random(8).'.jpg';
        Storage::disk('public')->put('astrologer_docs/'.$filename, $raw);

        return '/api/v1/astrologer/docs/'.$filename;
    }
}
