<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AskedQuestion extends Model
{
    protected $fillable = [
        'user_id', 'category', 'question', 'status', 'answer',
    ];
}
