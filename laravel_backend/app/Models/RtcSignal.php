<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class RtcSignal extends Model
{
    protected $fillable = [
        'consultation_id',
        'sender_role',
        'signal_type',
        'payload',
        'consumed',
    ];

    protected function casts(): array
    {
        return [
            'payload' => 'array',
            'consumed' => 'boolean',
        ];
    }

    public function consultation(): BelongsTo
    {
        return $this->belongsTo(Consultation::class);
    }
}
