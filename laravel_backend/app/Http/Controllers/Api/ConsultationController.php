<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Astrologer;
use App\Models\Booking;
use App\Models\Consultation;
use App\Models\WalletTransaction;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ConsultationController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        return response()->json([
            'success' => true,
            'consultations' => $request->user()->consultations()->with('astrologer')->latest()->get(),
        ]);
    }

    public function start(Request $request): JsonResponse
    {
        $data = $request->validate([
            'astrologer_id' => ['required', 'exists:astrologers,id'],
            'mode' => ['required', 'in:chat,call,video'],
        ]);

        $user = $request->user();
        $astro = Astrologer::findOrFail($data['astrologer_id']);
        $rate = $data['mode'] === 'video' ? $astro->video_price_per_min : $astro->price_per_min;

        if ($user->wallet_balance < $rate) {
            return response()->json([
                'success' => false,
                'message' => "Minimum 1 minute balance (₹{$rate}) required.",
            ], 422);
        }

        $firstName = explode(' ', $user->name)[0];
        $welcome = "Namaste {$firstName}! I have reviewed your birth chart ({$user->dob}, {$user->pob}). How can I guide you today?";

        $consultation = Consultation::create([
            'user_id' => $user->id,
            'astrologer_id' => $astro->id,
            'mode' => $data['mode'],
            'duration_mins' => 1,
            'cost' => 0,
            'status' => 'Active',
            'last_message' => $welcome,
            'messages' => [
                ['sender' => 'astro', 'text' => $welcome, 'time' => 'Now'],
            ],
        ]);

        return response()->json([
            'success' => true,
            'consultation' => $consultation->load('astrologer'),
        ], 201);
    }

    public function sendMessage(Request $request, int $id): JsonResponse
    {
        $data = $request->validate(['text' => ['required', 'string', 'max:1000']]);
        $consultation = Consultation::where('user_id', $request->user()->id)->findOrFail($id);

        $messages = $consultation->messages ?? [];
        $messages[] = ['sender' => 'user', 'text' => $data['text'], 'time' => now()->format('H:i')];
        $reply = 'Based on your Lagna and active Mahadasha, steady progress unfolds this lunar cycle. Stay calm and focused on Thursday mornings.';
        $messages[] = ['sender' => 'astro', 'text' => $reply, 'time' => now()->format('H:i')];

        $consultation->update([
            'messages' => $messages,
            'last_message' => $reply,
        ]);

        return response()->json([
            'success' => true,
            'consultation' => $consultation->fresh('astrologer'),
        ]);
    }

    public function end(Request $request, int $id): JsonResponse
    {
        $data = $request->validate(['duration_mins' => ['required', 'integer', 'min:1']]);
        $user = $request->user();
        $consultation = Consultation::with('astrologer')->where('user_id', $user->id)->findOrFail($id);

        $rate = $consultation->mode === 'video'
            ? $consultation->astrologer->video_price_per_min
            : ($consultation->mode === 'call'
                ? $consultation->astrologer->call_rate_per_minute
                : $consultation->astrologer->price_per_min);
        $cost = min($user->wallet_balance, $data['duration_mins'] * $rate);

        if ($cost > 0) {
            $user->decrement('wallet_balance', $cost);
            WalletTransaction::create([
                'txn_id' => 'TXN'.random_int(10000, 99999),
                'user_id' => $user->id,
                'title' => strtoupper($consultation->mode).' • '.$consultation->astrologer->name,
                'subtitle' => "{$data['duration_mins']} min @ ₹{$rate}/min",
                'amount' => $cost,
                'bonus' => 0,
                'type' => 'debit',
                'status' => 'Success',
                'method' => 'Wallet',
            ]);
        }

        $consultation->update([
            'duration_mins' => $data['duration_mins'],
            'cost' => $cost,
            'status' => 'Completed',
        ]);

        return response()->json([
            'success' => true,
            'consultation' => $consultation->fresh('astrologer'),
            'wallet_balance' => $user->fresh()->wallet_balance,
        ]);
    }

    public function bookings(Request $request): JsonResponse
    {
        return response()->json([
            'success' => true,
            'bookings' => $request->user()->bookings()->with('astrologer')->latest()->get(),
        ]);
    }

    public function createBooking(Request $request): JsonResponse
    {
        $data = $request->validate([
            'astrologer_id' => ['required', 'exists:astrologers,id'],
            'mode' => ['required', 'in:Call,Video,Chat'],
            'date' => ['required', 'string', 'max:40'],
            'slot' => ['required', 'string', 'max:30'],
            'duration_mins' => ['required', 'integer', 'min:15', 'max:90'],
        ]);

        $user = $request->user();
        $astro = Astrologer::findOrFail($data['astrologer_id']);
        $rate = $data['mode'] === 'Video'
            ? $astro->video_price_per_min
            : ($data['mode'] === 'Call'
                ? $astro->call_rate_per_minute
                : $astro->price_per_min);
        $price = $rate * $data['duration_mins'];

        if ($user->wallet_balance < $price) {
            return response()->json([
                'success' => false,
                'message' => "Insufficient wallet balance. Need ₹{$price}.",
            ], 422);
        }

        $user->decrement('wallet_balance', $price);
        WalletTransaction::create([
            'txn_id' => 'TXN'.random_int(10000, 99999),
            'user_id' => $user->id,
            'title' => "Appointment • {$astro->name}",
            'subtitle' => "{$data['mode']} ({$data['duration_mins']} mins) on {$data['date']}",
            'amount' => $price,
            'bonus' => 0,
            'type' => 'debit',
            'status' => 'Success',
            'method' => 'Wallet',
        ]);

        $booking = Booking::create([
            'booking_code' => 'BK-'.random_int(1000, 9999),
            'user_id' => $user->id,
            'astrologer_id' => $astro->id,
            'mode' => $data['mode'],
            'date' => $data['date'],
            'slot' => $data['slot'],
            'duration_mins' => $data['duration_mins'],
            'price' => $price,
            'status' => 'Upcoming',
        ]);

        return response()->json([
            'success' => true,
            'booking' => $booking->load('astrologer'),
            'wallet_balance' => $user->fresh()->wallet_balance,
        ], 201);
    }

    public function cancelBooking(Request $request, int $id): JsonResponse
    {
        $booking = Booking::where('user_id', $request->user()->id)->findOrFail($id);
        $booking->update(['status' => 'Cancelled']);

        return response()->json([
            'success' => true,
            'booking' => $booking->fresh('astrologer'),
        ]);
    }
}
