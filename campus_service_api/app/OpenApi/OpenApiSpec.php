<?php

namespace App\OpenApi;

use OpenApi\Attributes as OA;

/**
 * Spesifikasi root dokumentasi OpenAPI (Swagger) untuk Campus Service API.
 *
 * File ini hanya menyimpan metadata level-root (Info, Server, SecurityScheme, Tag).
 * Detail setiap endpoint diletakkan sebagai atribut pada method controller terkait.
 */
#[OA\Info(
    version: '1.0.0',
    title: 'Campus Service API',
    description: 'REST API layanan pengaduan fasilitas kampus. Menyediakan autentikasi (register/login), pengelolaan profil, dashboard pengaduan, master data fasilitas dan kategori kerusakan, laporan kerusakan beserta foto, verifikasi laporan oleh admin, serta notifikasi pengguna.',
    contact: new OA\Contact(
        name: 'Tim Campus Service',
        email: 'support@campus-service.test',
    ),
)]
#[OA\Server(
    url: 'http://127.0.0.1:8000',
    description: 'Lokal',
)]
#[OA\SecurityScheme(
    securityScheme: 'bearerAuth',
    type: 'http',
    scheme: 'bearer',
    bearerFormat: 'JWT',
    description: 'Masukkan token dari /api/login',
)]
#[OA\Tag(
    name: 'Auth',
    description: 'Registrasi, login, logout, dan data pengguna aktif.',
)]
#[OA\Tag(
    name: 'Profil',
    description: 'Melihat dan memperbarui profil pengguna yang sedang login.',
)]
#[OA\Tag(
    name: 'Dashboard',
    description: 'Ringkasan statistik pengaduan.',
)]
#[OA\Tag(
    name: 'Fasilitas',
    description: 'Master data fasilitas kampus.',
)]
#[OA\Tag(
    name: 'Kategori',
    description: 'Master data kategori kerusakan.',
)]
#[OA\Tag(
    name: 'Laporan',
    description: 'Pengaduan kerusakan fasilitas beserta foto.',
)]
#[OA\Tag(
    name: 'Verifikasi',
    description: 'Riwayat dan proses verifikasi status laporan oleh admin.',
)]
#[OA\Tag(
    name: 'Notifikasi',
    description: 'Notifikasi perkembangan laporan untuk pengguna.',
)]
class OpenApiSpec
{
}
