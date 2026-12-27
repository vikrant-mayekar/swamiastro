<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Astrologer extends Model
{
    protected $fillable = [
        'user_id',
        'slug',
        'avatar_url',
        'name',
        'title',
        'city',
        'experience_years',
        'specializations',
        'languages',
        'rating',
        'reviews_count',
        'consultations_count',
        'price_per_min',
        'call_rate_per_minute',
        'video_price_per_min',
        'commission_rate',
        'online',
        'is_available',
        'availability_state',
        'status_text',
        'verified',
        'verification_status',
        'verification_note',
        'is_celebrity',
        'modes',
        'bio',
        'credentials',
        'avatar_config',
        'next_available',
        'gov_id_number',
        'gov_id_doc',
        'cert_doc',
        'pan_number',
        'bank_account_name',
        'bank_account_number',
        'bank_ifsc',
        'push_notifications',
        'call_alerts',
        'chat_alerts',
    ];

    protected function casts(): array
    {
        return [
            'specializations' => 'array',
            'languages' => 'array',
            'modes' => 'array',
            'avatar_config' => 'array',
            'online' => 'boolean',
            'is_available' => 'boolean',
            'verified' => 'boolean',
            'is_celebrity' => 'boolean',
            'push_notifications' => 'boolean',
            'call_alerts' => 'boolean',
            'chat_alerts' => 'boolean',
            'rating' => 'float',
            'commission_rate' => 'integer',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(AstrologerReview::class);
    }

    public function consultations(): HasMany
    {
        return $this->hasMany(Consultation::class);
    }

    public function payouts(): HasMany
    {
        return $this->hasMany(AstrologerPayout::class);
    }
}
