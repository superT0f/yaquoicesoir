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
}
