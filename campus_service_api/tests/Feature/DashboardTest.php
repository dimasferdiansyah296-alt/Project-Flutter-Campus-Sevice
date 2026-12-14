<?php

namespace Tests\Feature;

use App\Models\Fasilitas;
use App\Models\KategoriKerusakan;
use App\Models\Laporan;
use App\Models\Notifikasi;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DashboardTest extends TestCase
{
    use RefreshDatabase;

    public function test_dashboard_user_biasa_hanya_menghitung_laporan_miliknya(): void
    {
        $fasilitas = Fasilitas::create(['nama_fasilitas' => 'Lab', 'lokasi' => 'Gedung A']);
        $kategori = KategoriKerusakan::create(['nama_kategori' => 'Elektrikal']);

        $user = User::factory()->create();
        $lain = User::factory()->create();

        $this->buatLaporan($user, $fasilitas, $kategori, 'Menunggu');
        $this->buatLaporan($user, $fasilitas, $kategori, 'Selesai');
        $this->buatLaporan($lain, $fasilitas, $kategori, 'Menunggu');

        Sanctum::actingAs($user);

        $response = $this->getJson('/api/dashboard');

        $response->assertStatus(200)
            ->assertJsonPath('total_laporan', 2)
            ->assertJsonPath('ringkasan_status.Menunggu', 1)
            ->assertJsonPath('ringkasan_status.Selesai', 1)
            ->assertJsonPath('ringkasan_status.Ditolak', 0)
            ->assertJsonMissingPath('total_fasilitas')
            ->assertJsonMissingPath('total_kategori')
            ->assertJsonMissingPath('notifikasi_belum_dibaca');
    }

    public function test_dashboard_admin_mendapat_data_tambahan(): void
    {
        $fasilitas = Fasilitas::create(['nama_fasilitas' => 'Lab', 'lokasi' => 'Gedung A']);
        $kategori = KategoriKerusakan::create(['nama_kategori' => 'Elektrikal']);

        $user = User::factory()->create();
        $admin = User::factory()->create(['role' => 'admin']);

        $laporan = $this->buatLaporan($user, $fasilitas, $kategori, 'Menunggu');

        Notifikasi::create([
            'user_id' => $admin->id,
            'laporan_id' => $laporan->id,
            'judul' => 'Notif',
            'pesan' => 'pesan',
            'is_read' => false,
        ]);

        Sanctum::actingAs($admin);

        $response = $this->getJson('/api/dashboard');

        $response->assertStatus(200)
            ->assertJsonPath('total_laporan', 1)
            ->assertJsonPath('total_fasilitas', 1)
            ->assertJsonPath('total_kategori', 1)
            ->assertJsonPath('notifikasi_belum_dibaca', 1);
    }

    private function buatLaporan(User $user, Fasilitas $fasilitas, KategoriKerusakan $kategori, string $status): Laporan
    {
        return Laporan::create([
            'user_id' => $user->id,
            'fasilitas_id' => $fasilitas->id,
            'kategori_id' => $kategori->id,
            'judul' => 'Laporan '.$status,
            'deskripsi' => 'Deskripsi',
            'status' => $status,
        ]);
    }
}
