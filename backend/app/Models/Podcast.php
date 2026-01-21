<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Podcast extends Model
{
    use SoftDeletes;

    protected $fillable = [
        'external_id',
        'title',
        'summary',
        'url',
        'image_url',
        'audio_url',
        'podcast_title',
        'published_at',
    ];

    protected $casts = [
        'published_at' => 'datetime',
    ];
}
