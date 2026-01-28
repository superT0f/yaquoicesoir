<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Podcast;
use Illuminate\Http\Request;

class PodcastController extends Controller
{
    public function index()
    {
        $podcasts = \Illuminate\Support\Facades\Cache::remember('podcasts_index', 600, function () {
            return Podcast::orderBy('published_at', 'desc')
                ->limit(20)
                ->get()
                ->map(function ($podcast) {
                    // Transformer l'URL de l'image pour utiliser le proxy
                    if ($podcast->image_url && str_contains($podcast->image_url, 'cdn-images-3.listennotes.com')) {
                        // Extraire le chemin après /podcasts/
                        $path = str_replace('https://cdn-images-3.listennotes.com/podcasts/', '', $podcast->image_url);
                        $podcast->image_url = url('/api/podcast-image/' . $path);
                    }
                    return $podcast;
                });
        });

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
