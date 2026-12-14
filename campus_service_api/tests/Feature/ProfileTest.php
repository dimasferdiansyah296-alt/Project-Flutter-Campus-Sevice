<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ProfileTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_bisa_melihat_profil(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->getJson('/api/profile')
            ->assertStatus(200)
            ->assertJsonPath('user.id', $user->id)
            ->assertJsonPath('user.email', $user->email);
    }

    public function test_user_bisa_update_data_profil(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $response = $this->putJson('/api/profile', [
            'nama' => 'Nama Baru',
            'email' => 'emailbaru@example.com',
            'nim' => '9999999999',
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('user.nama', 'Nama Baru')
            ->assertJsonPath('user.email', 'emailbaru@example.com');

        $this->assertDatabaseHas('users', [
            'id' => $user->id,
            'nama' => 'Nama Baru',
            'email' => 'emailbaru@example.com',
            'nim' => '9999999999',
        ]);
    }

    public function test_user_bisa_mengunggah_foto_profil(): void
    {
        Storage::fake('public');
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $response = $this->post('/api/profile', [
            'foto_profil' => UploadedFile::fake()->image('profil.jpg'),
        ]);

        $response->assertStatus(200);

        $user->refresh();
        $this->assertNotNull($user->foto_profil);
        Storage::disk('public')->assertExists($user->foto_profil);
    }

    public function test_user_bisa_memperbarui_kata_sandi(): void
    {
        $user = User::factory()->create(['password' => 'passwordlama']);
        Sanctum::actingAs($user);

        $response = $this->putJson('/api/profile', [
            'password' => 'passwordbaru',
            'password_confirmation' => 'passwordbaru',
        ]);

        $response->assertStatus(200);
        $this->assertTrue(Hash::check('passwordbaru', $user->fresh()->password));
    }

    public function test_update_profil_gagal_karena_email_duplikat(): void
    {
        User::factory()->create(['email' => 'sudah@example.com']);
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $response = $this->putJson('/api/profile', ['email' => 'sudah@example.com']);

        $response->assertStatus(422)->assertJsonValidationErrors(['email']);
    }
}
