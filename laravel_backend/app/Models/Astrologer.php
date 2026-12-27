<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Astrologer extends Model
{
    protected $fillable = [
        'user_id', 'slug', 'avatar_url', 'name', 'title', 'experience_years',
        'specializations', 'languages', 'rating', 'reviews_count',
        'consultations_count', 'price_per_min', 'call_rate_per_minute',
        'video_price_per_min', 'online', 'is_available', 'status_text',
        'verified', 'is_celebrity', 'modes', 'bio', 'credentials',
        'avatar_config', 'next_available',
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
            'rating' => 'float',
        ];
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(AstrologerReview::class);
    }
}
