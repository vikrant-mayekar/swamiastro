<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AskedQuestion;
use App\Models\MallItem;
use App\Models\MallOrder;
use App\Models\WalletTransaction;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class WalletMallController extends Controller
{
    public function wallet(Request $request): JsonResponse
    {
        $user = $request->user();

        return response()->json([
            'success' => true,
            'wallet_balance' => $user->wallet_balance,
            'transactions' => $user->walletTransactions()->latest()->get(),
        ]);
    }

    public function recharge(Request $request): JsonResponse
    {
        $data = $request->validate([
            'amount' => ['required', 'integer', 'min:50', 'max:100000'],
            'bonus' => ['nullable', 'integer', 'min:0'],
            'method' => ['required', 'string', 'max:60'],
            'simulate_failure' => ['nullable', 'boolean'],
        ]);

        $user = $request->user();
        $txnId = 'TXN'.random_int(10000, 99999);

        if (!empty($data['simulate_failure'])) {
            $txn = WalletTransaction::create([
                'txn_id' => $txnId,
                'user_id' => $user->id,
                'title' => 'Recharge Attempt Failed',
                'subtitle' => "{$data['method']} • Bank server timed out",
                'amount' => $data['amount'],
                'bonus' => 0,
                'type' => 'credit',
                'status' => 'Failed',
                'method' => $data['method'],
                'reason' => 'Bank UPI server timed out',
            ]);

            return response()->json([
                'success' => false,
                'transaction' => $txn,
                'wallet_balance' => $user->wallet_balance,
            ], 402);
        }

        $bonus = $data['bonus'] ?? 0;
        $total = $data['amount'] + $bonus;
        $user->increment('wallet_balance', $total);

        $txn = WalletTransaction::create([
            'txn_id' => $txnId,
            'user_id' => $user->id,
            'title' => 'Wallet Recharge',
            'subtitle' => $bonus > 0 ? "{$data['method']} (+ ₹{$bonus} Bonus)" : $data['method'],
            'amount' => $total,
            'bonus' => $bonus,
            'type' => 'credit',
            'status' => 'Success',
            'method' => $data['method'],
        ]);

        return response()->json([
            'success' => true,
            'transaction' => $txn,
            'wallet_balance' => $user->fresh()->wallet_balance,
        ]);
    }

    public function orders(Request $request): JsonResponse
    {
        $user = $request->user();

        return response()->json([
            'success' => true,
            'wallet_balance' => $user->wallet_balance,
            'transactions' => $user->walletTransactions()->latest()->get(),
            'bookings' => $user->bookings()->with('astrologer')->latest()->get(),
            'mall_orders' => $user->mallOrders()->latest()->get(),
            'reports' => $user->askedQuestions()->latest()->get(),
        ]);
    }

    public function astromall(): JsonResponse
    {
        return response()->json([
            'success' => true,
            'items' => MallItem::all(),
        ]);
    }

    public function placeOrder(Request $request): JsonResponse
    {
        $data = $request->validate([
            'mall_item_id' => ['required', 'exists:mall_items,id'],
        ]);

        $user = $request->user();
        $item = MallItem::findOrFail($data['mall_item_id']);

        if ($user->wallet_balance < $item->price) {
            return response()->json([
                'success' => false,
                'message' => "Insufficient balance. Need ₹{$item->price}.",
            ], 422);
        }

        $category = $item->category === 'Pooja' ? 'Pooja' : 'Astromall';
        $user->decrement('wallet_balance', $item->price);

        WalletTransaction::create([
            'txn_id' => 'TXN'.random_int(10000, 99999),
            'user_id' => $user->id,
            'title' => "{$category} • {$item->title}",
            'subtitle' => 'Swami Astro Order',
            'amount' => $item->price,
            'bonus' => 0,
            'type' => 'debit',
            'status' => 'Success',
            'method' => 'Wallet',
        ]);

        $order = MallOrder::create([
            'order_code' => 'ORD-'.random_int(1000, 9999),
            'user_id' => $user->id,
            'title' => $item->title,
            'category' => $category,
            'amount' => $item->price,
            'status' => $category === 'Pooja' ? 'Scheduled' : 'Confirmed',
        ]);

        return response()->json([
            'success' => true,
            'order' => $order,
            'wallet_balance' => $user->fresh()->wallet_balance,
        ], 201);
    }

    public function activateMembership(Request $request): JsonResponse
    {
        $data = $request->validate([
            'plan' => ['required', 'in:monthly,quarterly'],
        ]);

        $price = $data['plan'] === 'quarterly' ? 499 : 199;
        $title = $data['plan'] === 'quarterly' ? 'Quarterly Seeker Pass' : 'Monthly Daily Pass';
        $user = $request->user();

        if ($user->wallet_balance < $price) {
            return response()->json([
                'success' => false,
                'message' => "Insufficient wallet balance. Need ₹{$price}.",
            ], 422);
        }

        $user->decrement('wallet_balance', $price);
        $user->update(['has_daily_pass' => true]);

        WalletTransaction::create([
            'txn_id' => 'TXN'.random_int(10000, 99999),
            'user_id' => $user->id,
            'title' => "Membership • {$title}",
            'subtitle' => 'Daily Pass Activation',
            'amount' => $price,
            'bonus' => 0,
            'type' => 'debit',
            'status' => 'Success',
            'method' => 'Wallet',
        ]);

        $order = MallOrder::create([
            'order_code' => 'ORD-'.random_int(1000, 9999),
            'user_id' => $user->id,
            'title' => $title,
            'category' => 'Membership',
            'amount' => $price,
            'status' => 'Confirmed',
        ]);

        return response()->json([
            'success' => true,
            'has_daily_pass' => true,
            'order' => $order,
            'wallet_balance' => $user->fresh()->wallet_balance,
        ]);
    }

    public function questions(Request $request): JsonResponse
    {
        return response()->json([
            'success' => true,
            'questions' => $request->user()->askedQuestions()->latest()->get(),
        ]);
    }

    public function submitQuestion(Request $request): JsonResponse
    {
        $data = $request->validate([
            'category' => ['required', 'string', 'max:50'],
            'question' => ['required', 'string', 'min:12', 'max:1000'],
        ]);

        $user = $request->user();
        if ($user->wallet_balance < 99) {
            return response()->json([
                'success' => false,
                'message' => 'Wallet balance below ₹99.',
            ], 422);
        }

        $user->decrement('wallet_balance', 99);
        WalletTransaction::create([
            'txn_id' => 'TXN'.random_int(10000, 99999),
            'user_id' => $user->id,
            'title' => 'Ask a Question • Prashna',
            'subtitle' => $data['category'],
            'amount' => 99,
            'bonus' => 0,
            'type' => 'debit',
            'status' => 'Success',
            'method' => 'Wallet',
        ]);

        $q = AskedQuestion::create([
            'user_id' => $user->id,
            'category' => $data['category'],
            'question' => $data['question'],
            'status' => 'Under Review',
            'answer' => 'Assigned to Acharya Raghavendra Shastri. Written Prashna analysis arrives within 2 hours.',
        ]);

        return response()->json([
            'success' => true,
            'question' => $q,
            'wallet_balance' => $user->fresh()->wallet_balance,
        ], 201);
    }
}
