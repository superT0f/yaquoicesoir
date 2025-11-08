<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\BackofficeController;

Route::get('/', function () {
    return response()->json([
        'message' => 'Welcome to YaQuoiCeSoir',
        'version' => '1.0'
    ]);
});

// Backoffice routes (web - supports sessions and CSRF)
Route::prefix('backoffice')->group(function () {
    Route::get('/', [BackofficeController::class, 'login'])->name('backoffice.login');
    Route::post('/authenticate', [BackofficeController::class, 'authenticate'])->name('backoffice.authenticate');

    Route::middleware('backoffice.auth')->group(function () {
        Route::get('/dashboard', [BackofficeController::class, 'index'])->name('backoffice.index');
        Route::post('/command/{command}', [BackofficeController::class, 'executeCommand'])->name('backoffice.command');
        Route::post('/images', [BackofficeController::class, 'downloadImages'])->name('backoffice.images');
        Route::post('/logout', [BackofficeController::class, 'logout'])->name('backoffice.logout');
    });
});

