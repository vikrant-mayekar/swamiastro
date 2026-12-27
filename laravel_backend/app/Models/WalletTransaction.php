<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class WalletTransaction extends Model
{
    protected $fillable = [
        'txn_id', 'user_id', 'title', 'subtitle', 'amount', 'bonus', 'type', 'status', 'method', 'reason',
    ];
}
