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

    private function authorizeAstrologer(Request $request, Consultation $consultation): bool
    {
        $ownerId = $consultation->astrologer?->user_id;

        return $ownerId === null || $ownerId === $request->user()->id;
    }

    public function consultations(Request $request): JsonResponse
    {
        $astroId = (int) $request->query('astrologer_id', 1);
        $astro = Astrologer::findOrFail($astroId);

        if ($astro->user_id !== null && $astro->user_id !== $request->user()->id) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        $items = Consultation::with([
            'user:id,name,phone,gender,dob,tob,pob,rashi_id,wallet_balance',
            'astrologer',
            'structuredMessages',
        ])
            ->where('astrologer_id', $astroId)
            ->latest()
            ->get();

        $totalEarnings = (int) $items->sum('cost');

        return response()->json([
            'success' => true,
            'astrologer' => $astro,
            'total_earnings' => $totalEarnings,
            'consultations' => $items,
        ]);
    }

    public function accept(Request $request, int $id): JsonResponse
    {
        $consultation = Consultation::with(['astrologer', 'user:id,name,phone,gender,dob,tob,pob,rashi_id,wallet_balance'])->findOrFail($id);
        if (!$this->authorizeAstrologer($request, $consultation)) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        $consultation->update([
            'status' => 'Active',
            'call_state' => 'connected',
            'accepted_at' => $consultation->accepted_at ?? now(),
        ]);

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

        return response()->json(array_merge(['success' => true], $result));
    }
}
