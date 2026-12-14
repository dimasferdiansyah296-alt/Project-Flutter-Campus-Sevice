<?php

namespace Tests\Feature;

use App\Models\Fasilitas;
use App\Models\KategoriKerusakan;
use App\Models\Laporan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class VerifikasiTest extends TestCase
{
    use RefreshDatabase;

    public function test_admin_bisa_memverifikasi_dan_mengubah_status_laporan(): void
    {
        [$user, $laporan] = $this->siapkanLaporan();
        $admin = User::factory()->create(['role' => 'admin']);

        Sanctum::actingAs($admin);

        $response = $this->postJson('/api/laporan/'.$laporan->id.'/verifikasi', [
            'status_baru' => 'Diproses',
            'catatan' => 'Sedang ditangani.',
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('laporan.status', 'Diproses');

        $this->assertDatabaseHas('laporan', ['id' => $laporan->id, 'status' => 'Diproses']);
        $this->assertDatabaseHas('verifikasi_laporan', [
            'laporan_id' => $laporan->id,
            'admin_id' => $admin->id,
            'status_baru' => 'Diproses',
            'catatan' => 'Sedang ditangani.',
        ]);
        $this->assertDatabaseHas('riwayat_status', ['laporan_id' => $laporan->id, 'status' => 'Diproses']);
        $this->assertDatabaseHas('notifikasi', ['laporan_id' => $laporan->id, 'user_id' => $user->id]);
        $this->assertEquals(1, $laporan->notifikasi()->count());
    }

    public function test_user_biasa_tidak_bisa_memverifikasi_laporan(): void
    {
        [$user, $laporan] = $this->siapkanLaporan();

        Sanctum::actingAs($user);

        $this->postJson('/api/laporan/'.$laporan->id.'/verifikasi', ['status_baru' => 'Diproses'])
            ->assertStatus(403);

        $this->assertDatabaseHas('laporan', ['id' => $laporan->id, 'status' => 'Menunggu']);
    }

    public function test_verifikasi_gagal_jika_status_baru_tidak_valid(): void
    {
        [, $laporan] = $this->siapkanLaporan();
        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        $this->postJson('/api/laporan/'.$laporan->id.'/verifikasi', ['status_baru' => 'TidakValid'])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['status_baru']);
    }

    public function test_pemilik_dan_admin_bisa_melihat_riwayat_verifikasi(): void
    {
        [$user, $laporan] = $this->siapkanLaporan();
        $admin = User::factory()->create(['role' => 'admin']);
        $laporan->verifikasi()->create([
            'admin_id' => $admin->id,
            'status_baru' => 'Diverifikasi',
            'catatan' => 'ok',
        ]);

        Sanctum::actingAs($user);
        $this->getJson('/api/laporan/'.$laporan->id.'/verifikasi')
            ->assertStatus(200)
            ->assertJsonCount(1, 'verifikasi');

        Sanctum::actingAs($admin);
        $this->getJson('/api/laporan/'.$laporan->id.'/verifikasi')
            ->assertStatus(200)
            ->assertJsonCount(1, 'verifikasi');
    }

    public function test_user_lain_tidak_bisa_melihat_riwayat_verifikasi(): void
    {
        [, $laporan] = $this->siapkanLaporan();

        Sanctum::actingAs(User::factory()->create());

        $this->getJson('/api/laporan/'.$laporan->id.'/verifikasi')->assertStatus(403);
    }

    private function siapkanLaporan(): array
    {
        $fasilitas = Fasilitas::create(['nama_fasilitas' => 'Lab', 'lokasi' => 'Gedung A']);
        $kategori = KategoriKerusakan::create(['nama_kategori' => 'Elektrikal']);
        $user = User::factory()->create();

        $laporan = Laporan::create([
            'user_id' => $user->id,
            'fasilitas_id' => $fasilitas->id,
            'kategori_id' => $kategori->id,
            'judul' => 'Lampu mati',
            'deskripsi' => 'Lampu mati',
            'status' => 'Menunggu',
        ]);

        return [$user, $laporan];
    }
}
