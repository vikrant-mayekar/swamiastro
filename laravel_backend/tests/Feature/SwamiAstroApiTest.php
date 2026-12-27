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
}
