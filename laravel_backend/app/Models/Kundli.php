<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Kundli extends Model
{
    protected $fillable = [
        'user_id', 'name', 'gender', 'dob', 'tob', 'pob',
        'lagna_sign', 'moon_sign', 'nakshatra',
        'lagna_houses', 'navamsa_houses', 'planets', 'dashas',
    ];

    protected function casts(): array
    {
        return [
            'lagna_houses' => 'array',
            'navamsa_houses' => 'array',
            'planets' => 'array',
            'dashas' => 'array',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
