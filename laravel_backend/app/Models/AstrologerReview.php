<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class AstrologerReview extends Model
{
    protected $fillable = [
        'astrologer_id', 'user_id', 'author_name', 'rating', 'date_label', 'comment', 'tag',
    ];

    public function astrologer(): BelongsTo
    {
        return $this->belongsTo(Astrologer::class);
    }
}
