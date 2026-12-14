<?php

namespace Tests\Feature;

use App\Models\Fasilitas;
use App\Models\KategoriKerusakan;
use App\Models\Laporan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class LaporanTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_biasa_hanya_melihat_laporan_miliknya(): void
    {
        $fasilitas = $this->fasilitas();
        $kategori = $this->kategori();
        $user = User::factory()->create();
        $lain = User::factory()->create();

        $this->buatLaporan($user, $fasilitas, $kategori);
        $this->buatLaporan($user, $fasilitas, $kategori);
        $this->buatLaporan($lain, $fasilitas, $kategori);

        Sanctum::actingAs($user);

        $this->getJson('/api/laporan')
            ->assertStatus(200)
            ->assertJsonPath('total', 2)
            ->assertJsonCount(2, 'data');
    }

    public function test_admin_melihat_semua_laporan(): void
    {
        $fasilitas = $this->fasilitas();
        $kategori = $this->kategori();
        $user = User::factory()->create();
        $admin = User::factory()->create(['role' => 'admin']);

        $this->buatLaporan($user, $fasilitas, $kategori);
        $this->buatLaporan($user, $fasilitas, $kategori);

        Sanctum::actingAs($admin);

        $this->getJson('/api/laporan')
            ->assertStatus(200)
            ->assertJsonPath('total', 2);
    }

    public function test_daftar_laporan_dapat_difilter(): void
    {
        $fasilitasLab = $this->fasilitas('Lab');
        $fasilitasPerpus = $this->fasilitas('Perpus');
        $kategoriElektrikal = $this->kategori('Elektrikal');
        $kategoriSipil = $this->kategori('Sipil');
        $user = User::factory()->create();

        $this->buatLaporan($user, $fasilitasLab, $kategoriElektrikal, [
            'judul' => 'Lampu mati ruang 201',
            'status' => 'Menunggu',
        ]);
        $this->buatLaporan($user, $fasilitasPerpus, $kategoriSipil, [
            'judul' => 'AC bocor ruang 305',
            'status' => 'Diproses',
        ]);

        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        $this->getJson('/api/laporan?q=Lampu')->assertJsonPath('total', 1);
        $this->getJson('/api/laporan?status=Menunggu')->assertJsonPath('total', 1);
        $this->getJson('/api/laporan?kategori_id='.$kategoriElektrikal->id)->assertJsonPath('total', 1);
        $this->getJson('/api/laporan?fasilitas_id='.$fasilitasPerpus->id)->assertJsonPath('total', 1);
    }

    public function test_user_bisa_membuat_laporan_dengan_banyak_foto(): void
    {
        Storage::fake('public');
        $fasilitas = $this->fasilitas();
        $kategori = $this->kategori();
        $user = User::factory()->create();

        Sanctum::actingAs($user);

        $response = $this->post('/api/laporan', [
            'judul' => 'Lampu mati',
            'deskripsi' => 'Lampu ruang 201 mati',
            'fasilitas_id' => $fasilitas->id,
            'kategori_id' => $kategori->id,
            'foto' => [
                UploadedFile::fake()->image('a.jpg'),
                UploadedFile::fake()->image('b.jpg'),
            ],
        ]);

        $response->assertStatus(201)
            ->assertJsonPath('laporan.status', 'Menunggu')
            ->assertJsonPath('laporan.judul', 'Lampu mati');

        $laporan = Laporan::firstOrFail();
        $this->assertEquals($user->id, $laporan->user_id);
        $this->assertCount(2, $laporan->foto);
        $this->assertEquals(1, $laporan->riwayatStatus()->count());
        Storage::disk('public')->assertExists($laporan->foto->first()->path_foto);
    }

    public function test_membuat_laporan_gagal_karena_validasi(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/laporan', [])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['judul', 'deskripsi', 'fasilitas_id', 'kategori_id']);
    }

    public function test_pemilik_dan_admin_bisa_melihat_detail_laporan(): void
    {
        $fasilitas = $this->fasilitas();
        $kategori = $this->kategori();
        $user = User::factory()->create();
        $laporan = $this->buatLaporan($user, $fasilitas, $kategori);

        Sanctum::actingAs($user);
        $this->getJson('/api/laporan/'.$laporan->id)
            ->assertStatus(200)
            ->assertJsonPath('laporan.id', $laporan->id);

        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));
        $this->getJson('/api/laporan/'.$laporan->id)->assertStatus(200);
    }

    public function test_user_lain_tidak_bisa_melihat_detail_laporan(): void
    {
        $fasilitas = $this->fasilitas();
        $kategori = $this->kategori();
        $user = User::factory()->create();
        $laporan = $this->buatLaporan($user, $fasilitas, $kategori);

        Sanctum::actingAs(User::factory()->create());

        $this->getJson('/api/laporan/'.$laporan->id)->assertStatus(403);
    }

    public function test_pemilik_bisa_memperbarui_laporan_saat_menunggu(): void
    {
        $fasilitas = $this->fasilitas();
        $kategori = $this->kategori();
        $user = User::factory()->create();
        $laporan = $this->buatLaporan($user, $fasilitas, $kategori);

        Sanctum::actingAs($user);

        $this->putJson('/api/laporan/'.$laporan->id, ['judul' => 'Judul Baru'])
            ->assertStatus(200)
            ->assertJsonPath('laporan.judul', 'Judul Baru');

        $this->assertDatabaseHas('laporan', ['id' => $laporan->id, 'judul' => 'Judul Baru']);
    }

    public function test_pemilik_bisa_menambah_dan_menghapus_foto_saat_update(): void
    {
        Storage::fake('public');
        $fasilitas = $this->fasilitas();
        $kategori = $this->kategori();
        $user = User::factory()->create();
        $laporan = $this->buatLaporan($user, $fasilitas, $kategori);
        $fotoLama = $laporan->foto()->create(['path_foto' => 'foto_laporan/lama.jpg']);

        Sanctum::actingAs($user);

        $this->put('/api/laporan/'.$laporan->id, [
            'hapus_foto' => [$fotoLama->id],
            'foto' => [UploadedFile::fake()->image('baru.jpg')],
        ])->assertStatus(200);

        $this->assertDatabaseMissing('foto_laporan', ['id' => $fotoLama->id]);
        $this->assertEquals(1, $laporan->fresh()->foto()->count());
    }

    public function test_memperbarui_laporan_gagal_jika_bukan_pemilik(): void
    {
        $fasilitas = $this->fasilitas();
        $kategori = $this->kategori();
        $user = User::factory()->create();
        $laporan = $this->buatLaporan($user, $fasilitas, $kategori);

        Sanctum::actingAs(User::factory()->create());

        $this->putJson('/api/laporan/'.$laporan->id, ['judul' => 'X'])->assertStatus(403);
    }

    public function test_memperbarui_laporan_gagal_jika_status_bukan_menunggu(): void
    {
        $fasilitas = $this->fasilitas();
        $kategori = $this->kategori();
        $user = User::factory()->create();
        $laporan = $this->buatLaporan($user, $fasilitas, $kategori, ['status' => 'Diproses']);

        Sanctum::actingAs($user);

        $this->putJson('/api/laporan/'.$laporan->id, ['judul' => 'X'])->assertStatus(422);
    }

    public function test_pemilik_bisa_menghapus_laporan_saat_menunggu(): void
    {
        $fasilitas = $this->fasilitas();
        $kategori = $this->kategori();
        $user = User::factory()->create();
        $laporan = $this->buatLaporan($user, $fasilitas, $kategori);

        Sanctum::actingAs($user);

        $this->deleteJson('/api/laporan/'.$laporan->id)->assertStatus(200);

        $this->assertDatabaseMissing('laporan', ['id' => $laporan->id]);
    }

    public function test_menghapus_laporan_gagal_jika_bukan_pemilik(): void
    {
        $fasilitas = $this->fasilitas();
        $kategori = $this->kategori();
        $user = User::factory()->create();
        $laporan = $this->buatLaporan($user, $fasilitas, $kategori);

        Sanctum::actingAs(User::factory()->create());

        $this->deleteJson('/api/laporan/'.$laporan->id)->assertStatus(403);
    }

    public function test_menghapus_laporan_gagal_jika_status_bukan_menunggu(): void
    {
        $fasilitas = $this->fasilitas();
        $kategori = $this->kategori();
        $user = User::factory()->create();
        $laporan = $this->buatLaporan($user, $fasilitas, $kategori, ['status' => 'Selesai']);

        Sanctum::actingAs($user);

        $this->deleteJson('/api/laporan/'.$laporan->id)->assertStatus(422);
    }

    private function fasilitas(string $nama = 'Lab Komputer'): Fasilitas
    {
        return Fasilitas::create(['nama_fasilitas' => $nama, 'lokasi' => 'Gedung A']);
    }

    private function kategori(string $nama = 'Elektrikal'): KategoriKerusakan
    {
        return KategoriKerusakan::create(['nama_kategori' => $nama]);
    }

    private function buatLaporan(User $user, Fasilitas $fasilitas, KategoriKerusakan $kategori, array $overrides = []): Laporan
    {
        return Laporan::create(array_merge([
            'user_id' => $user->id,
            'fasilitas_id' => $fasilitas->id,
            'kategori_id' => $kategori->id,
            'judul' => 'Laporan uji',
            'deskripsi' => 'Deskripsi uji',
            'status' => 'Menunggu',
        ], $overrides));
    }
}
