<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class RejectSuspendedUsers
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();
        if ($user && $user->is_suspended) {
            $user->currentAccessToken()?->delete();

            return response()->json([
                'success' => false,
                'code' => 'ACCOUNT_SUSPENDED',
                'message' => 'Your account has been suspended by Swami Astro Administration.',
            ], 403);
        }

        return $next($request);
    }
}
