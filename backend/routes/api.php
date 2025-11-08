<?php

use App\Http\Controllers\Api\ProgrammeController;
use App\Http\Controllers\BackofficeController;
use Illuminate\Support\Facades\Route;

Route::get('/programmes', [ProgrammeController::class, 'index']);

// Backoffice API routes
Route::prefix('backoffice')->group(function () {
    // Public routes (no auth needed)
    Route::get('/login', [\App\Http\Controllers\BackofficeController::class, 'login'])->name('backoffice.login');
    Route::post('/authenticate', [\App\Http\Controllers\BackofficeController::class, 'authenticate'])->name('backoffice.authenticate');

    // Protected routes
    Route::middleware('backoffice.auth')->group(function () {
        Route::get('/', [\App\Http\Controllers\BackofficeController::class, 'index'])->name('backoffice.index');
        Route::post('/command/{command}', [\App\Http\Controllers\BackofficeController::class, 'executeCommand'])->name('backoffice.command');
        Route::post('/images', [\App\Http\Controllers\BackofficeController::class, 'downloadImages'])->name('backoffice.images');
        Route::post('/logout', [\App\Http\Controllers\BackofficeController::class, 'logout'])->name('backoffice.logout');
    });
});

Route::get('/', function () {
    return response()->json([
        'message' => 'YaQuoiCeSoir API',
        'version' => '1.0'
    ]);
});