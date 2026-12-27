<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class MallOrder extends Model
{
    protected $fillable = [
        'order_code', 'user_id', 'title', 'category', 'amount', 'status',
    ];
}
