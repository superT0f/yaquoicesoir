<?php

use App\Http\Controllers\Api\ProgrammeController;
use App\Http\Controllers\Api\PodcastController;
use App\Http\Controllers\BackofficeController;
use Illuminate\Support\Facades\Route;

Route::get('/programmes', [ProgrammeController::class, 'index']);
Route::get('/podcasts', [PodcastController::class, 'index']);
Route::post('/podcasts/fetch', [PodcastController::class, 'fetch']);
Route::get('/', [ProgrammeController::class, 'status']);
Route::get('/status', [ProgrammeController::class, 'status']);


// Backoffice API routes are handled in web.php


// Routes pour le proxy d'images (contourner les problèmes CORS)
Route::get('/image-proxy/{url}', [App\Http\Controllers\ImageProxyController::class, 'proxy'])
    ->where('url', '.+')
    ->name('image.proxy');

Route::get('/podcast-image/{path}', [App\Http\Controllers\ImageProxyController::class, 'podcastImage'])
    ->where('path', '.+')
    ->name('podcast.image');
