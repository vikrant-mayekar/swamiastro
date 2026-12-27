<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class UserNotification extends Model
{
    protected $fillable = [
        'user_id', 'title', 'body', 'type', 'unread', 'time_label',
    ];

    protected function casts(): array
    {
        return [
            'unread' => 'boolean',
        ];
    }
}
