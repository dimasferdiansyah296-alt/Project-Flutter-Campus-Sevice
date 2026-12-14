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

class NotifikasiTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_hanya_melihat_notifikasi_milikinya(): void
    {
        $user = User::factory()->create();
        $lain = User::factory()->create();
        $laporan = $this->laporanUntuk($user);

        Notifikasi::create(['user_id' => $user->id, 'laporan_id' => $laporan->id, 'judul' => 'A', 'pesan' => 'a', 'is_read' => false]);
        Notifikasi::create(['user_id' => $user->id, 'laporan_id' => $laporan->id, 'judul' => 'B', 'pesan' => 'b', 'is_read' => true]);
        Notifikasi::create(['user_id' => $lain->id, 'laporan_id' => $laporan->id, 'judul' => 'C', 'pesan' => 'c', 'is_read' => false]);

        Sanctum::actingAs($user);

        $this->getJson('/api/notifikasi')
            ->assertStatus(200)
            ->assertJsonPath('belum_dibaca', 1)
            ->assertJsonCount(2, 'notifikasi.data');
    }

    public function test_daftar_notifikasi_dapat_difilter_unread(): void
    {
        $user = User::factory()->create();
        $laporan = $this->laporanUntuk($user);
        Notifikasi::create(['user_id' => $user->id, 'laporan_id' => $laporan->id, 'judul' => 'A', 'pesan' => 'a', 'is_read' => false]);
        Notifikasi::create(['user_id' => $user->id, 'laporan_id' => $laporan->id, 'judul' => 'B', 'pesan' => 'b', 'is_read' => true]);

        Sanctum::actingAs($user);

        $this->getJson('/api/notifikasi?unread=1')
            ->assertStatus(200)
            ->assertJsonCount(1, 'notifikasi.data');
    }

    public function test_user_bisa_menandai_notifikasi_miliknya_sudah_dibaca(): void
    {
        $user = User::factory()->create();
        $laporan = $this->laporanUntuk($user);
        $notifikasi = Notifikasi::create(['user_id' => $user->id, 'laporan_id' => $laporan->id, 'judul' => 'A', 'pesan' => 'a', 'is_read' => false]);

        Sanctum::actingAs($user);

        $this->patchJson('/api/notifikasi/'.$notifikasi->id.'/read')
            ->assertStatus(200)
            ->assertJsonPath('notifikasi.is_read', true);

        $this->assertDatabaseHas('notifikasi', ['id' => $notifikasi->id, 'is_read' => true]);
    }

    public function test_user_tidak_bisa_menandai_notifikasi_milik_orang_lain(): void
    {
        $user = User::factory()->create();
        $lain = User::factory()->create();
        $laporan = $this->laporanUntuk($user);
        $notifikasi = Notifikasi::create(['user_id' => $lain->id, 'laporan_id' => $laporan->id, 'judul' => 'A', 'pesan' => 'a', 'is_read' => false]);

        Sanctum::actingAs($user);

        $this->patchJson('/api/notifikasi/'.$notifikasi->id.'/read')->assertStatus(403);

        $this->assertDatabaseHas('notifikasi', ['id' => $notifikasi->id, 'is_read' => false]);
    }

    public function test_user_bisa_menandai_semua_notifikasi_sudah_dibaca(): void
    {
        $user = User::factory()->create();
        $lain = User::factory()->create();
        $laporan = $this->laporanUntuk($user);
        Notifikasi::create(['user_id' => $user->id, 'laporan_id' => $laporan->id, 'judul' => 'A', 'pesan' => 'a', 'is_read' => false]);
        Notifikasi::create(['user_id' => $user->id, 'laporan_id' => $laporan->id, 'judul' => 'B', 'pesan' => 'b', 'is_read' => false]);
        $notifLain = Notifikasi::create(['user_id' => $lain->id, 'laporan_id' => $laporan->id, 'judul' => 'C', 'pesan' => 'c', 'is_read' => false]);

        Sanctum::actingAs($user);

        $this->patchJson('/api/notifikasi/read-all')->assertStatus(200);

        $this->assertEquals(0, Notifikasi::where('user_id', $user->id)->where('is_read', false)->count());
        $this->assertDatabaseHas('notifikasi', ['id' => $notifLain->id, 'is_read' => false]);
    }

    private function laporanUntuk(User $user): Laporan
    {
        $fasilitas = Fasilitas::create(['nama_fasilitas' => 'Lab', 'lokasi' => 'Gedung A']);
        $kategori = KategoriKerusakan::create(['nama_kategori' => 'Elektrikal']);

        return Laporan::create([
            'user_id' => $user->id,
            'fasilitas_id' => $fasilitas->id,
            'kategori_id' => $kategori->id,
            'judul' => 'Lampu mati',
            'deskripsi' => 'Lampu mati',
            'status' => 'Menunggu',
        ]);
    }
}
