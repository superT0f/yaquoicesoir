<?php

use App\Http\Controllers\Api\ProgrammeController;
use Illuminate\Support\Facades\Route;

Route::get('/programmes', [ProgrammeController::class, 'index']);

Route::get('/', function () {
    return response()->json([
        'message' => 'YaQuoiCeSoir API',
        'version' => '1.0'
    ]);
});
