<?php

namespace App\Models;

use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'role',
        'name',
        'phone',
        'email',
        'password',
        'gender',
        'dob',
        'tob',
        'pob',
        'rashi_id',
        'language',
        'theme_color',
        'wallet_balance',
        'has_daily_pass',
        'is_suspended',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'wallet_balance' => 'integer',
            'has_daily_pass' => 'boolean',
            'is_suspended' => 'boolean',
        ];
    }

    public function kundlis(): HasMany
    {
        return $this->hasMany(Kundli::class);
    }

    public function consultations(): HasMany
    {
        return $this->hasMany(Consultation::class);
    }

    public function bookings(): HasMany
    {
        return $this->hasMany(Booking::class);
    }

    public function walletTransactions(): HasMany
    {
        return $this->hasMany(WalletTransaction::class);
    }

    public function mallOrders(): HasMany
    {
        return $this->hasMany(MallOrder::class);
    }

    public function askedQuestions(): HasMany
    {
        return $this->hasMany(AskedQuestion::class);
    }

    public function userNotifications(): HasMany
    {
        return $this->hasMany(UserNotification::class);
    }

    public function savedAstrologers(): BelongsToMany
    {
        return $this->belongsToMany(Astrologer::class, 'saved_astrologers')->withTimestamps();
    }

    public function rbacRoles(): BelongsToMany
    {
        return $this->belongsToMany(Role::class, 'role_user');
    }

    public function permissionOverrides(): BelongsToMany
    {
        return $this->belongsToMany(Permission::class, 'user_permission_overrides')
            ->withPivot('allowed');
    }

    public function roleSlugs(): array
    {
        return $this->rbacRoles()->pluck('slug')->values()->all();
    }

    public function effectivePermissions(): array
    {
        if ($this->role === 'super_admin' || $this->rbacRoles()->where('slug', 'super_admin')->exists()) {
            return Permission::query()->pluck('slug')->values()->all();
        }

        $rolePerms = $this->rbacRoles()
            ->with('permissions:id,slug')
            ->get()
            ->flatMap(fn (Role $r) => $r->permissions->pluck('slug'))
            ->unique()
            ->values();

        $overrides = $this->permissionOverrides()->get();
        $allowed = $overrides->filter(fn (Permission $p) => (bool) $p->pivot->allowed)->pluck('slug');
        $denied = $overrides->filter(fn (Permission $p) => !(bool) $p->pivot->allowed)->pluck('slug');

        return $rolePerms
            ->merge($allowed)
            ->reject(fn (string $slug) => $denied->contains($slug))
            ->unique()
            ->values()
            ->all();
    }

    public function hasPermission(string $permissionSlug): bool
    {
        if ($this->is_suspended) {
            return false;
        }
        if ($this->role === 'super_admin' || $this->rbacRoles()->where('slug', 'super_admin')->exists()) {
            return true;
        }

        return in_array($permissionSlug, $this->effectivePermissions(), true);
    }
}
