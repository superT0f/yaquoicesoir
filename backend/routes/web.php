<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\BackofficeController;

Route::get('/', function () {
    return response()->json([
        'message' => 'YaQuoiCeSoir API',
        'version' => '1.0',
        'endpoints' => [
            '/api/programmes' => 'Get TV programmes',
            '/api/channels' => 'Get TV channels (if implemented)',
            '/backoffice' => 'Backoffice dashboard',
        ]
    ]);
});

// Backoffice routes
Route::prefix('backoffice')->group(function () {
    Route::get('/', [BackofficeController::class, 'index'])->name('backoffice.index');
    Route::post('/command/{command}', [BackofficeController::class, 'executeCommand'])->name('backoffice.command');
    Route::post('/images', [BackofficeController::class, 'downloadImages'])->name('backoffice.images');
});
