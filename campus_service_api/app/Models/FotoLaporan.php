<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class FotoLaporan extends Model
{
    protected $table = 'foto_laporan';

    protected $fillable = [
        'laporan_id',
        'path_foto',
    ];

    protected $appends = ['url_foto'];

    /**
     * URL penuh berkas foto agar dapat langsung diakses aplikasi Flutter.
     * Diarahkan ke rute API agar responsnya memiliki header CORS sehingga
     * Image.network pada Flutter Web dapat memuat gambar lintas-origin.
     */
    public function getUrlFotoAttribute(): string
    {
        return $this->path_foto ? url('/api/berkas/'.$this->path_foto) : '';
    }

    public function laporan(): BelongsTo
    {
        return $this->belongsTo(Laporan::class, 'laporan_id');
    }
}
