<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\ProgrammeService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ProgrammeController extends Controller
{
    public function __construct(private ProgrammeService $programmeService)
    {
    }

    public function index(Request $request): JsonResponse
    {
        $date = $request->get('date', now()->format('Y-m-d'));
        
        try {
            $data = $this->programmeService->getPrimeTimeProgrammes($date);
            $data['last_update'] = $this->programmeService->getLastUpdateDate();
            return response()->json($data);
        } catch (\Exception $e) {
            return response()->json([
                'error' => 'Unable to fetch programmes',
                'message' => $e->getMessage()
            ], 500);
        }
    }

    public function status(): JsonResponse
    {
        return response()->json([
            'message' => 'YaQuoiCeSoir API',
            'version' => '1.0',
            'last_update' => $this->programmeService->getLastUpdateDate(),
            'endpoints' => [
                '/api/programmes' => 'Get TV programmes',
                '/api/backoffice' => 'Backoffice dashboard',
            ]
        ]);
    }
}