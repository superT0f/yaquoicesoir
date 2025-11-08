<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\ProgrammeController;
use App\Http\Controllers\BackofficeController;

// API routes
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

Route::get('/programmes', [ProgrammeController::class, 'index']);

// Backoffice routes (web)
Route::prefix('backoffice')->group(function () {
    // Public routes (no auth needed)
    Route::get('/', [BackofficeController::class, 'login'])->name('backoffice.login');
    Route::post('/authenticate', [BackofficeController::class, 'authenticate'])->name('backoffice.authenticate');

    // Protected routes
    Route::middleware('backoffice.auth')->group(function () {
        Route::get('/dashboard', [BackofficeController::class, 'index'])->name('backoffice.index');
        Route::post('/command/{command}', [BackofficeController::class, 'executeCommand'])->name('backoffice.command');
        Route::post('/images', [BackofficeController::class, 'downloadImages'])->name('backoffice.images');
        Route::post('/logout', [BackofficeController::class, 'logout'])->name('backoffice.logout');
    });
});


