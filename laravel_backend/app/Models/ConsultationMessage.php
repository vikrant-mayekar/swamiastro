<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ConsultationMessage extends Model
{
    protected $fillable = [
        'consultation_id',
        'sender_role',
        'message_type',
        'body',
        'attachment_name',
        'attachment_url',
        'attachment_size',
        'duration_secs',
        'read_at',
    ];

    protected function casts(): array
    {
        return [
            'attachment_size' => 'integer',
            'duration_secs' => 'integer',
            'read_at' => 'datetime',
        ];
    }

    public function consultation(): BelongsTo
    {
        return $this->belongsTo(Consultation::class);
    }
}
