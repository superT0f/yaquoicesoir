<?php

use App\Http\Controllers\Api\ProgrammeController;
use App\Http\Controllers\Api\PodcastController;
use App\Http\Controllers\BackofficeController;
use Illuminate\Support\Facades\Route;

Route::get('/programmes', [ProgrammeController::class, 'index']);
Route::get('/podcasts', [PodcastController::class, 'index']);
Route::post('/podcasts/fetch', [PodcastController::class, 'fetch']);
Route::get('/', [ProgrammeController::class, 'status']);


// Backoffice API routes are handled in web.php

