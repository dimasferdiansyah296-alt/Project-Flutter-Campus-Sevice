<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_bisa_mendaftar_dan_mendapat_token(): void
    {
        $response = $this->postJson('/api/register', [
            'nama' => 'Budi Santoso',
            'nim' => '2021001234',
            'email' => 'budi@example.com',
            'password' => 'rahasia123',
            'password_confirmation' => 'rahasia123',
        ]);

        $response->assertStatus(201)
            ->assertJsonStructure(['message', 'user' => ['id', 'nama', 'nim', 'email', 'role'], 'token'])
            ->assertJsonPath('user.role', 'user');

        $this->assertNotEmpty($response->json('token'));
        $this->assertDatabaseHas('users', [
            'email' => 'budi@example.com',
            'nim' => '2021001234',
            'role' => 'user',
        ]);
    }

    public function test_register_gagal_karena_email_dan_nim_duplikat(): void
    {
        User::factory()->create(['email' => 'budi@example.com', 'nim' => '2021001234']);

        $response = $this->postJson('/api/register', [
            'nama' => 'Budi Lain',
            'nim' => '2021001234',
            'email' => 'budi@example.com',
            'password' => 'rahasia123',
            'password_confirmation' => 'rahasia123',
        ]);

        $response->assertStatus(422)
            ->assertJsonValidationErrors(['email', 'nim']);
    }

    public function test_register_gagal_karena_password_tidak_dikonfirmasi(): void
    {
        $response = $this->postJson('/api/register', [
            'nama' => 'Budi Santoso',
            'nim' => '2021009999',
            'email' => 'budi2@example.com',
            'password' => 'rahasia123',
            'password_confirmation' => 'berbeda123',
        ]);

        $response->assertStatus(422)->assertJsonValidationErrors(['password']);
    }

    public function test_user_bisa_login_dan_mendapat_token(): void
    {
        User::factory()->create(['email' => 'budi@example.com', 'password' => 'rahasia123']);

        $response = $this->postJson('/api/login', [
            'email' => 'budi@example.com',
            'password' => 'rahasia123',
        ]);

        $response->assertStatus(200)
            ->assertJsonStructure(['message', 'user' => ['id', 'email'], 'token']);

        $this->assertNotEmpty($response->json('token'));
    }

    public function test_login_gagal_dengan_kata_sandi_salah(): void
    {
        User::factory()->create(['email' => 'budi@example.com', 'password' => 'rahasia123']);

        $response = $this->postJson('/api/login', [
            'email' => 'budi@example.com',
            'password' => 'salah',
        ]);

        $response->assertStatus(422)->assertJsonValidationErrors(['email']);
    }

    public function test_logout_menghapus_token_aktif(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;

        $this->assertDatabaseCount('personal_access_tokens', 1);

        $response = $this->withHeader('Authorization', 'Bearer '.$token)
            ->postJson('/api/logout');

        $response->assertStatus(200)->assertJsonPath('message', 'Berhasil keluar.');
        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_me_mengembalikan_user_yang_sedang_login(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->getJson('/api/me')
            ->assertStatus(200)
            ->assertJsonPath('user.id', $user->id)
            ->assertJsonPath('user.email', $user->email);
    }

    public function test_endpoint_terproteksi_tanpa_token_mengembalikan_401(): void
    {
        $this->getJson('/api/me')->assertStatus(401);
    }
}
