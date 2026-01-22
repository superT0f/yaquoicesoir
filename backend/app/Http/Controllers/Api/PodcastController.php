<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Podcast;
use Illuminate\Http\Request;

class PodcastController extends Controller
{
    public function index()
    {
        $podcasts = Podcast::orderBy('published_at', 'desc')
            ->limit(20)
            ->get();

        return response()->json($podcasts);
    }

    public function fetch(Request $request)
    {
        // Optionally accept a limit param
        $limit = $request->input('limit', 5);

        try {
            $exitCode = \Artisan::call('podcasts:fetch', [
                '--limit' => $limit,
            ]);

            $output = \Artisan::output();

            return response()->json([
                'success' => $exitCode === 0,
                'exit_code' => $exitCode,
                'output' => $output
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'error' => $e->getMessage()
            ], 500);
        }
    }
}
