<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Astrologer;
use App\Models\AstrologerPayout;
use App\Models\AstrologerReview;
use App\Models\Booking;
use App\Models\Consultation;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class AstrologerPortalController extends Controller
{
    private function resolveAstrologer(Request $request): ?Astrologer
    {
        $user = $request->user();
        if (!$user || $user->role !== 'astrologer') {
            return null;
        }

        return Astrologer::where('user_id', $user->id)->first();
    }

    private function netFromGross(int $gross, int $commissionRate): int
    {
        $fee = (int) floor(($gross * $commissionRate) / 100);

        return max(0, $gross - $fee);
    }

    public function updateAvailability(Request $request): JsonResponse
    {
        $astro = $this->resolveAstrologer($request);
        if (!$astro) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        $data = $request->validate([
            'availability_state' => ['required', 'in:online,offline,busy,in_consultation'],
        ]);

        $state = $data['availability_state'];
        if (in_array($state, ['online', 'in_consultation'], true) && $astro->verification_status !== 'approved') {
            return response()->json([
                'success' => false,
                'code' => 'VERIFICATION_REQUIRED',
                'message' => 'Only KYC-approved Acharyas can go online and accept customer consultations.',
            ], 422);
        }

        $isOnline = $state !== 'offline';
        $isAvailable = $state === 'online';
        $statusText = match ($state) {
            'online' => 'Online',
            'busy' => 'Busy',
            'in_consultation' => 'In Consultation',
            default => 'Offline',
        };
        $nextAvailable = match ($state) {
            'online' => 'Available Now',
            'busy' => 'Busy right now',
            'in_consultation' => 'In Live Session',
            default => 'Back Soon',
        };

        $astro->update([
            'availability_state' => $state,
            'online' => $isOnline,
            'is_available' => $isAvailable,
            'status_text' => $statusText,
            'next_available' => $nextAvailable,
        ]);

        return response()->json([
            'success' => true,
            'astrologer' => $astro->fresh(),
        ]);
    }

    public function dashboard(Request $request): JsonResponse
    {
        $astro = $this->resolveAstrologer($request);
        if (!$astro) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        $commissionRate = (int) ($astro->commission_rate ?: 25);
        $consultations = Consultation::with(['user:id,name,phone,gender,dob,tob,pob,rashi_id'])
            ->where('astrologer_id', $astro->id)
            ->latest('id')
            ->get();

        $settled = $consultations->filter(fn (Consultation $c) => (int) $c->cost > 0);
        $grossTotal = (int) $settled->sum('cost');
        $netTotal = $this->netFromGross($grossTotal, $commissionRate);

        $todayGross = (int) $settled->filter(fn (Consultation $c) => $c->created_at?->isToday() ?? false)->sum('cost');
        $todayNet = $this->netFromGross($todayGross, $commissionRate);

        $totalMinutes = (int) $consultations->sum('duration_mins');
        $uniqueCustomers = $consultations->pluck('user_id')->unique()->count();
        $completedCount = $consultations->where('status', 'Completed')->count();
        $endedOrDone = $consultations->whereIn('status', ['Completed', 'Rejected', 'Missed'])->count();
        $completionRate = $endedOrDone > 0 ? (int) round(($completedCount / $endedOrDone) * 100) : 100;

        $dailySeries = collect(range(6, 0))->map(function (int $daysAgo) use ($settled, $commissionRate) {
            $date = now()->subDays($daysAgo);
            $dayGross = (int) $settled->filter(
                fn (Consultation $c) => $c->created_at && $c->created_at->isSameDay($date)
            )->sum('cost');

            return [
                'label' => $date->format('D'),
                'amount' => $this->netFromGross($dayGross, $commissionRate),
                'count' => $settled->filter(fn (Consultation $c) => $c->created_at && $c->created_at->isSameDay($date))->count(),
            ];
        })->values();

        $weeklySeries = collect(range(3, 0))->map(function (int $weeksAgo) use ($settled, $commissionRate) {
            $start = now()->subWeeks($weeksAgo)->startOfWeek();
            $end = now()->subWeeks($weeksAgo)->endOfWeek();
            $weekGross = (int) $settled->filter(
                fn (Consultation $c) => $c->created_at && $c->created_at->between($start, $end)
            )->sum('cost');

            return [
                'label' => 'W'.(4 - $weeksAgo),
                'amount' => $this->netFromGross($weekGross, $commissionRate),
                'count' => $settled->filter(fn (Consultation $c) => $c->created_at && $c->created_at->between($start, $end))->count(),
            ];
        })->values();

        $monthlySeries = collect(range(5, 0))->map(function (int $monthsAgo) use ($settled, $commissionRate) {
            $month = now()->subMonths($monthsAgo);
            $monthGross = (int) $settled->filter(
                fn (Consultation $c) => $c->created_at && $c->created_at->year === $month->year && $c->created_at->month === $month->month
            )->sum('cost');

            return [
                'label' => $month->format('M'),
                'amount' => $this->netFromGross($monthGross, $commissionRate),
                'count' => $settled->filter(
                    fn (Consultation $c) => $c->created_at && $c->created_at->year === $month->year && $c->created_at->month === $month->month
                )->count(),
            ];
        })->values();

        $recentCustomers = $consultations
            ->groupBy('user_id')
            ->take(5)
            ->map(function ($group) use ($commissionRate) {
                /** @var Consultation $latest */
                $latest = $group->first();

                return [
                    'user_id' => $latest->user_id,
                    'name' => $latest->user?->name ?? 'Seeker',
                    'rashi_id' => $latest->user?->rashi_id,
                    'last_mode' => $latest->mode,
                    'last_seen_at' => $latest->created_at?->diffForHumans() ?? 'Recently',
                    'sessions_count' => $group->count(),
                    'total_minutes' => (int) $group->sum('duration_mins'),
                    'net_earnings' => $this->netFromGross((int) $group->sum('cost'), $commissionRate),
                ];
            })
            ->values();

        $upcoming = Booking::with(['user:id,name,phone,rashi_id'])
            ->where('astrologer_id', $astro->id)
            ->where('status', 'Upcoming')
            ->orderBy('id')
            ->get();

        $incomingCount = $consultations->where('call_state', 'ringing')->count();

        return response()->json([
            'success' => true,
            'astrologer' => $astro,
            'stats' => [
                'today_earnings' => $todayNet,
                'total_earnings' => $netTotal,
                'gross_earnings' => $grossTotal,
                'commission_rate' => $commissionRate,
                'total_consultations' => $consultations->count(),
                'total_minutes' => $totalMinutes,
                'average_rating' => (float) $astro->rating,
                'total_customers' => $uniqueCustomers,
                'incoming_requests' => $incomingCount,
            ],
            'earnings_chart' => [
                'daily' => $dailySeries,
                'weekly' => $weeklySeries,
                'monthly' => $monthlySeries,
            ],
            'recent_customers' => $recentCustomers,
            'upcoming_bookings' => $upcoming,
            'performance' => [
                'completion_rate' => $completionRate,
                'avg_duration_mins' => $consultations->count() > 0 ? round($totalMinutes / $consultations->count(), 1) : 0.0,
                'response_time_label' => '< 12 sec',
                'repeat_customers_pct' => $uniqueCustomers > 0
                    ? (int) round(($consultations->groupBy('user_id')->filter(fn ($g) => $g->count() > 1)->count() / $uniqueCustomers) * 100)
                    : 0,
            ],
        ]);
    }

    public function customers(Request $request): JsonResponse
    {
        $astro = $this->resolveAstrologer($request);
        if (!$astro) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        $commissionRate = (int) ($astro->commission_rate ?: 25);
        $consultations = Consultation::with(['user:id,name,phone,gender,dob,tob,pob,rashi_id', 'structuredMessages'])
            ->where('astrologer_id', $astro->id)
            ->latest('id')
            ->get();

        $reviews = AstrologerReview::where('astrologer_id', $astro->id)->get()->keyBy('user_id');

        $customers = $consultations->groupBy('user_id')->map(function ($group, $userId) use ($reviews, $commissionRate) {
            /** @var Consultation $latest */
            $latest = $group->first();
            $u = $latest->user;
            $review = $reviews->get($userId);

            return [
                'user_id' => (int) $userId,
                'name' => $u?->name ?? 'Seeker',
                'gender' => $u?->gender ?? 'Not shared',
                'dob' => $u?->dob ?? 'Not shared',
                'tob' => $u?->tob ?? 'Not shared',
                'pob' => $u?->pob ?? 'Not shared',
                'rashi_id' => $u?->rashi_id ?? 'aries',
                'total_consultations' => $group->count(),
                'chat_count' => $group->where('mode', 'chat')->count(),
                'call_count' => $group->where('mode', 'call')->count(),
                'video_count' => $group->where('mode', 'video')->count(),
                'total_minutes' => (int) $group->sum('duration_mins'),
                'net_earned' => $this->netFromGross((int) $group->sum('cost'), $commissionRate),
                'last_consulted_at' => $latest->created_at?->toIso8601String(),
                'review' => $review ? [
                    'rating' => $review->rating,
                    'comment' => $review->comment,
                ] : null,
                'history' => $group->map(fn (Consultation $c) => [
                    'id' => $c->id,
                    'mode' => $c->mode,
                    'status' => $c->status,
                    'duration_mins' => $c->duration_mins,
                    'cost' => $c->cost,
                    'net_earned' => $this->netFromGross((int) $c->cost, $commissionRate),
                    'last_message' => $c->last_message,
                    'created_at' => $c->created_at?->toIso8601String(),
                    'messages' => $c->structuredMessages,
                ])->values(),
            ];
        })->values();

        return response()->json([
            'success' => true,
            'customers' => $customers,
        ]);
    }

    public function earnings(Request $request): JsonResponse
    {
        $astro = $this->resolveAstrologer($request);
        if (!$astro) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        $payload = $this->buildEarningsPayload($astro);

        return response()->json(array_merge(['success' => true], $payload));
    }

    public function requestPayout(Request $request): JsonResponse
    {
        $astro = $this->resolveAstrologer($request);
        if (!$astro) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        $data = $request->validate([
            'amount' => ['required', 'integer', 'min:100', 'max:500000'],
        ]);

        return DB::transaction(function () use ($astro, $data) {
            $lockedAstro = Astrologer::lockForUpdate()->findOrFail($astro->id);

            if (empty($lockedAstro->bank_account_number) || empty($lockedAstro->bank_ifsc)) {
                return response()->json([
                    'success' => false,
                    'message' => 'Please complete your Bank Account Number and IFSC in Profile before requesting a payout.',
                ], 422);
            }

            $summary = $this->buildEarningsPayload($lockedAstro);
            $available = (int) $summary['summary']['available_payout_balance'];
            $requestedNet = (int) $data['amount'];

            if ($requestedNet > $available) {
                return response()->json([
                    'success' => false,
                    'message' => "Requested ₹{$requestedNet} exceeds available payout balance (₹{$available}).",
                ], 422);
            }

            $commissionRate = (int) ($lockedAstro->commission_rate ?: 25);
            $grossEquivalent = (int) round(($requestedNet * 100) / max(1, 100 - $commissionRate));
            $commissionAmount = max(0, $grossEquivalent - $requestedNet);
            $maskedAcc = '••••'.substr($lockedAstro->bank_account_number, -4);

            $payout = AstrologerPayout::create([
                'astrologer_id' => $lockedAstro->id,
                'payout_code' => 'PAY-'.strtoupper(Str::random(6)),
                'gross_amount' => $grossEquivalent,
                'commission_amount' => $commissionAmount,
                'net_amount' => $requestedNet,
                'bank_summary' => "{$lockedAstro->bank_account_name} • {$maskedAcc} ({$lockedAstro->bank_ifsc})",
                'status' => 'Processing',
            ]);

            $fresh = $this->buildEarningsPayload($lockedAstro->fresh());

            return response()->json(array_merge([
                'success' => true,
                'message' => "Withdrawal request {$payout->payout_code} for ₹{$requestedNet} submitted.",
                'payout' => $payout,
            ], $fresh), 201);
        });
    }

    public function analytics(Request $request): JsonResponse
    {
        $astro = $this->resolveAstrologer($request);
        if (!$astro) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        $commissionRate = (int) ($astro->commission_rate ?: 25);
        $consultations = Consultation::where('astrologer_id', $astro->id)->get();
        $reviews = AstrologerReview::where('astrologer_id', $astro->id)->get();

        $modeStats = collect(['call', 'video', 'chat'])->map(function (string $mode) use ($consultations, $commissionRate) {
            $subset = $consultations->where('mode', $mode);
            $gross = (int) $subset->sum('cost');

            return [
                'mode' => $mode,
                'count' => $subset->count(),
                'minutes' => (int) $subset->sum('duration_mins'),
                'net_earnings' => $this->netFromGross($gross, $commissionRate),
            ];
        })->values();

        $cancellations = [
            'rejected' => $consultations->where('status', 'Rejected')->count(),
            'missed' => $consultations->where('status', 'Missed')->count(),
            'insufficient_balance' => $consultations->where('end_reason', 'insufficient_balance')->count(),
        ];

        $ratingCounts = collect([5, 4, 3, 2, 1])->map(fn (int $star) => [
            'stars' => $star,
            'count' => $reviews->where('rating', $star)->count(),
        ])->values();

        return response()->json([
            'success' => true,
            'overview' => [
                'total_consultations' => $consultations->count(),
                'completed_consultations' => $consultations->where('status', 'Completed')->count(),
                'average_rating' => (float) $astro->rating,
                'reviews_count' => $astro->reviews_count,
                'today_net' => $this->netFromGross(
                    (int) $consultations->filter(fn (Consultation $c) => $c->created_at?->isToday() ?? false)->sum('cost'),
                    $commissionRate
                ),
                'weekly_net' => $this->netFromGross(
                    (int) $consultations->filter(fn (Consultation $c) => $c->created_at && $c->created_at->greaterThanOrEqualTo(now()->startOfWeek()))->sum('cost'),
                    $commissionRate
                ),
                'monthly_net' => $this->netFromGross(
                    (int) $consultations->filter(fn (Consultation $c) => $c->created_at && $c->created_at->greaterThanOrEqualTo(now()->startOfMonth()))->sum('cost'),
                    $commissionRate
                ),
            ],
            'mode_breakdown' => $modeStats,
            'cancellations' => $cancellations,
            'rating_distribution' => $ratingCounts,
        ]);
    }

    public function updateProfile(Request $request): JsonResponse
    {
        $astro = $this->resolveAstrologer($request);
        if (!$astro) {
            return response()->json(['success' => false, 'message' => 'Forbidden'], 403);
        }

        $data = $request->validate([
            'name' => ['sometimes', 'string', 'min:2', 'max:120'],
            'city' => ['sometimes', 'string', 'max:120'],
            'languages' => ['sometimes', 'array', 'min:1'],
            'languages.*' => ['string', 'max:40'],
            'specializations' => ['sometimes', 'array', 'min:1'],
            'specializations.*' => ['string', 'max:60'],
            'experience_years' => ['sometimes', 'integer', 'min:0', 'max:70'],
            'bio' => ['sometimes', 'string', 'min:10', 'max:1500'],
            'price_per_min' => ['sometimes', 'integer', 'min:5', 'max:500'],
            'call_rate_per_minute' => ['sometimes', 'integer', 'min:5', 'max:500'],
            'video_price_per_min' => ['sometimes', 'integer', 'min:5', 'max:500'],
            'bank_account_name' => ['sometimes', 'string', 'max:120'],
            'bank_account_number' => ['sometimes', 'string', 'max:40'],
            'bank_ifsc' => ['sometimes', 'string', 'max:20'],
            'pan_number' => ['sometimes', 'string', 'max:20'],
            'push_notifications' => ['sometimes', 'boolean'],
            'call_alerts' => ['sometimes', 'boolean'],
            'chat_alerts' => ['sometimes', 'boolean'],
            'language' => ['sometimes', 'string', 'max:20'],
            'avatar_base64' => ['nullable', 'string'],
        ]);

        $user = $request->user();
        if (isset($data['name']) || isset($data['language']) || isset($data['city'])) {
            $user->update(array_filter([
                'name' => $data['name'] ?? null,
                'language' => $data['language'] ?? null,
                'pob' => $data['city'] ?? null,
            ], fn ($v) => $v !== null));
        }

        $astroUpdates = collect($data)->only([
            'name',
            'city',
            'languages',
            'specializations',
            'experience_years',
            'bio',
            'price_per_min',
            'call_rate_per_minute',
            'video_price_per_min',
            'bank_account_name',
            'bank_account_number',
            'bank_ifsc',
            'pan_number',
            'push_notifications',
            'call_alerts',
            'chat_alerts',
        ])->toArray();

        if (!empty($astroUpdates['bank_ifsc'])) {
            $astroUpdates['bank_ifsc'] = strtoupper($astroUpdates['bank_ifsc']);
        }
        if (!empty($astroUpdates['pan_number'])) {
            $astroUpdates['pan_number'] = strtoupper($astroUpdates['pan_number']);
        }

        if (!empty($data['avatar_base64'])) {
            $raw = base64_decode((string) $data['avatar_base64'], true);
            if ($raw !== false && strlen($raw) > 0) {
                $filename = "avatar_{$user->id}_".Str::random(6).'.jpg';
                Storage::disk('public')->put('astrologer_docs/'.$filename, $raw);
                $astroUpdates['avatar_url'] = '/api/v1/astrologer/docs/'.$filename;
            }
        }

        $astro->update($astroUpdates);

        return response()->json([
            'success' => true,
            'message' => 'Profile updated successfully.',
            'user' => $user->fresh(),
            'astrologer' => $astro->fresh(),
        ]);
    }

    public function docMedia(string $filename)
    {
        $safe = basename($filename);
        $path = 'astrologer_docs/'.$safe;
        if (!Storage::disk('public')->exists($path)) {
            abort(404);
        }

        return Storage::disk('public')->response($path);
    }

    private function buildEarningsPayload(Astrologer $astro): array
    {
        $commissionRate = (int) ($astro->commission_rate ?: 25);
        $consultations = Consultation::with(['user:id,name'])
            ->where('astrologer_id', $astro->id)
            ->latest('id')
            ->get();

        $completedPaid = $consultations->filter(fn (Consultation $c) => $c->status === 'Completed' && (int) $c->cost > 0);
        $activePaid = $consultations->filter(fn (Consultation $c) => $c->status !== 'Completed' && (int) $c->cost > 0);

        $grossTotal = (int) $completedPaid->sum('cost');
        $commissionTotal = (int) floor(($grossTotal * $commissionRate) / 100);
        $netTotal = max(0, $grossTotal - $commissionTotal);
        $pendingSettlement = $this->netFromGross((int) $activePaid->sum('cost'), $commissionRate);

        $payouts = AstrologerPayout::where('astrologer_id', $astro->id)->latest()->get();
        $claimedOrSettled = (int) $payouts->whereIn('status', ['Processing', 'Settled'])->sum('net_amount');
        $availableBalance = max(0, $netTotal - $claimedOrSettled);

        $todayGross = (int) $completedPaid->filter(fn (Consultation $c) => $c->created_at?->isToday() ?? false)->sum('cost');
        $weeklyGross = (int) $completedPaid->filter(fn (Consultation $c) => $c->created_at && $c->created_at->greaterThanOrEqualTo(now()->startOfWeek()))->sum('cost');
        $monthlyGross = (int) $completedPaid->filter(fn (Consultation $c) => $c->created_at && $c->created_at->greaterThanOrEqualTo(now()->startOfMonth()))->sum('cost');

        $ledger = $completedPaid->map(function (Consultation $c) use ($commissionRate) {
            $gross = (int) $c->cost;
            $fee = (int) floor(($gross * $commissionRate) / 100);

            return [
                'consultation_id' => $c->id,
                'customer_name' => $c->user?->name ?? 'Seeker',
                'mode' => $c->mode,
                'duration_mins' => $c->duration_mins,
                'gross_amount' => $gross,
                'commission_amount' => $fee,
                'net_amount' => max(0, $gross - $fee),
                'created_at' => $c->created_at?->toIso8601String(),
            ];
        })->values();

        return [
            'summary' => [
                'today_earnings' => $this->netFromGross($todayGross, $commissionRate),
                'weekly_earnings' => $this->netFromGross($weeklyGross, $commissionRate),
                'monthly_earnings' => $this->netFromGross($monthlyGross, $commissionRate),
                'total_gross_earnings' => $grossTotal,
                'platform_commission' => $commissionTotal,
                'total_net_earnings' => $netTotal,
                'commission_rate' => $commissionRate,
                'completed_consultations' => $completedPaid->count(),
                'pending_settlement' => $pendingSettlement,
                'withdrawn_amount' => $claimedOrSettled,
                'available_payout_balance' => $availableBalance,
            ],
            'bank_details' => [
                'bank_account_name' => $astro->bank_account_name,
                'bank_account_number' => $astro->bank_account_number,
                'bank_ifsc' => $astro->bank_ifsc,
                'pan_number' => $astro->pan_number,
            ],
            'payouts' => $payouts,
            'consultation_ledger' => $ledger,
        ];
    }
}
