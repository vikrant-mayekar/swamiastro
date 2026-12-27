<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Astrologer;
use App\Models\BlogPost;
use App\Models\MallItem;
use App\Services\VedicAstroService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AstroController extends Controller
{
    public function home(Request $request): JsonResponse
    {
        $user = $request->user();
        $astrologers = Astrologer::with('reviews')->get();
        $savedIds = $user ? $user->savedAstrologers()->pluck('astrologers.id')->toArray() : [];

        return response()->json([
            'success' => true,
            'user' => $user,
            'saved_astrologer_ids' => $savedIds,
            'panchang' => VedicAstroService::todayPanchang(),
            'horoscopes' => VedicAstroService::horoscopes(),
            'featured_astrologers' => $astrologers,
            'blogs' => BlogPost::latest()->take(5)->get(),
            'astromall' => MallItem::take(4)->get(),
            'unread_notifications' => $user ? $user->userNotifications()->where('unread', true)->count() : 0,
        ]);
    }

    public function horoscopes(): JsonResponse
    {
        return response()->json([
            'success' => true,
            'horoscopes' => VedicAstroService::horoscopes(),
        ]);
    }

    public function panchang(): JsonResponse
    {
        return response()->json([
            'success' => true,
            'panchang' => VedicAstroService::todayPanchang(),
        ]);
    }

    public function astrologers(Request $request): JsonResponse
    {
        $query = Astrologer::with('reviews');

        if ($request->boolean('online')) {
            $query->where('online', true);
        }

        if ($mode = $request->query('mode')) {
            if ($mode !== 'all') {
                $query->whereJsonContains('modes', $mode);
            }
        }

        $items = $query->get();

        if ($spec = $request->query('specialization')) {
            if ($spec !== 'All') {
                $items = $items->filter(function ($a) use ($spec) {
                    foreach ($a->specializations as $s) {
                        if (stripos($s, $spec) !== false) {
                            return true;
                        }
                    }

                    return false;
                })->values();
            }
        }

        if ($search = trim((string) $request->query('search', ''))) {
            $items = $items->filter(function ($a) use ($search) {
                if (stripos($a->name, $search) !== false) {
                    return true;
                }
                foreach (array_merge($a->specializations, $a->languages) as $tag) {
                    if (stripos($tag, $search) !== false) {
                        return true;
                    }
                }

                return false;
            })->values();
        }

        if ($request->query('sort') === 'price_asc') {
            $items = $items->sortBy('price_per_min')->values();
        }

        return response()->json([
            'success' => true,
            'astrologers' => $items,
        ]);
    }

    public function astrologerDetail(int $id): JsonResponse
    {
        $astro = Astrologer::with('reviews')->findOrFail($id);

        return response()->json([
            'success' => true,
            'astrologer' => $astro,
        ]);
    }

    public function toggleSave(Request $request, int $id): JsonResponse
    {
        $astro = Astrologer::findOrFail($id);
        $user = $request->user();
        $exists = $user->savedAstrologers()->where('astrologer_id', $astro->id)->exists();

        if ($exists) {
            $user->savedAstrologers()->detach($astro->id);
        } else {
            $user->savedAstrologers()->attach($astro->id);
        }

        return response()->json([
            'success' => true,
            'saved' => !$exists,
            'saved_astrologer_ids' => $user->savedAstrologers()->pluck('astrologers.id'),
        ]);
    }

    public function savedAstrologers(Request $request): JsonResponse
    {
        return response()->json([
            'success' => true,
            'astrologers' => $request->user()->savedAstrologers()->with('reviews')->get(),
        ]);
    }

    public function blogs(): JsonResponse
    {
        return response()->json([
            'success' => true,
            'blogs' => BlogPost::latest()->get(),
        ]);
    }

    public function blogDetail(int $id): JsonResponse
    {
        $post = BlogPost::findOrFail($id);
        $post->increment('views');

        return response()->json([
            'success' => true,
            'blog' => $post->fresh(),
        ]);
    }
}
