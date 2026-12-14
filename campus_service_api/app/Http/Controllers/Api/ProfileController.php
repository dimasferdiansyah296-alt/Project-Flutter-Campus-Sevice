<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;
use OpenApi\Attributes as OA;

class ProfileController extends Controller
{
    /**
     * Tampilkan profil pengguna yang sedang login.
     */
    #[OA\Get(
        path: '/api/profile',
        operationId: 'profile-show',
        summary: 'Tampilkan profil',
        description: 'Mengembalikan data profil pengguna yang sedang login.',
        security: [['bearerAuth' => []]],
        tags: ['Profil'],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Data profil',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'user', type: 'object'),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
        ],
    )]
    public function show(Request $request)
    {
        return response()->json(['user' => $request->user()]);
    }

    /**
     * Perbarui profil (nama, email, nim, foto profil, kata sandi).
     */
    #[OA\Put(
        path: '/api/profile',
        operationId: 'profile-update-put',
        summary: 'Perbarui profil (PUT)',
        description: 'Memperbarui data profil pengguna aktif. Semua field bersifat opsional (sometimes). Mendukung unggah foto profil.',
        security: [['bearerAuth' => []]],
        tags: ['Profil'],
        requestBody: new OA\RequestBody(
            required: false,
            content: new OA\MediaType(
                mediaType: 'multipart/form-data',
                schema: new OA\Schema(
                    properties: [
                        new OA\Property(property: 'nama', type: 'string', maxLength: 100, example: 'Budi Santoso'),
                        new OA\Property(property: 'email', type: 'string', format: 'email', maxLength: 100, example: 'budi@example.com'),
                        new OA\Property(property: 'nim', type: 'string', maxLength: 20, nullable: true, example: '2021001234'),
                        new OA\Property(property: 'foto_profil', type: 'string', format: 'binary', nullable: true),
                        new OA\Property(property: 'password', type: 'string', format: 'password', minLength: 6, nullable: true),
                        new OA\Property(property: 'password_confirmation', type: 'string', format: 'password', nullable: true),
                    ],
                ),
            ),
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: 'Profil berhasil diperbarui',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'Profil berhasil diperbarui.'),
                        new OA\Property(property: 'user', type: 'object'),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 422, description: 'Validasi gagal'),
        ],
    )]
    #[OA\Post(
        path: '/api/profile',
        operationId: 'profile-update-post',
        summary: 'Perbarui profil (POST)',
        description: 'Alias POST untuk memperbarui profil pengguna aktif (sama seperti PUT). Berguna saat klien perlu mengirim multipart/form-data berisi file foto.',
        security: [['bearerAuth' => []]],
        tags: ['Profil'],
        requestBody: new OA\RequestBody(
            required: false,
            content: new OA\MediaType(
                mediaType: 'multipart/form-data',
                schema: new OA\Schema(
                    properties: [
                        new OA\Property(property: 'nama', type: 'string', maxLength: 100, example: 'Budi Santoso'),
                        new OA\Property(property: 'email', type: 'string', format: 'email', maxLength: 100, example: 'budi@example.com'),
                        new OA\Property(property: 'nim', type: 'string', maxLength: 20, nullable: true, example: '2021001234'),
                        new OA\Property(property: 'foto_profil', type: 'string', format: 'binary', nullable: true),
                        new OA\Property(property: 'password', type: 'string', format: 'password', minLength: 6, nullable: true),
                        new OA\Property(property: 'password_confirmation', type: 'string', format: 'password', nullable: true),
                    ],
                ),
            ),
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: 'Profil berhasil diperbarui',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'Profil berhasil diperbarui.'),
                        new OA\Property(property: 'user', type: 'object'),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 422, description: 'Validasi gagal'),
        ],
    )]
    public function update(Request $request)
    {
        $user = $request->user();

        $data = $request->validate([
            'nama' => ['sometimes', 'required', 'string', 'max:100'],
            'email' => ['sometimes', 'required', 'email', 'max:100', Rule::unique('users', 'email')->ignore($user->id)],
            'nim' => ['sometimes', 'nullable', 'string', 'max:20', Rule::unique('users', 'nim')->ignore($user->id)],
            'foto_profil' => ['sometimes', 'nullable', 'image', 'max:4096'],
            'password' => ['sometimes', 'nullable', 'string', 'min:6', 'confirmed'],
        ]);

        if ($request->hasFile('foto_profil')) {
            $data['foto_profil'] = $request->file('foto_profil')->store('foto_profil', 'public');
        }

        if (! empty($data['password'])) {
            $data['password'] = Hash::make($data['password']);
        } else {
            unset($data['password']);
        }

        $user->update($data);

        return response()->json([
            'message' => 'Profil berhasil diperbarui.',
            'user' => $user->fresh(),
        ]);
    }
}
