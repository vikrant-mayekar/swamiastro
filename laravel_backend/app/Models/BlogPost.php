<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class BlogPost extends Model
{
    protected $fillable = [
        'title', 'excerpt', 'author', 'views', 'read_mins', 'category', 'published_label', 'sections',
    ];

    protected function casts(): array
    {
        return [
            'sections' => 'array',
        ];
    }
}
