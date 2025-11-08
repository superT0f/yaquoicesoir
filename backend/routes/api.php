<?php

use App\Http\Controllers\Api\ProgrammeController;
use App\Http\Controllers\BackofficeController;
use Illuminate\Support\Facades\Route;

Route::get('/programmes', [ProgrammeController::class, 'index']);

// Backoffice API routes
Route::prefix('backoffice')->group(function () {
    Route::get('/', [BackofficeController::class, 'index'])->name('backoffice.index');
    Route::post('/command/{command}', [BackofficeController::class, 'executeCommand'])->name('backoffice.command');
    Route::post('/images', [BackofficeController::class, 'downloadImages'])->name('backoffice.images');
});

Route::get('/', function () {
    return response()->json([
        'message' => 'YaQuoiCeSoir API',
        'version' => '1.0'
    ]);
});