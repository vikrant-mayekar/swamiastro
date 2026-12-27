<?php

namespace Tests\Feature;

use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class SwamiAstroApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DatabaseSeeder::class);
    }

    public function test_health_and_public_discovery_endpoints(): void
    {
        $this->getJson('/api/v1/health')
            ->assertOk()
            ->assertJson(['status' => 'ok']);

        $this->getJson('/api/v1/astrologers')
            ->assertOk()
            ->assertJsonCount(21, 'astrologers');

        $this->getJson('/api/v1/astrologers?mode=chat&search=Meera')
            ->assertOk()
            ->assertJsonCount(1, 'astrologers');

        $this->getJson('/api/v1/horoscopes')
            ->assertOk()
            ->assertJsonCount(12, 'horoscopes');

        $this->getJson('/api/v1/panchang')
            ->assertOk()
            ->assertJsonPath('panchang.nakshatra', 'Uttara Bhadrapada');
    }

    public function test_otp_auth_and_home_flow(): void
    {
        $this->postJson('/api/v1/auth/send-otp', ['phone' => '9876543210'])
            ->assertOk()
            ->assertJson(['demo_otp' => '1234']);

        $this->postJson('/api/v1/auth/verify-otp', ['phone' => '9876543210', 'otp' => '0000'])
            ->assertStatus(422);

        $verify = $this->postJson('/api/v1/auth/verify-otp', ['phone' => '9876543210', 'otp' => '1234'])
            ->assertOk()
            ->assertJsonStructure(['token', 'user']);

        $token = $verify->json('token');

        $this->withToken($token)
            ->getJson('/api/v1/home')
            ->assertOk()
            ->assertJsonPath('user.name', 'Aarav Sharma')
            ->assertJsonCount(12, 'horoscopes');
    }

    public function test_kundli_generation_and_matching(): void
    {
        $token = $this->postJson('/api/v1/auth/verify-otp', ['phone' => '9876543210', 'otp' => '1234'])
            ->json('token');

        $this->withToken($token)
            ->postJson('/api/v1/kundlis', [
                'name' => 'Rohan Mehta',
                'gender' => 'Male',
                'dob' => '10 Mar 1995',
                'tob' => '06:30 AM',
                'pob' => 'Mumbai, Maharashtra',
            ])
            ->assertCreated()
            ->assertJsonPath('kundli.name', 'Rohan Mehta')
            ->assertJsonCount(12, 'kundli.lagna_houses')
            ->assertJsonCount(12, 'kundli.navamsa_houses');

        $this->withToken($token)
            ->postJson('/api/v1/kundli-matching', [
                'boy_name' => 'Aarav',
                'boy_dob' => '14 Aug 1996',
                'girl_name' => 'Ananya',
                'girl_dob' => '22 Nov 1998',
            ])
            ->assertOk()
            ->assertJsonPath('matching.max_score', 36);
    }

    public function test_wallet_recharge_booking_consultation_and_orders(): void
    {
        $token = $this->postJson('/api/v1/auth/verify-otp', ['phone' => '9876543210', 'otp' => '1234'])
            ->json('token');

        // Simulated failed payment does not change balance (starts at 450)
        $this->withToken($token)
            ->postJson('/api/v1/wallet/recharge', [
                'amount' => 500,
                'bonus' => 75,
                'method' => 'Google Pay UPI',
                'simulate_failure' => true,
            ])
            ->assertStatus(402)
            ->assertJsonPath('wallet_balance', 450);

        // Successful recharge adds amount + bonus (450 + 575 = 1025)
        $this->withToken($token)
            ->postJson('/api/v1/wallet/recharge', [
                'amount' => 500,
                'bonus' => 75,
                'method' => 'Google Pay UPI',
            ])
            ->assertOk()
            ->assertJsonPath('wallet_balance', 1025);

        // Book an appointment (15 mins * 30 call_rate = 450 -> 1025 - 450 = 575)
        $booking = $this->withToken($token)
            ->postJson('/api/v1/bookings', [
                'astrologer_id' => 1,
                'mode' => 'Call',
                'date' => '30 Dec 2026',
                'slot' => '04:00 PM',
                'duration_mins' => 15,
            ])
            ->assertCreated()
            ->assertJsonPath('wallet_balance', 575);

        $bookingId = $booking->json('booking.id');
        $this->withToken($token)
            ->postJson("/api/v1/bookings/{$bookingId}/cancel")
            ->assertOk()
            ->assertJsonPath('booking.status', 'Cancelled');

        // Start & end chat consultation
        $con = $this->withToken($token)
            ->postJson('/api/v1/consultations/start', [
                'astrologer_id' => 1,
                'mode' => 'chat',
            ])
            ->assertCreated();

        $conId = $con->json('consultation.id');
        $this->withToken($token)
            ->postJson("/api/v1/consultations/{$conId}/message", ['text' => 'Career timeline?'])
            ->assertOk();

        $this->withToken($token)
            ->postJson("/api/v1/consultations/{$conId}/end", ['duration_mins' => 2])
            ->assertOk()
            ->assertJsonPath('consultation.status', 'Completed');

        // Profile update & review
        $this->withToken($token)
            ->putJson('/api/v1/profile', ['theme_color' => '#E65100', 'language' => 'hi'])
            ->assertOk()
            ->assertJsonPath('user.theme_color', '#E65100');

        $this->withToken($token)
            ->postJson('/api/v1/reviews', ['rating' => 5, 'comment' => 'Great guidance'])
            ->assertCreated();
    }

    public function test_realtime_chat_call_signaling_astrologer_sync_and_billing(): void
    {
        $token = $this->postJson('/api/v1/auth/verify-otp', ['phone' => '9876543210', 'otp' => '1234'])
            ->json('token');

        $this->withToken($token)
            ->getJson('/api/v1/rtc/config')
            ->assertOk()
            ->assertJsonStructure(['success', 'ice_servers']);

        // Offline astrologer (#5 is offline in seed) cannot accept audio/video call
        $this->withToken($token)
            ->postJson('/api/v1/consultations/start', [
                'astrologer_id' => 5,
                'mode' => 'video',
            ])
            ->assertStatus(422)
            ->assertJsonPath('code', 'ASTROLOGER_UNAVAILABLE');

        // Customer initiates video call with online astrologer #1
        $videoCall = $this->withToken($token)
            ->postJson('/api/v1/consultations/start', [
                'astrologer_id' => 1,
                'mode' => 'video',
            ])
            ->assertCreated()
            ->assertJsonPath('consultation.call_state', 'ringing');

        $callId = $videoCall->json('consultation.id');

        // Customer sends WebRTC SDP offer
        $this->withToken($token)
            ->postJson("/api/v1/consultations/{$callId}/signal", [
                'signal_type' => 'offer',
                'sender_role' => 'user',
                'payload' => ['sdp' => 'v=0...', 'type' => 'offer'],
            ])
            ->assertCreated();

        // Astrologer workspace lists ringing call with seeker profile
        $this->withToken($token)
            ->getJson('/api/v1/astrologer/consultations?astrologer_id=1')
            ->assertOk()
            ->assertJsonPath('consultations.0.id', $callId);

        // Astrologer accepts call & sends answer signal
        $this->withToken($token)
            ->postJson("/api/v1/astrologer/consultations/{$callId}/accept")
            ->assertOk()
            ->assertJsonPath('consultation.call_state', 'connected');

        $this->withToken($token)
            ->postJson("/api/v1/consultations/{$callId}/signal", [
                'signal_type' => 'answer',
                'sender_role' => 'astro',
                'payload' => ['sdp' => 'v=0-ans', 'type' => 'answer'],
            ])
            ->assertCreated();

        // Customer polls /sync and receives answer + unread count
        $this->withToken($token)
            ->getJson("/api/v1/consultations/{$callId}/sync?role=user&after_id=0")
            ->assertOk()
            ->assertJsonPath('consultation.call_state', 'connected')
            ->assertJsonCount(1, 'signals');

        // Live per-minute tick bills 1 minute @ 40 = 40 (450 -> 410)
        $this->withToken($token)
            ->postJson("/api/v1/consultations/{$callId}/tick", ['elapsed_secs' => 30])
            ->assertOk()
            ->assertJsonPath('wallet_balance', 410)
            ->assertJsonPath('billed_mins', 1);

        // Persistent chat attachment + typing + astrologer reply
        $this->withToken($token)
            ->postJson("/api/v1/consultations/{$callId}/typing", ['typing' => true])
            ->assertOk();

        $this->withToken($token)
            ->postJson("/api/v1/consultations/{$callId}/message", [
                'message_type' => 'document',
                'text' => 'My Birth Kundli PDF',
                'attachment_name' => 'kundli.pdf',
                'attachment_base64' => base64_encode('PDF_SAMPLE_DATA'),
            ])
            ->assertOk()
            ->assertJsonPath('message_item.message_type', 'document');

        $this->withToken($token)
            ->postJson("/api/v1/astrologer/consultations/{$callId}/message", [
                'text' => 'Checked your chart, Saturn transit is supportive.',
            ])
            ->assertOk()
            ->assertJsonPath('message_item.sender_role', 'astro');

        $this->withToken($token)
            ->postJson("/api/v1/consultations/{$callId}/read")
            ->assertOk();

        $this->withToken($token)
            ->postJson("/api/v1/astrologer/consultations/{$callId}/end", ['duration_mins' => 2])
            ->assertOk()
            ->assertJsonPath('wallet_balance', 370)
            ->assertJsonPath('consultation.call_state', 'ended');
    }

    public function test_astrologer_app_registration_kyc_sync_and_payout_flow(): void
    {
        $this->seed();

        // 1. New Astrologer registration creates unapproved account & blocks going online
        $regRes = $this->postJson('/api/v1/astrologer/auth/register', [
            'name' => 'Acharya Vikramaditya',
            'phone' => '9876501122',
            'email' => 'vikram.acharya@swamiastro.in',
            'password' => 'acharya123',
            'otp' => '1234',
            'dob' => '05 Mar 1982',
            'gender' => 'Male',
            'city' => 'Ujjain, Madhya Pradesh',
            'languages' => ['Hindi', 'Sanskrit', 'English'],
            'specializations' => ['Vedic Astrology', 'Vastu'],
            'experience_years' => 14,
            'bio' => 'Traditional Ujjain Vedic astrologer with 14 years of Panchang and Muhurat guidance.',
            'price_per_min' => 30,
            'call_rate_per_minute' => 45,
            'video_price_per_min' => 60,
            'gov_id_number' => 'AADHAAR-9900-1122',
            'pan_number' => 'ABCDE5566G',
            'bank_account_name' => 'Vikramaditya Joshi',
            'bank_account_number' => '5010099887766',
            'bank_ifsc' => 'HDFC0001234',
            'gov_id_doc_base64' => base64_encode('GOV_ID_SAMPLE'),
            'cert_doc_base64' => base64_encode('CERT_SAMPLE'),
        ])->assertCreated()
            ->assertJsonPath('user.role', 'astrologer')
            ->assertJsonPath('astrologer.verification_status', 'under_review');

        $newAstroToken = $regRes->json('token');
        $newAstroId = $regRes->json('astrologer.id');

        $this->withToken($newAstroToken)
            ->postJson('/api/v1/astrologer/availability', ['availability_state' => 'online'])
            ->assertStatus(422)
            ->assertJsonPath('code', 'VERIFICATION_REQUIRED');

        $this->withToken($newAstroToken)
            ->postJson('/api/v1/astrologer/verification/resubmit', [
                'gov_id_number' => 'AADHAAR-9900-1123',
            ])
            ->assertOk()
            ->assertJsonPath('astrologer.verification_status', 'under_review');

        // Customer login & attempt to call unapproved astrologer fails
        $custToken = $this->postJson('/api/v1/auth/login', [
            'phone' => '9876543210',
            'password' => 'password123',
        ])->assertOk()->json('token');

        $this->withToken($custToken)
            ->postJson('/api/v1/consultations/start', [
                'astrologer_id' => $newAstroId,
                'mode' => 'chat',
            ])
            ->assertStatus(422)
            ->assertJsonPath('code', 'ASTROLOGER_UNAVAILABLE');

        // Customer cannot use Astrologer App login or portal APIs
        $this->postJson('/api/v1/astrologer/auth/login', [
            'phone' => '9876543210',
            'password' => 'password123',
        ])->assertStatus(403);

        app('auth')->forgetGuards();
        $this->withToken($custToken)
            ->getJson('/api/v1/astrologer/dashboard')
            ->assertStatus(403);

        // 2. Seeded verified Astrologer (Acharya Meera Sharma - 9876540001) logs in
        $astroLogin = $this->postJson('/api/v1/astrologer/auth/login', [
            'phone' => '9876540001',
            'password' => 'password123',
        ])->assertOk()
            ->assertJsonPath('user.role', 'astrologer')
            ->assertJsonPath('astrologer.verification_status', 'approved');

        $astroToken = $astroLogin->json('token');
        $meeraId = $astroLogin->json('astrologer.id');

        // Availability sync: Busy blocks customer call, Online enables it
        app('auth')->forgetGuards();
        $this->withToken($astroToken)
            ->postJson('/api/v1/astrologer/availability', ['availability_state' => 'busy'])
            ->assertOk()
            ->assertJsonPath('astrologer.is_available', false);

        app('auth')->forgetGuards();
        $this->withToken($custToken)
            ->postJson('/api/v1/consultations/start', [
                'astrologer_id' => $meeraId,
                'mode' => 'call',
            ])
            ->assertStatus(422)
            ->assertJsonPath('code', 'ASTROLOGER_UNAVAILABLE');

        app('auth')->forgetGuards();
        $this->withToken($astroToken)
            ->postJson('/api/v1/astrologer/availability', ['availability_state' => 'online'])
            ->assertOk()
            ->assertJsonPath('astrologer.availability_state', 'online')
            ->assertJsonPath('astrologer.is_available', true);

        // Customer initiates Audio Call (40/min for Meera)
        app('auth')->forgetGuards();
        $callStart = $this->withToken($custToken)
            ->postJson('/api/v1/consultations/start', [
                'astrologer_id' => $meeraId,
                'mode' => 'call',
            ])
            ->assertCreated();

        $callId = $callStart->json('consultation.id');

        // Astrologer sees ringing call, accepts -> switches to in_consultation -> ends with 5 mins (gross 200)
        app('auth')->forgetGuards();
        $this->withToken($astroToken)
            ->getJson('/api/v1/astrologer/consultations')
            ->assertOk()
            ->assertJsonPath('consultations.0.id', $callId);

        $this->withToken($astroToken)
            ->postJson("/api/v1/astrologer/consultations/{$callId}/accept")
            ->assertOk()
            ->assertJsonPath('consultation.call_state', 'connected');

        $this->withToken($astroToken)
            ->getJson('/api/v1/astrologer/me')
            ->assertOk()
            ->assertJsonPath('astrologer.availability_state', 'in_consultation');

        $this->withToken($astroToken)
            ->postJson("/api/v1/astrologer/consultations/{$callId}/end", ['duration_mins' => 5])
            ->assertOk()
            ->assertJsonPath('cost', 200)
            ->assertJsonPath('wallet_balance', 250);

        // Astrologer availability restored to online automatically
        $this->withToken($astroToken)
            ->getJson('/api/v1/astrologer/me')
            ->assertOk()
            ->assertJsonPath('astrologer.availability_state', 'online');

        // Verify commission-split earnings (Seeded ₹180 + Call ₹200 = ₹380 gross; 25% commission => ₹285 net)
        $this->withToken($astroToken)
            ->getJson('/api/v1/astrologer/earnings')
            ->assertOk()
            ->assertJsonPath('summary.total_gross_earnings', 380)
            ->assertJsonPath('summary.platform_commission', 95)
            ->assertJsonPath('summary.total_net_earnings', 285)
            ->assertJsonPath('summary.available_payout_balance', 285);

        $this->withToken($astroToken)
            ->getJson('/api/v1/astrologer/customers')
            ->assertOk()
            ->assertJsonPath('customers.0.name', 'Aarav Sharma');

        $this->withToken($astroToken)
            ->getJson('/api/v1/astrologer/analytics')
            ->assertOk()
            ->assertJsonPath('overview.completed_consultations', 2);

        // Over-withdrawal blocked, valid withdrawal accepted
        $this->withToken($astroToken)
            ->postJson('/api/v1/astrologer/payouts', ['amount' => 500])
            ->assertStatus(422);

        $this->withToken($astroToken)
            ->postJson('/api/v1/astrologer/payouts', ['amount' => 200])
            ->assertCreated()
            ->assertJsonPath('summary.available_payout_balance', 85);
    }

    public function test_admin_roles_permissions_and_full_management_flow(): void
    {
        $this->seed();

        // 1. Standard Acharya (no admin role) cannot access admin endpoints
        $astroToken = $this->postJson('/api/v1/astrologer/auth/login', [
            'phone' => '9876540001',
            'password' => 'password123',
        ])->assertOk()
            ->assertJsonCount(0, 'permissions')
            ->json('token');

        app('auth')->forgetGuards();
        $this->withToken($astroToken)
            ->getJson('/api/v1/admin/overview')
            ->assertStatus(403);

        // 2. KYC Reviewer (limited RBAC role) can verify KYC & view overview, but CANNOT manage payouts or roles
        $kycRes = $this->postJson('/api/v1/astrologer/auth/login', [
            'phone' => '9000000002',
            'password' => 'password123',
        ])->assertOk()
            ->assertJsonPath('roles.0', 'kyc_reviewer');
        $kycToken = $kycRes->json('token');

        app('auth')->forgetGuards();
        $this->withToken($kycToken)
            ->getJson('/api/v1/admin/overview')
            ->assertOk();

        app('auth')->forgetGuards();
        $this->withToken($kycToken)
            ->getJson('/api/v1/admin/payouts')
            ->assertStatus(403);

        app('auth')->forgetGuards();
        $this->withToken($kycToken)
            ->getJson('/api/v1/admin/roles')
            ->assertStatus(403);

        // Register a pending astrologer and let KYC Reviewer approve them
        $pendingReg = $this->postJson('/api/v1/astrologer/auth/register', [
            'name' => 'Acharya Devraj',
            'phone' => '9876509988',
            'email' => 'devraj@swamiastro.in',
            'password' => 'secret123',
            'dob' => '10 Feb 1985',
            'gender' => 'Male',
            'city' => 'Haridwar',
            'languages' => ['Hindi', 'Sanskrit'],
            'specializations' => ['Vedic Astrology'],
            'experience_years' => 11,
            'bio' => 'Vedic scholar from Haridwar specializing in Muhurat and Prashna.',
            'price_per_min' => 25,
            'call_rate_per_minute' => 40,
            'video_price_per_min' => 55,
            'gov_id_number' => 'AADHAAR-1122-3344',
            'pan_number' => 'XYZAB1234K',
            'bank_account_name' => 'Devraj Sharma',
            'bank_account_number' => '100200300400',
            'bank_ifsc' => 'SBIN0004321',
        ])->assertCreated();
        $pendingAstroId = $pendingReg->json('astrologer.id');

        app('auth')->forgetGuards();
        $this->withToken($kycToken)
            ->postJson("/api/v1/admin/astrologers/{$pendingAstroId}/verify", [
                'verification_status' => 'approved',
                'verification_note' => 'Verified by Rohan KYC Desk',
            ])
            ->assertOk()
            ->assertJsonPath('astrologer.verification_status', 'approved')
            ->assertJsonPath('astrologer.verified', true);

        // 3. Super Admin logs in and exercises Finance, Users, Content, Support & RBAC creation/assignment
        $adminLogin = $this->postJson('/api/v1/astrologer/auth/login', [
            'phone' => '9000000001',
            'password' => 'password123',
        ])->assertOk()
            ->assertJsonPath('user.role', 'super_admin')
            ->assertJsonPath('roles.0', 'super_admin');
        $adminToken = $adminLogin->json('token');

        // Adjust astrologer commission & rate
        app('auth')->forgetGuards();
        $this->withToken($adminToken)
            ->putJson("/api/v1/admin/astrologers/{$pendingAstroId}/settings", [
                'commission_rate' => 20,
                'call_rate_per_minute' => 50,
            ])
            ->assertOk()
            ->assertJsonPath('astrologer.commission_rate', 20);

        // Create a custom role & assign it to Acharya Meera Sharma (#21)
        app('auth')->forgetGuards();
        $customRole = $this->withToken($adminToken)
            ->postJson('/api/v1/admin/roles', [
                'name' => 'Payout Auditor',
                'description' => 'Audit and settle astrologer payouts.',
                'permission_slugs' => ['admin.dashboard.view', 'payouts.manage'],
            ])
            ->assertCreated();
        $roleSlug = $customRole->json('role.slug');

        $meeraUser = \App\Models\User::where('phone', '9876540001')->firstOrFail();
        app('auth')->forgetGuards();
        $this->withToken($adminToken)
            ->postJson("/api/v1/admin/users/{$meeraUser->id}/roles", [
                'role_slugs' => [$roleSlug],
                'allow_permissions' => ['support.manage'],
            ])
            ->assertOk()
            ->assertJsonPath('user_roles.0', $roleSlug);

        // Meera now has payouts.manage + support.manage, still blocked from roles.manage
        app('auth')->forgetGuards();
        $this->withToken($astroToken)
            ->getJson('/api/v1/admin/payouts')
            ->assertOk();

        app('auth')->forgetGuards();
        $this->withToken($astroToken)
            ->getJson('/api/v1/admin/roles')
            ->assertStatus(403);

        // Super Admin adjusts customer wallet, publishes blog & Astromall item, broadcasts notice
        $customer = \App\Models\User::where('phone', '9876543210')->firstOrFail();
        app('auth')->forgetGuards();
        $this->withToken($adminToken)
            ->postJson("/api/v1/admin/users/{$customer->id}/wallet", [
                'amount' => 150,
                'type' => 'credit',
                'reason' => 'Festive cashback',
            ])
            ->assertOk()
            ->assertJsonPath('wallet_balance', 600);

        app('auth')->forgetGuards();
        $this->withToken($adminToken)
            ->postJson('/api/v1/admin/blogs', [
                'title' => 'Guru Transit 2027 Guide',
                'excerpt' => 'Key predictions for all 12 Rashis.',
                'category' => 'Transits',
                'body' => 'Jupiter expands career and wisdom houses.',
            ])
            ->assertCreated();

        app('auth')->forgetGuards();
        $this->withToken($adminToken)
            ->postJson('/api/v1/admin/notifications/broadcast', [
                'title' => 'Ekadashi Special Puja',
                'body' => 'Book live Kashi sankalpa today.',
            ])
            ->assertCreated();
    }

    public function test_production_security_hardening(): void
    {
        $this->seed();

        // 1. Public health includes database probe
        $this->getJson('/api/v1/health')
            ->assertOk()
            ->assertJsonPath('database', 'connected');

        // 2. Public registration cannot hijack an existing Admin or Customer mobile number
        $this->postJson('/api/v1/auth/register', [
            'name' => 'Attacker',
            'phone' => '9000000001',
            'email' => 'attacker@example.com',
            'password' => 'hijack123',
        ])->assertStatus(422);

        // 3. When demo OTP is disabled (production mode), demo_otp is redacted and '1234' fails
        config(['swami.demo_otp_enabled' => false]);
        $otpRes = $this->postJson('/api/v1/auth/send-otp', ['phone' => '9876543210'])
            ->assertOk()
            ->assertJsonMissingPath('demo_otp');
        $this->assertArrayNotHasKey('demo_otp', $otpRes->json());

        $this->postJson('/api/v1/auth/verify-otp', [
            'phone' => '9876543210',
            'otp' => '1234',
        ])->assertStatus(422);

        // Restore demo OTP mode and verify suspended user is blocked by auth middleware
        config(['swami.demo_otp_enabled' => true]);
        $cust = \App\Models\User::where('phone', '9876543210')->firstOrFail();
        $token = $this->postJson('/api/v1/auth/login', [
            'phone' => '9876543210',
            'password' => 'password123',
        ])->assertOk()->json('token');

        $cust->update(['is_suspended' => true]);

        app('auth')->forgetGuards();
        $this->withToken($token)
            ->getJson('/api/v1/home')
            ->assertStatus(403)
            ->assertJsonPath('code', 'ACCOUNT_SUSPENDED');
    }
}
