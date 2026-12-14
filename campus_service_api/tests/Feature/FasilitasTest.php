<?php

namespace Tests\Feature;

use App\Models\Fasilitas;
use App\Models\KategoriKerusakan;
use App\Models\Laporan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class FasilitasTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_biasa_bisa_melihat_daftar_fasilitas(): void
    {
        Fasilitas::create(['nama_fasilitas' => 'Lab Komputer', 'lokasi' => 'Gedung A']);
        Fasilitas::create(['nama_fasilitas' => 'Perpustakaan', 'lokasi' => 'Gedung B']);

        Sanctum::actingAs(User::factory()->create());

        $this->getJson('/api/fasilitas?all=1')
            ->assertStatus(200)
            ->assertJsonCount(2);
    }

    public function test_daftar_fasilitas_mendukung_pencarian(): void
    {
        Fasilitas::create(['nama_fasilitas' => 'Lab Komputer', 'lokasi' => 'Gedung A']);
        Fasilitas::create(['nama_fasilitas' => 'Perpustakaan', 'lokasi' => 'Gedung B']);

        Sanctum::actingAs(User::factory()->create());

        $this->getJson('/api/fasilitas?all=1&q=Lab')
            ->assertStatus(200)
            ->assertJsonCount(1)
            ->assertJsonPath('0.nama_fasilitas', 'Lab Komputer');
    }

    public function test_user_biasa_bisa_melihat_detail_fasilitas(): void
    {
        $fasilitas = Fasilitas::create(['nama_fasilitas' => 'Lab Komputer', 'lokasi' => 'Gedung A']);
        Sanctum::actingAs(User::factory()->create());

        $this->getJson('/api/fasilitas/'.$fasilitas->id)
            ->assertStatus(200)
            ->assertJsonPath('fasilitas.id', $fasilitas->id)
            ->assertJsonPath('fasilitas.nama_fasilitas', 'Lab Komputer');
    }

    public function test_admin_bisa_menambah_fasilitas(): void
    {
        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        $response = $this->postJson('/api/fasilitas', [
            'nama_fasilitas' => 'Gedung C',
            'lokasi' => 'Area Timur',
            'deskripsi' => 'Gedung baru',
        ]);

        $response->assertStatus(201)->assertJsonPath('fasilitas.nama_fasilitas', 'Gedung C');
        $this->assertDatabaseHas('fasilitas', ['nama_fasilitas' => 'Gedung C']);
    }

    public function test_user_biasa_tidak_bisa_menambah_fasilitas(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/fasilitas', [
            'nama_fasilitas' => 'Gedung C',
            'lokasi' => 'Area Timur',
        ])->assertStatus(403);

        $this->assertDatabaseMissing('fasilitas', ['nama_fasilitas' => 'Gedung C']);
    }

    public function test_admin_bisa_memperbarui_fasilitas(): void
    {
        $fasilitas = Fasilitas::create(['nama_fasilitas' => 'Lama', 'lokasi' => 'Lama']);
        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        $this->putJson('/api/fasilitas/'.$fasilitas->id, ['nama_fasilitas' => 'Baru'])
            ->assertStatus(200)
            ->assertJsonPath('fasilitas.nama_fasilitas', 'Baru');

        $this->assertDatabaseHas('fasilitas', ['id' => $fasilitas->id, 'nama_fasilitas' => 'Baru']);
    }

    public function test_admin_bisa_menghapus_fasilitas(): void
    {
        $fasilitas = Fasilitas::create(['nama_fasilitas' => 'Hapus', 'lokasi' => 'X']);
        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        $this->deleteJson('/api/fasilitas/'.$fasilitas->id)->assertStatus(200);

        $this->assertDatabaseMissing('fasilitas', ['id' => $fasilitas->id]);
    }

    public function test_hapus_fasilitas_gagal_jika_sudah_dipakai_laporan(): void
    {
        $fasilitas = Fasilitas::create(['nama_fasilitas' => 'Dipakai', 'lokasi' => 'X']);
        $kategori = KategoriKerusakan::create(['nama_kategori' => 'Umum']);
        $user = User::factory()->create();

        Laporan::create([
            'user_id' => $user->id,
            'fasilitas_id' => $fasilitas->id,
            'kategori_id' => $kategori->id,
            'judul' => 'Laporan',
            'deskripsi' => 'Deskripsi',
            'status' => 'Menunggu',
        ]);

        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        $this->deleteJson('/api/fasilitas/'.$fasilitas->id)->assertStatus(422);

        $this->assertDatabaseHas('fasilitas', ['id' => $fasilitas->id]);
    }
}
