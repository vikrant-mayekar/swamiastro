<?php

namespace App\Services;

use App\Models\Astrologer;
use App\Models\Consultation;
use App\Models\ConsultationMessage;
use App\Models\WalletTransaction;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class ConsultationBillingService
{
    public function resolveModeRate(Astrologer $astro, string $mode): int
    {
        return match ($mode) {
            'video' => (int) ($astro->video_price_per_min ?: 40),
            'call' => (int) ($astro->call_rate_per_minute ?: $astro->price_per_min ?: 30),
            default => (int) ($astro->price_per_min ?: 20),
        };
    }

    public function appendMessage(Consultation $consultation, string $senderRole, array $payload): ConsultationMessage
    {
        $type = $payload['message_type'] ?? 'text';
        $attachmentUrl = $payload['attachment_url'] ?? null;
        $attachmentName = $payload['attachment_name'] ?? null;
        $attachmentSize = $payload['attachment_size'] ?? null;

        if (!empty($payload['attachment_base64'])) {
            $raw = base64_decode((string) $payload['attachment_base64'], true);
            if ($raw !== false && strlen($raw) > 0) {
                $ext = pathinfo((string) ($attachmentName ?: 'file.bin'), PATHINFO_EXTENSION);
                $safeExt = preg_replace('/[^a-zA-Z0-9]/', '', $ext) ?: ($type === 'audio' ? 'm4a' : ($type === 'image' ? 'jpg' : 'pdf'));
                $filename = 'con_'.$consultation->id.'_'.Str::random(10).'.'.$safeExt;
                Storage::disk('public')->put('consultation_media/'.$filename, $raw);
                $attachmentSize = $attachmentSize ?? strlen($raw);
                $attachmentUrl = '/api/v1/consultations/media/'.$filename;
            }
        }

        $body = trim((string) ($payload['text'] ?? ''));
        if ($body === '') {
            $body = match ($type) {
                'image' => $attachmentName ? "📷 $attachmentName" : '📷 Image shared',
                'document' => $attachmentName ? "📄 $attachmentName" : '📄 Document shared',
                'audio' => '🎤 Voice message',
                default => '',
            };
        }

        $msg = ConsultationMessage::create([
            'consultation_id' => $consultation->id,
            'sender_role' => $senderRole,
            'message_type' => $type,
            'body' => $body,
            'attachment_name' => $attachmentName,
            'attachment_url' => $attachmentUrl,
            'attachment_size' => $attachmentSize,
            'duration_secs' => $payload['duration_secs'] ?? null,
            'read_at' => null,
        ]);

        $legacy = $consultation->messages ?? [];
        $legacy[] = [
            'id' => $msg->id,
            'sender' => $senderRole,
            'type' => $type,
            'text' => $body,
            'attachment_name' => $attachmentName,
            'attachment_url' => $attachmentUrl,
            'duration_secs' => $msg->duration_secs,
            'time' => $msg->created_at?->format('H:i') ?? now()->format('H:i'),
        ];

        $updates = [
            'messages' => $legacy,
            'last_message' => $body,
        ];

        if ($senderRole === 'user') {
            $updates['user_typing'] = false;
            $updates['unread_astro_count'] = ($consultation->unread_astro_count ?? 0) + 1;
        } elseif ($senderRole === 'astro') {
            $updates['astro_typing'] = false;
            $updates['unread_user_count'] = ($consultation->unread_user_count ?? 0) + 1;
        }

        $consultation->update($updates);

        return $msg;
    }

    public function settleDurationCost(
        Consultation $consultation,
        int $billableMinutes,
        ?string $endReason = null,
        bool $finalize = false
    ): array {
        return DB::transaction(function () use ($consultation, $billableMinutes, $endReason, $finalize) {
            $lockedCon = Consultation::with('astrologer')->lockForUpdate()->findOrFail($consultation->id);
            $user = $lockedCon->user()->lockForUpdate()->firstOrFail();

            $rate = $lockedCon->rate_per_min > 0
                ? (int) $lockedCon->rate_per_min
                : $this->resolveModeRate($lockedCon->astrologer, $lockedCon->mode);

            $targetTotalCost = max(0, $billableMinutes) * $rate;
            $alreadyBilled = (int) ($lockedCon->cost ?? 0);
            $deltaDue = max(0, $targetTotalCost - $alreadyBilled);
            $chargedNow = min((int) $user->wallet_balance, $deltaDue);

            if ($chargedNow > 0) {
                $user->decrement('wallet_balance', $chargedNow);
                WalletTransaction::create([
                    'txn_id' => 'TXN'.random_int(10000, 99999),
                    'user_id' => $user->id,
                    'title' => strtoupper($lockedCon->mode).' • '.$lockedCon->astrologer->name,
                    'subtitle' => "{$billableMinutes} min @ ₹{$rate}/min",
                    'amount' => $chargedNow,
                    'bonus' => 0,
                    'type' => 'debit',
                    'status' => 'Success',
                    'method' => 'Wallet',
                ]);
            }

            $freshBalance = (int) $user->fresh()->wallet_balance;
            $newTotalCost = $alreadyBilled + $chargedNow;
            $lowBalance = $freshBalance < $rate;
            $exhausted = ($deltaDue > $chargedNow) || $freshBalance <= 0;

            $updates = [
                'duration_mins' => max((int) $lockedCon->duration_mins, $billableMinutes),
                'cost' => $newTotalCost,
                'last_billed_at' => now(),
            ];

            if ($finalize || $exhausted) {
                $updates['status'] = 'Completed';
                $updates['call_state'] = 'ended';
                $updates['ended_at'] = now();
                $updates['end_reason'] = $exhausted ? 'insufficient_balance' : ($endReason ?? $lockedCon->end_reason ?? 'completed');
                $updates['user_typing'] = false;
                $updates['astro_typing'] = false;
            }

            $lockedCon->update($updates);

            return [
                'consultation' => $lockedCon->fresh(['astrologer', 'structuredMessages']),
                'wallet_balance' => $freshBalance,
                'cost' => $newTotalCost,
                'billed_mins' => (int) $lockedCon->fresh()->duration_mins,
                'low_balance' => $lowBalance,
                'should_end' => $exhausted,
                'call_state' => $lockedCon->fresh()->call_state,
                'end_reason' => $lockedCon->fresh()->end_reason,
            ];
        });
    }
}
