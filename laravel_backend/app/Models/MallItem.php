<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class MallItem extends Model
{
    protected $fillable = [
        'title', 'category', 'subtitle', 'price', 'original_price', 'duration_or_spec', 'badge',
    ];
}
