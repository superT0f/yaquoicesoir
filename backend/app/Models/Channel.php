<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Channel extends Model
{
    use HasFactory;

    protected $table = 'channels';

    protected $fillable = [
        'channel_id',
        'display_name',
        'icon_url',
    ];

    public function programmes(): HasMany
    {
        return $this->hasMany(Programme::class, 'channel_id', 'channel_id');
    }
}