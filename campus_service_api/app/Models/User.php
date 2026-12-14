<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    /** @use HasFactory<\Database\Factories\UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    /**
     * The attributes that are mass assignable.
     *
     * @var list<string>
     */
    protected $fillable = [
        'nama',
        'nim',
        'email',
        'password',
        'role',
        'foto_profil',
    ];

    /**
     * The attributes that should be hidden for serialization.
     *
     * @var list<string>
     */
    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected $appends = ['url_foto_profil'];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'password' => 'hashed',
        ];
    }

    public function isAdmin(): bool
    {
        return $this->role === 'admin';
    }

    /**
     * URL penuh foto profil agar dapat langsung diakses aplikasi Flutter.
     * Diarahkan ke rute API agar responsnya memiliki header CORS sehingga
     * NetworkImage pada Flutter Web dapat memuat gambar lintas-origin.
     */
    public function getUrlFotoProfilAttribute(): string
    {
        return $this->foto_profil ? url('/api/berkas/'.$this->foto_profil) : '';
    }

    /**
     * Laporan yang dibuat oleh pengguna ini.
     */
    public function laporan(): HasMany
    {
        return $this->hasMany(Laporan::class, 'user_id');
    }

    /**
     * Verifikasi yang dilakukan oleh admin ini.
     */
    public function verifikasi(): HasMany
    {
        return $this->hasMany(VerifikasiLaporan::class, 'admin_id');
    }

    /**
     * Notifikasi yang diterima pengguna ini.
     */
    public function notifikasi(): HasMany
    {
        return $this->hasMany(Notifikasi::class, 'user_id');
    }
}
