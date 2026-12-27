<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class AstrologerPayout extends Model
{
    protected $fillable = [
        'astrologer_id',
        'payout_code',
        'gross_amount',
        'commission_amount',
        'net_amount',
        'bank_summary',
        'status',
        'processed_at',
    ];

    protected function casts(): array
    {
        return [
            'gross_amount' => 'integer',
            'commission_amount' => 'integer',
            'net_amount' => 'integer',
            'processed_at' => 'datetime',
        ];
    }

    public function astrologer(): BelongsTo
    {
        return $this->belongsTo(Astrologer::class);
    }
}
