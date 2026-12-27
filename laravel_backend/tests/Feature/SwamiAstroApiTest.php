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
}
