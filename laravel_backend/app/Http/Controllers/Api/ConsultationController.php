<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Astrologer;
use App\Models\Booking;
use App\Models\Consultation;
use App\Models\ConsultationMessage;
use App\Models\RtcSignal;
use App\Models\WalletTransaction;
use App\Services\ConsultationBillingService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\BinaryFileResponse;

class ConsultationController extends Controller
{
    public function __construct(private readonly ConsultationBillingService $billing) {}

    public function rtcConfig(): JsonResponse
    {
        $iceServers = [];
        if ($stun = config('services.webrtc.stun_url')) {
            $iceServers[] = ['urls' => $stun];
        }
        if ($stunAlt = config('services.webrtc.stun_fallback_url')) {
            $iceServers[] = ['urls' => $stunAlt];
        }
        if ($turn = config('services.webrtc.turn_url')) {
            $entry = ['urls' => $turn];
            if ($user = config('services.webrtc.turn_username')) {
                $entry['username'] = $user;
            }
            if ($cred = config('services.webrtc.turn_credential')) {
                $entry['credential'] = $cred;
            }
            $iceServers[] = $entry;
        }

        return response()->json([
            'success' => true,
            'ice_servers' => $iceServers,
            'ws_signaling_url' => config('services.webrtc.ws_signaling_url'),
        ]);
    }

    public function index(Request $request): JsonResponse
    {
        return response()->json([
            'success' => true,
            'consultations' => $request->user()
                ->consultations()
                ->with(['astrologer', 'structuredMessages'])
                ->latest()
                ->get(),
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

        if ($astro->verification_status !== 'approved' || ($data['mode'] !== 'chat' && (!$astro->online || !$astro->is_available))) {
            return response()->json([
                'success' => false,
                'code' => 'ASTROLOGER_UNAVAILABLE',
                'message' => "{$astro->name} is currently offline, unverified, or busy on another call.",
            ], 422);
        }

        $rate = $this->billing->resolveModeRate($astro, $data['mode']);

        if ($user->wallet_balance < $rate) {
            return response()->json([
                'success' => false,
                'code' => 'INSUFFICIENT_BALANCE',
                'message' => "Minimum 1 minute balance (₹{$rate}) required to start {$data['mode']}.",
            ], 422);
        }

        $firstName = explode(' ', $user->name)[0];
        $welcome = $data['mode'] === 'chat'
            ? "Namaste {$firstName}! I have reviewed your birth chart ({$user->dob}, {$user->pob}). How can I guide you today?"
            : "Connecting {$data['mode']} consultation with {$astro->name}...";

        $isInstantChat = $data['mode'] === 'chat';

        $consultation = Consultation::create([
            'user_id' => $user->id,
            'astrologer_id' => $astro->id,
            'mode' => $data['mode'],
            'duration_mins' => 1,
            'cost' => 0,
            'rate_per_min' => $rate,
            'status' => $isInstantChat ? 'Active' : 'Ringing',
            'call_state' => $isInstantChat ? 'connected' : 'ringing',
            'accepted_at' => $isInstantChat ? now() : null,
            'last_message' => $welcome,
            'messages' => [],
        ]);

        $this->billing->appendMessage($consultation, $isInstantChat ? 'astro' : 'system', [
            'message_type' => 'text',
            'text' => $welcome,
        ]);

        return response()->json([
            'success' => true,
            'consultation' => $consultation->fresh(['astrologer', 'structuredMessages']),
        ], 201);
    }

    public function sendMessage(Request $request, int $id): JsonResponse
    {
        $data = $request->validate([
            'text' => ['nullable', 'string', 'max:2000'],
            'message_type' => ['nullable', 'in:text,image,document,audio'],
            'attachment_name' => ['nullable', 'string', 'max:255'],
            'attachment_base64' => ['nullable', 'string'],
            'attachment_url' => ['nullable', 'string', 'max:500'],
            'attachment_size' => ['nullable', 'integer', 'min:0'],
            'duration_secs' => ['nullable', 'integer', 'min:1', 'max:600'],
        ]);

        if (empty($data['text']) && empty($data['attachment_base64']) && empty($data['attachment_name'])) {
            return response()->json([
                'success' => false,
                'message' => 'Message text or attachment is required.',
            ], 422);
        }

        $consultation = Consultation::where('user_id', $request->user()->id)->findOrFail($id);
        $message = $this->billing->appendMessage($consultation, 'user', $data);

        return response()->json([
            'success' => true,
            'message_item' => $message,
            'consultation' => $consultation->fresh(['astrologer', 'structuredMessages']),
        ]);
    }

    public function typing(Request $request, int $id): JsonResponse
    {
        $data = $request->validate(['typing' => ['required', 'boolean']]);
        $consultation = Consultation::where('user_id', $request->user()->id)->findOrFail($id);
        $consultation->update(['user_typing' => $data['typing']]);

        return response()->json(['success' => true, 'user_typing' => $data['typing']]);
    }

    public function markRead(Request $request, int $id): JsonResponse
    {
        $consultation = Consultation::where('user_id', $request->user()->id)->findOrFail($id);
        ConsultationMessage::where('consultation_id', $consultation->id)
            ->where('sender_role', 'astro')
            ->whereNull('read_at')
            ->update(['read_at' => now()]);
        $consultation->update(['unread_user_count' => 0]);

        return response()->json(['success' => true]);
    }

    public function sync(Request $request, int $id): JsonResponse
    {
        $afterId = (int) $request->query('after_id', 0);
        $role = $request->query('role', 'user') === 'astro' ? 'astro' : 'user';
        $user = $request->user();

        $consultation = Consultation::with(['astrologer', 'structuredMessages'])->findOrFail($id);
        if ($role === 'user' && $consultation->user_id !== $user->id) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }
        if ($role === 'astro' && $consultation->astrologer->user_id !== null && $consultation->astrologer->user_id !== $user->id) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        $peerRole = $role === 'user' ? 'astro' : 'user';
        $signals = RtcSignal::where('consultation_id', $consultation->id)
            ->where('sender_role', $peerRole)
            ->where('consumed', false)
            ->orderBy('id')
            ->get();

        if ($signals->isNotEmpty()) {
            RtcSignal::whereIn('id', $signals->pluck('id'))->update(['consumed' => true]);
        }

        $newMessages = $consultation->structuredMessages()
            ->where('id', '>', $afterId)
            ->get();

        return response()->json([
            'success' => true,
            'consultation' => $consultation,
            'new_messages' => $newMessages,
            'signals' => $signals,
            'wallet_balance' => (int) $consultation->user->wallet_balance,
        ]);
    }

    public function sendSignal(Request $request, int $id): JsonResponse
    {
        $data = $request->validate([
            'signal_type' => ['required', 'in:offer,answer,ice_candidate,hangup,renegotiate'],
            'sender_role' => ['nullable', 'in:user,astro'],
            'payload' => ['required', 'array'],
        ]);

        $user = $request->user();
        $consultation = Consultation::with('astrologer')->findOrFail($id);
        $senderRole = $data['sender_role'] ?? 'user';

        if ($senderRole === 'user' && $consultation->user_id !== $user->id) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }
        if ($senderRole === 'astro' && $consultation->astrologer->user_id !== null && $consultation->astrologer->user_id !== $user->id) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        $signal = RtcSignal::create([
            'consultation_id' => $consultation->id,
            'sender_role' => $senderRole,
            'signal_type' => $data['signal_type'],
            'payload' => $data['payload'],
            'consumed' => false,
        ]);

        if ($data['signal_type'] === 'offer') {
            $consultation->update(['rtc_offer' => $data['payload']]);
        } elseif ($data['signal_type'] === 'answer') {
            $consultation->update(['rtc_answer' => $data['payload']]);
        }

        return response()->json([
            'success' => true,
            'signal' => $signal,
        ], 201);
    }

    public function tick(Request $request, int $id): JsonResponse
    {
        $data = $request->validate([
            'elapsed_secs' => ['required', 'integer', 'min:0', 'max:7200'],
        ]);

        $consultation = Consultation::with('astrologer')
            ->where('user_id', $request->user()->id)
            ->findOrFail($id);

        if (in_array($consultation->call_state, ['ended', 'rejected', 'missed'], true)) {
            return response()->json([
                'success' => true,
                'consultation' => $consultation,
                'wallet_balance' => (int) $request->user()->fresh()->wallet_balance,
                'cost' => (int) $consultation->cost,
                'billed_mins' => (int) $consultation->duration_mins,
                'low_balance' => false,
                'should_end' => true,
                'call_state' => $consultation->call_state,
                'end_reason' => $consultation->end_reason,
            ]);
        }

        $billableMins = max(1, (int) ceil($data['elapsed_secs'] / 60));
        $result = $this->billing->settleDurationCost($consultation, $billableMins, null, false);

        return response()->json(array_merge(['success' => true], $result));
    }

    public function timeout(Request $request, int $id): JsonResponse
    {
        $consultation = Consultation::where('user_id', $request->user()->id)->findOrFail($id);
        if (!in_array($consultation->call_state, ['connected', 'ended', 'rejected'], true)) {
            $consultation->update([
                'status' => 'Missed',
                'call_state' => 'missed',
                'end_reason' => 'timeout',
                'ended_at' => now(),
            ]);
        }

        return response()->json([
            'success' => true,
            'consultation' => $consultation->fresh(['astrologer', 'structuredMessages']),
        ]);
    }

    public function end(Request $request, int $id): JsonResponse
    {
        $data = $request->validate([
            'duration_mins' => ['required', 'integer', 'min:1'],
            'reason' => ['nullable', 'string', 'max:50'],
        ]);
        $user = $request->user();
        $consultation = Consultation::with('astrologer')->where('user_id', $user->id)->findOrFail($id);

        $result = $this->billing->settleDurationCost(
            $consultation,
            (int) $data['duration_mins'],
            $data['reason'] ?? 'user_ended',
            true
        );

        return response()->json(array_merge(['success' => true], $result));
    }

    public function media(string $filename): BinaryFileResponse|JsonResponse
    {
        $safe = basename($filename);
        $path = 'consultation_media/'.$safe;
        if (!Storage::disk('public')->exists($path)) {
            return response()->json(['success' => false, 'message' => 'File not found'], 404);
        }

        return response()->file(Storage::disk('public')->path($path));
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
