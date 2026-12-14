<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\KategoriKerusakan;
use Illuminate\Http\Request;
use OpenApi\Attributes as OA;

class KategoriKerusakanController extends Controller
{
    /**
     * Daftar kategori kerusakan.
     */
    #[OA\Get(
        path: '/api/kategori',
        operationId: 'kategori-index',
        summary: 'Daftar kategori',
        description: 'Mengembalikan daftar kategori kerusakan. Secara default berpaginasi (10 per halaman); set parameter all=true untuk mengambil seluruh data.',
        security: [['bearerAuth' => []]],
        tags: ['Kategori'],
        parameters: [
            new OA\QueryParameter(name: 'q', description: 'Pencarian berdasarkan nama kategori', required: false, schema: new OA\Schema(type: 'string')),
            new OA\QueryParameter(name: 'all', description: 'Bila true, kembalikan seluruh data tanpa paginasi', required: false, schema: new OA\Schema(type: 'boolean')),
            new OA\QueryParameter(name: 'page', description: 'Nomor halaman untuk paginasi', required: false, schema: new OA\Schema(type: 'integer')),
        ],
        responses: [
            new OA\Response(response: 200, description: 'Daftar kategori'),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
        ],
    )]
    public function index(Request $request)
    {
        $query = KategoriKerusakan::query();

        if ($q = $request->query('q')) {
            $query->where('nama_kategori', 'like', "%{$q}%");
        }

        $data = $request->boolean('all')
            ? $query->orderBy('nama_kategori')->get()
            : $query->withCount('laporan')->orderBy('nama_kategori')->paginate(10);

        return response()->json($data);
    }

    /**
     * Tambah kategori (admin).
     */
    #[OA\Post(
        path: '/api/kategori',
        operationId: 'kategori-store',
        summary: 'Tambah kategori',
        description: 'Menambahkan kategori kerusakan baru. Hanya dapat diakses oleh admin.',
        security: [['bearerAuth' => []]],
        tags: ['Kategori'],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                required: ['nama_kategori'],
                properties: [
                    new OA\Property(property: 'nama_kategori', type: 'string', maxLength: 100, example: 'Kerusakan Elektrikal'),
                    new OA\Property(property: 'deskripsi', type: 'string', nullable: true),
                ],
            ),
        ),
        responses: [
            new OA\Response(
                response: 201,
                description: 'Kategori berhasil ditambahkan',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'Kategori berhasil ditambahkan.'),
                        new OA\Property(property: 'kategori', type: 'object'),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 403, description: 'Akses khusus admin'),
            new OA\Response(response: 422, description: 'Validasi gagal'),
        ],
    )]
    public function store(Request $request)
    {
        $data = $request->validate([
            'nama_kategori' => ['required', 'string', 'max:100'],
            'deskripsi' => ['nullable', 'string'],
        ]);

        $kategori = KategoriKerusakan::create($data);

        return response()->json([
            'message' => 'Kategori berhasil ditambahkan.',
            'kategori' => $kategori,
        ], 201);
    }

    /**
     * Detail kategori.
     */
    #[OA\Get(
        path: '/api/kategori/{kategori}',
        operationId: 'kategori-show',
        summary: 'Detail kategori',
        description: 'Mengembalikan detail satu kategori beserta jumlah laporan terkait.',
        security: [['bearerAuth' => []]],
        tags: ['Kategori'],
        parameters: [
            new OA\PathParameter(name: 'kategori', description: 'ID kategori', required: true, schema: new OA\Schema(type: 'integer')),
        ],
        responses: [
            new OA\Response(response: 200, description: 'Detail kategori'),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 404, description: 'Kategori tidak ditemukan'),
        ],
    )]
    public function show(KategoriKerusakan $kategori)
    {
        return response()->json([
            'kategori' => $kategori->loadCount('laporan'),
        ]);
    }

    /**
     * Perbarui kategori (admin).
     */
    #[OA\Put(
        path: '/api/kategori/{kategori}',
        operationId: 'kategori-update',
        summary: 'Perbarui kategori',
        description: 'Memperbarui data kategori. Semua field opsional (sometimes). Hanya admin.',
        security: [['bearerAuth' => []]],
        tags: ['Kategori'],
        parameters: [
            new OA\PathParameter(name: 'kategori', description: 'ID kategori', required: true, schema: new OA\Schema(type: 'integer')),
        ],
        requestBody: new OA\RequestBody(
            required: false,
            content: new OA\JsonContent(
                properties: [
                    new OA\Property(property: 'nama_kategori', type: 'string', maxLength: 100),
                    new OA\Property(property: 'deskripsi', type: 'string', nullable: true),
                ],
            ),
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: 'Kategori berhasil diperbarui',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'Kategori berhasil diperbarui.'),
                        new OA\Property(property: 'kategori', type: 'object'),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 403, description: 'Akses khusus admin'),
            new OA\Response(response: 404, description: 'Kategori tidak ditemukan'),
            new OA\Response(response: 422, description: 'Validasi gagal'),
        ],
    )]
    public function update(Request $request, KategoriKerusakan $kategori)
    {
        $data = $request->validate([
            'nama_kategori' => ['sometimes', 'required', 'string', 'max:100'],
            'deskripsi' => ['sometimes', 'nullable', 'string'],
        ]);

        $kategori->update($data);

        return response()->json([
            'message' => 'Kategori berhasil diperbarui.',
            'kategori' => $kategori,
        ]);
    }

    /**
     * Hapus kategori (admin).
     */
    #[OA\Delete(
        path: '/api/kategori/{kategori}',
        operationId: 'kategori-destroy',
        summary: 'Hapus kategori',
        description: 'Menghapus kategori. Gagal (422) bila kategori sudah dipakai pada laporan. Hanya admin.',
        security: [['bearerAuth' => []]],
        tags: ['Kategori'],
        parameters: [
            new OA\PathParameter(name: 'kategori', description: 'ID kategori', required: true, schema: new OA\Schema(type: 'integer')),
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Kategori berhasil dihapus',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'Kategori berhasil dihapus.'),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 403, description: 'Akses khusus admin'),
            new OA\Response(response: 404, description: 'Kategori tidak ditemukan'),
            new OA\Response(response: 422, description: 'Kategori masih digunakan pada laporan'),
        ],
    )]
    public function destroy(KategoriKerusakan $kategori)
    {
        if ($kategori->laporan()->exists()) {
            return response()->json([
                'message' => 'Kategori tidak dapat dihapus karena sudah digunakan pada laporan.',
            ], 422);
        }

        $kategori->delete();

        return response()->json(['message' => 'Kategori berhasil dihapus.']);
    }
}
