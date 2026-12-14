<?php

namespace Tests\Feature;

use App\Models\Fasilitas;
use App\Models\KategoriKerusakan;
use App\Models\Laporan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class KategoriTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_biasa_bisa_melihat_daftar_kategori(): void
    {
        KategoriKerusakan::create(['nama_kategori' => 'Elektrikal']);
        KategoriKerusakan::create(['nama_kategori' => 'Sipil']);

        Sanctum::actingAs(User::factory()->create());

        $this->getJson('/api/kategori?all=1')
            ->assertStatus(200)
            ->assertJsonCount(2);
    }

    public function test_user_biasa_bisa_melihat_detail_kategori(): void
    {
        $kategori = KategoriKerusakan::create(['nama_kategori' => 'Elektrikal']);
        Sanctum::actingAs(User::factory()->create());

        $this->getJson('/api/kategori/'.$kategori->id)
            ->assertStatus(200)
            ->assertJsonPath('kategori.id', $kategori->id)
            ->assertJsonPath('kategori.nama_kategori', 'Elektrikal');
    }

    public function test_admin_bisa_menambah_kategori(): void
    {
        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        $response = $this->postJson('/api/kategori', [
            'nama_kategori' => 'Plumbing',
            'deskripsi' => 'Kerusakan air',
        ]);

        $response->assertStatus(201)->assertJsonPath('kategori.nama_kategori', 'Plumbing');
        $this->assertDatabaseHas('kategori_kerusakan', ['nama_kategori' => 'Plumbing']);
    }

    public function test_user_biasa_tidak_bisa_menambah_kategori(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/kategori', ['nama_kategori' => 'Plumbing'])
            ->assertStatus(403);

        $this->assertDatabaseMissing('kategori_kerusakan', ['nama_kategori' => 'Plumbing']);
    }

    public function test_admin_bisa_memperbarui_kategori(): void
    {
        $kategori = KategoriKerusakan::create(['nama_kategori' => 'Lama']);
        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        $this->putJson('/api/kategori/'.$kategori->id, ['nama_kategori' => 'Baru'])
            ->assertStatus(200)
            ->assertJsonPath('kategori.nama_kategori', 'Baru');

        $this->assertDatabaseHas('kategori_kerusakan', ['id' => $kategori->id, 'nama_kategori' => 'Baru']);
    }

    public function test_admin_bisa_menghapus_kategori(): void
    {
        $kategori = KategoriKerusakan::create(['nama_kategori' => 'Hapus']);
        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        $this->deleteJson('/api/kategori/'.$kategori->id)->assertStatus(200);

        $this->assertDatabaseMissing('kategori_kerusakan', ['id' => $kategori->id]);
    }

    public function test_hapus_kategori_gagal_jika_sudah_dipakai_laporan(): void
    {
        $kategori = KategoriKerusakan::create(['nama_kategori' => 'Dipakai']);
        $fasilitas = Fasilitas::create(['nama_fasilitas' => 'Lab', 'lokasi' => 'A']);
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

        $this->deleteJson('/api/kategori/'.$kategori->id)->assertStatus(422);

        $this->assertDatabaseHas('kategori_kerusakan', ['id' => $kategori->id]);
    }
}
