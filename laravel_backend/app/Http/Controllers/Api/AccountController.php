<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AppReview;
use App\Models\SupportTicket;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AccountController extends Controller
{
    public function profile(Request $request): JsonResponse
    {
        return response()->json([
            'success' => true,
            'user' => $request->user(),
        ]);
    }

    public function updateProfile(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['sometimes', 'string', 'max:120'],
            'email' => ['sometimes', 'email', 'max:150'],
            'gender' => ['sometimes', 'in:Male,Female,Other'],
            'dob' => ['sometimes', 'string', 'max:30'],
            'tob' => ['sometimes', 'string', 'max:20'],
            'pob' => ['sometimes', 'string', 'max:120'],
            'rashi_id' => ['sometimes', 'string', 'max:30'],
            'language' => ['sometimes', 'string', 'max:10'],
            'theme_color' => ['sometimes', 'string', 'max:20'],
        ]);

        $user = $request->user();
        $user->update($data);

        return response()->json([
            'success' => true,
            'user' => $user->fresh(),
        ]);
    }

    public function notifications(Request $request): JsonResponse
    {
        return response()->json([
            'success' => true,
            'notifications' => $request->user()->userNotifications()->latest()->get(),
        ]);
    }

    public function markAllRead(Request $request): JsonResponse
    {
        $request->user()->userNotifications()->update(['unread' => false]);

        return response()->json([
            'success' => true,
        ]);
    }

    public function submitReview(Request $request): JsonResponse
    {
        $data = $request->validate([
            'rating' => ['required', 'integer', 'min:1', 'max:5'],
            'comment' => ['nullable', 'string', 'max:1000'],
        ]);

        $review = AppReview::create([
            'user_id' => $request->user()->id,
            'rating' => $data['rating'],
            'comment' => $data['comment'] ?? null,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Submit Successful',
            'review' => $review,
        ], 201);
    }

    public function submitTicket(Request $request): JsonResponse
    {
        $data = $request->validate([
            'subject' => ['required', 'string', 'max:160'],
            'message' => ['required', 'string', 'max:2000'],
        ]);

        $ticket = SupportTicket::create([
            'ticket_code' => 'SA-'.random_int(1000, 9999),
            'user_id' => $request->user()->id,
            'subject' => $data['subject'],
            'message' => $data['message'],
            'status' => 'Open',
        ]);

        return response()->json([
            'success' => true,
            'ticket' => $ticket,
        ], 201);
    }
}
