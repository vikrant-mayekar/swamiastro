<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Kundli;
use App\Services\VedicAstroService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class KundliController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        return response()->json([
            'success' => true,
            'kundlis' => $request->user()->kundlis()->latest()->get(),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:120'],
            'gender' => ['required', 'string', 'in:Male,Female,Other'],
            'dob' => ['required', 'string', 'max:30'],
            'tob' => ['required', 'string', 'max:20'],
            'pob' => ['required', 'string', 'max:120'],
        ]);

        $chart = VedicAstroService::buildKundliChart($data['name'], $data['dob'], $data['tob']);

        $kundli = Kundli::create(array_merge($data, [
            'user_id' => $request->user()->id,
        ], $chart));

        return response()->json([
            'success' => true,
            'kundli' => $kundli,
        ], 201);
    }

    public function matching(Request $request): JsonResponse
    {
        $data = $request->validate([
            'boy_name' => ['required', 'string', 'max:100'],
            'boy_dob' => ['required', 'string', 'max:30'],
            'girl_name' => ['required', 'string', 'max:100'],
            'girl_dob' => ['required', 'string', 'max:30'],
        ]);

        $result = VedicAstroService::calculateGunMilan(
            $data['boy_name'],
            $data['boy_dob'],
            $data['girl_name'],
            $data['girl_dob']
        );

        return response()->json([
            'success' => true,
            'matching' => $result,
        ]);
    }
}
