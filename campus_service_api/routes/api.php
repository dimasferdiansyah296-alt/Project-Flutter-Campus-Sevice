<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\FasilitasController;
use App\Http\Controllers\Api\KategoriKerusakanController;
use App\Http\Controllers\Api\LaporanController;
use App\Http\Controllers\Api\NotifikasiController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\VerifikasiController;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Storage;

/*
|--------------------------------------------------------------------------
| API Campus Service
|--------------------------------------------------------------------------
*/

// Rute publik
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Sajikan berkas gambar dari disk "public" (foto laporan & foto profil).
// Dilewatkan lewat API agar responsnya ikut aturan CORS (config/cors.php),
// sehingga Image.network/NetworkImage pada Flutter Web dapat memuat gambar
// lintas-origin. Tanpa ini, berkas /storage tidak memiliki header CORS dan
// gambar gagal dimuat di aplikasi web.
Route::get('/berkas/{path}', function (string $path) {
    abort_if(str_contains($path, '..'), 404);
    abort_unless(Storage::disk('public')->exists($path), 404);

    return Storage::disk('public')->response($path);
})->where('path', '.*')->name('berkas.show');

// Rute terautentikasi
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);

    // Profil pengguna
    Route::get('/profile', [ProfileController::class, 'show']);
    Route::match(['put', 'post'], '/profile', [ProfileController::class, 'update']);

    // Dashboard pengaduan
    Route::get('/dashboard', [DashboardController::class, 'index']);

    // Fasilitas & kategori (baca untuk semua pengguna)
    Route::get('/fasilitas', [FasilitasController::class, 'index']);
    Route::get('/fasilitas/{fasilitas}', [FasilitasController::class, 'show']);
    Route::get('/kategori', [KategoriKerusakanController::class, 'index']);
    Route::get('/kategori/{kategori}', [KategoriKerusakanController::class, 'show']);

    // Laporan (index, store, show, update, destroy) dengan otorisasi di controller
    Route::apiResource('laporan', LaporanController::class);

    // Riwayat verifikasi sebuah laporan
    Route::get('/laporan/{laporan}/verifikasi', [VerifikasiController::class, 'index']);

    // Notifikasi
    Route::get('/notifikasi', [NotifikasiController::class, 'index']);
    Route::patch('/notifikasi/read-all', [NotifikasiController::class, 'markAllRead']);
    Route::patch('/notifikasi/{notifikasi}/read', [NotifikasiController::class, 'markRead']);

    // Rute khusus admin
    Route::middleware('admin')->group(function () {
        Route::post('/fasilitas', [FasilitasController::class, 'store']);
        Route::put('/fasilitas/{fasilitas}', [FasilitasController::class, 'update']);
        Route::delete('/fasilitas/{fasilitas}', [FasilitasController::class, 'destroy']);

        Route::post('/kategori', [KategoriKerusakanController::class, 'store']);
        Route::put('/kategori/{kategori}', [KategoriKerusakanController::class, 'update']);
        Route::delete('/kategori/{kategori}', [KategoriKerusakanController::class, 'destroy']);

        // Verifikasi laporan & perubahan status
        Route::post('/laporan/{laporan}/verifikasi', [VerifikasiController::class, 'store']);
    });
});
