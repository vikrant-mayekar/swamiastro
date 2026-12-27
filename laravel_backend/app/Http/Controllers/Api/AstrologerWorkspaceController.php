<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Astrologer;
use App\Models\Consultation;
use App\Models\ConsultationMessage;
use App\Services\ConsultationBillingService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AstrologerWorkspaceController extends Controller
{
    public function __construct(private readonly ConsultationBillingService $billing) {}

    private function resolveTargetAstrologer(Request $request): Astrologer
    {
        $user = $request->user();
        if ($user->role === 'astrologer') {
            return Astrologer::where('user_id', $user->id)->firstOrFail();
        }

        $astroId = (int) $request->query('astrologer_id', 1);
        $astro = Astrologer::findOrFail($astroId);
        if ($astro->user_id !== null && $astro->user_id !== $user->id) {
            abort(403, 'Forbidden');
        }

        return $astro;
    }

    private function restoreAstrologerAvailability(?Astrologer $astro): void
    {
        if (!$astro) {
            return;
        }
        $isOnline = (bool) $astro->online;
        $astro->update([
            'availability_state' => $isOnline ? 'online' : 'offline',
            'is_available' => $isOnline,
            'status_text' => $isOnline ? 'Online' : 'Offline',
            'next_available' => $isOnline ? 'Available Now' : 'Back Soon',
        ]);
    }

    private function authorizeAstrologer(Request $request, Consultation $consultation): bool
    {
        $ownerId = $consultation->astrologer?->user_id;
        if ($request->user()->role === 'astrologer') {
            return $ownerId === $request->user()->id;
        }

        return $ownerId === null || $ownerId === $request->user()->id;
    }

    public function consultations(Request $request): JsonResponse
    {
        $astro = $this->resolveTargetAstrologer($request);

        $items = Consultation::with([
            'user:id,name,phone,gender,dob,tob,pob,rashi_id,wallet_balance',
            'astrologer',
            'structuredMessages',
        ])
            ->where('astrologer_id', $astro->id)
            ->latest('id')
            ->get();

        $grossEarnings = (int) $items->sum('cost');
        $commissionRate = (int) ($astro->commission_rate ?: 25);
        $netEarnings = max(0, $grossEarnings - (int) floor(($grossEarnings * $commissionRate) / 100));

        return response()->json([
            'success' => true,
            'astrologer' => $astro,
            'total_earnings' => $grossEarnings,
            'net_earnings' => $netEarnings,
            'consultations' => $items,
        ]);
    }

    public function accept(Request $request, int $id): JsonResponse
    {
        $consultation = Consultation::with(['astrologer', 'user:id,name,phone,gender,dob,tob,pob,rashi_id,wallet_balance'])->findOrFail($id);
        if (!$this->authorizeAstrologer($request, $consultation)) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        if ($consultation->astrologer && $consultation->astrologer->verification_status !== 'approved') {
            return response()->json([
                'success' => false,
                'message' => 'Account must be KYC approved before accepting consultations.',
            ], 422);
        }

        $consultation->update([
            'status' => 'Active',
            'call_state' => 'connected',
            'accepted_at' => $consultation->accepted_at ?? now(),
        ]);

        if ($consultation->astrologer) {
            $consultation->astrologer->update([
                'availability_state' => 'in_consultation',
                'online' => true,
                'is_available' => false,
                'status_text' => 'In Consultation',
                'next_available' => 'In Live Session',
            ]);
        }

        $this->billing->appendMessage($consultation, 'system', [
            'message_type' => 'text',
            'text' => "{$consultation->astrologer->name} joined the {$consultation->mode} session.",
        ]);

        return response()->json([
            'success' => true,
            'consultation' => $consultation->fresh(['user:id,name,phone,gender,dob,tob,pob,rashi_id,wallet_balance', 'astrologer', 'structuredMessages']),
        ]);
    }

    public function reject(Request $request, int $id): JsonResponse
    {
        $consultation = Consultation::with('astrologer')->findOrFail($id);
        if (!$this->authorizeAstrologer($request, $consultation)) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        $consultation->update([
            'status' => 'Rejected',
            'call_state' => 'rejected',
            'end_reason' => 'rejected',
            'ended_at' => now(),
        ]);

        $this->restoreAstrologerAvailability($consultation->astrologer);

        return response()->json([
            'success' => true,
            'consultation' => $consultation->fresh(['astrologer', 'structuredMessages']),
        ]);
    }

    public function sendMessage(Request $request, int $id): JsonResponse
    {
        $data = $request->validate([
            'text' => ['nullable', 'string', 'max:2000'],
            'message_type' => ['nullable', 'in:text,image,document,audio'],
            'attachment_name' => ['nullable', 'string', 'max:255'],
            'attachment_base64' => ['nullable', 'string'],
            'duration_secs' => ['nullable', 'integer', 'min:1', 'max:600'],
        ]);

        if (empty($data['text']) && empty($data['attachment_base64']) && empty($data['attachment_name'])) {
            return response()->json(['success' => false, 'message' => 'Message content required.'], 422);
        }

        $consultation = Consultation::with('astrologer')->findOrFail($id);
        if (!$this->authorizeAstrologer($request, $consultation)) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        ConsultationMessage::where('consultation_id', $consultation->id)
            ->where('sender_role', 'user')
            ->whereNull('read_at')
            ->update(['read_at' => now()]);
        $consultation->update(['unread_astro_count' => 0]);

        $msg = $this->billing->appendMessage($consultation, 'astro', $data);

        return response()->json([
            'success' => true,
            'message_item' => $msg,
            'consultation' => $consultation->fresh(['user:id,name,phone,gender,dob,tob,pob,rashi_id,wallet_balance', 'astrologer', 'structuredMessages']),
        ]);
    }

    public function typing(Request $request, int $id): JsonResponse
    {
        $data = $request->validate(['typing' => ['required', 'boolean']]);
        $consultation = Consultation::with('astrologer')->findOrFail($id);
        if (!$this->authorizeAstrologer($request, $consultation)) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        $consultation->update(['astro_typing' => $data['typing']]);

        return response()->json(['success' => true, 'astro_typing' => $data['typing']]);
    }

    public function end(Request $request, int $id): JsonResponse
    {
        $data = $request->validate(['duration_mins' => ['required', 'integer', 'min:1']]);
        $consultation = Consultation::with('astrologer')->findOrFail($id);
        if (!$this->authorizeAstrologer($request, $consultation)) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        $result = $this->billing->settleDurationCost(
            $consultation,
            (int) $data['duration_mins'],
            'astro_ended',
            true
        );

        $this->restoreAstrologerAvailability($consultation->astrologer);

        return response()->json(array_merge(['success' => true], $result));
    }
}
