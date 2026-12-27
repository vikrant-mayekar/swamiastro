<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Consultation extends Model
{
    protected $fillable = [
        'user_id',
        'astrologer_id',
        'mode',
        'duration_mins',
        'cost',
        'rate_per_min',
        'status',
        'call_state',
        'last_message',
        'user_typing',
        'astro_typing',
        'unread_user_count',
        'unread_astro_count',
        'messages',
        'rtc_offer',
        'rtc_answer',
        'end_reason',
        'accepted_at',
        'last_billed_at',
        'ended_at',
    ];

    protected function casts(): array
    {
        return [
            'messages' => 'array',
            'rtc_offer' => 'array',
            'rtc_answer' => 'array',
            'user_typing' => 'boolean',
            'astro_typing' => 'boolean',
            'duration_mins' => 'integer',
            'cost' => 'integer',
            'rate_per_min' => 'integer',
            'unread_user_count' => 'integer',
            'unread_astro_count' => 'integer',
            'accepted_at' => 'datetime',
            'last_billed_at' => 'datetime',
            'ended_at' => 'datetime',
        ];
    }

    public function astrologer(): BelongsTo
    {
        return $this->belongsTo(Astrologer::class);
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function structuredMessages(): HasMany
    {
        return $this->hasMany(ConsultationMessage::class)->orderBy('id');
    }

    public function signals(): HasMany
    {
        return $this->hasMany(RtcSignal::class)->orderBy('id');
    }
}
