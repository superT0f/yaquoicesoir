<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return response()->json([
        'message' => 'YaQuoiCeSoir API',
        'version' => '1.0',
        'endpoints' => [
            '/api/programmes' => 'Get TV programmes',
            '/api/channels' => 'Get TV channels (if implemented)',
            '/api/backoffice' => 'Backoffice dashboard',
        ]
    ]);
});
