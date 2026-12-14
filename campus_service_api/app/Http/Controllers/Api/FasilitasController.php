<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Fasilitas;
use Illuminate\Http\Request;
use OpenApi\Attributes as OA;

class FasilitasController extends Controller
{
    /**
     * Daftar fasilitas (dapat diakses semua pengguna terautentikasi).
     */
    #[OA\Get(
        path: '/api/fasilitas',
        operationId: 'fasilitas-index',
        summary: 'Daftar fasilitas',
        description: 'Mengembalikan daftar fasilitas. Secara default berpaginasi (10 per halaman); set parameter all=true untuk mengambil seluruh data.',
        security: [['bearerAuth' => []]],
        tags: ['Fasilitas'],
        parameters: [
            new OA\QueryParameter(name: 'q', description: 'Pencarian berdasarkan nama fasilitas atau lokasi', required: false, schema: new OA\Schema(type: 'string')),
            new OA\QueryParameter(name: 'all', description: 'Bila true, kembalikan seluruh data tanpa paginasi', required: false, schema: new OA\Schema(type: 'boolean')),
            new OA\QueryParameter(name: 'page', description: 'Nomor halaman untuk paginasi', required: false, schema: new OA\Schema(type: 'integer')),
        ],
        responses: [
            new OA\Response(response: 200, description: 'Daftar fasilitas'),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
        ],
    )]
    public function index(Request $request)
    {
        $query = Fasilitas::query();

        if ($q = $request->query('q')) {
            $query->where(function ($sub) use ($q) {
                $sub->where('nama_fasilitas', 'like', "%{$q}%")
                    ->orWhere('lokasi', 'like', "%{$q}%");
            });
        }

        $data = $request->boolean('all')
            ? $query->orderBy('nama_fasilitas')->get()
            : $query->withCount('laporan')->orderBy('nama_fasilitas')->paginate(10);

        return response()->json($data);
    }

    /**
     * Tambah fasilitas baru (admin).
     */
    #[OA\Post(
        path: '/api/fasilitas',
        operationId: 'fasilitas-store',
        summary: 'Tambah fasilitas',
        description: 'Menambahkan fasilitas baru. Hanya dapat diakses oleh admin.',
        security: [['bearerAuth' => []]],
        tags: ['Fasilitas'],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                required: ['nama_fasilitas', 'lokasi'],
                properties: [
                    new OA\Property(property: 'nama_fasilitas', type: 'string', maxLength: 150, example: 'Gedung A - Lab Komputer'),
                    new OA\Property(property: 'lokasi', type: 'string', maxLength: 150, example: 'Lantai 2, Sayap Barat'),
                    new OA\Property(property: 'deskripsi', type: 'string', nullable: true),
                ],
            ),
        ),
        responses: [
            new OA\Response(
                response: 201,
                description: 'Fasilitas berhasil ditambahkan',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'Fasilitas berhasil ditambahkan.'),
                        new OA\Property(property: 'fasilitas', type: 'object'),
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
            'nama_fasilitas' => ['required', 'string', 'max:150'],
            'lokasi' => ['required', 'string', 'max:150'],
            'deskripsi' => ['nullable', 'string'],
        ]);

        $fasilitas = Fasilitas::create($data);

        return response()->json([
            'message' => 'Fasilitas berhasil ditambahkan.',
            'fasilitas' => $fasilitas,
        ], 201);
    }

    /**
     * Detail fasilitas.
     */
    #[OA\Get(
        path: '/api/fasilitas/{fasilitas}',
        operationId: 'fasilitas-show',
        summary: 'Detail fasilitas',
        description: 'Mengembalikan detail satu fasilitas beserta jumlah laporan terkait.',
        security: [['bearerAuth' => []]],
        tags: ['Fasilitas'],
        parameters: [
            new OA\PathParameter(name: 'fasilitas', description: 'ID fasilitas', required: true, schema: new OA\Schema(type: 'integer')),
        ],
        responses: [
            new OA\Response(response: 200, description: 'Detail fasilitas'),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 404, description: 'Fasilitas tidak ditemukan'),
        ],
    )]
    public function show(Fasilitas $fasilitas)
    {
        return response()->json([
            'fasilitas' => $fasilitas->loadCount('laporan'),
        ]);
    }

    /**
     * Perbarui fasilitas (admin).
     */
    #[OA\Put(
        path: '/api/fasilitas/{fasilitas}',
        operationId: 'fasilitas-update',
        summary: 'Perbarui fasilitas',
        description: 'Memperbarui data fasilitas. Semua field opsional (sometimes). Hanya admin.',
        security: [['bearerAuth' => []]],
        tags: ['Fasilitas'],
        parameters: [
            new OA\PathParameter(name: 'fasilitas', description: 'ID fasilitas', required: true, schema: new OA\Schema(type: 'integer')),
        ],
        requestBody: new OA\RequestBody(
            required: false,
            content: new OA\JsonContent(
                properties: [
                    new OA\Property(property: 'nama_fasilitas', type: 'string', maxLength: 150),
                    new OA\Property(property: 'lokasi', type: 'string', maxLength: 150),
                    new OA\Property(property: 'deskripsi', type: 'string', nullable: true),
                ],
            ),
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: 'Fasilitas berhasil diperbarui',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'Fasilitas berhasil diperbarui.'),
                        new OA\Property(property: 'fasilitas', type: 'object'),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 403, description: 'Akses khusus admin'),
            new OA\Response(response: 404, description: 'Fasilitas tidak ditemukan'),
            new OA\Response(response: 422, description: 'Validasi gagal'),
        ],
    )]
    public function update(Request $request, Fasilitas $fasilitas)
    {
        $data = $request->validate([
            'nama_fasilitas' => ['sometimes', 'required', 'string', 'max:150'],
            'lokasi' => ['sometimes', 'required', 'string', 'max:150'],
            'deskripsi' => ['sometimes', 'nullable', 'string'],
        ]);

        $fasilitas->update($data);

        return response()->json([
            'message' => 'Fasilitas berhasil diperbarui.',
            'fasilitas' => $fasilitas,
        ]);
    }

    /**
     * Hapus fasilitas (admin).
     */
    #[OA\Delete(
        path: '/api/fasilitas/{fasilitas}',
        operationId: 'fasilitas-destroy',
        summary: 'Hapus fasilitas',
        description: 'Menghapus fasilitas. Gagal (422) bila fasilitas sudah dipakai pada laporan. Hanya admin.',
        security: [['bearerAuth' => []]],
        tags: ['Fasilitas'],
        parameters: [
            new OA\PathParameter(name: 'fasilitas', description: 'ID fasilitas', required: true, schema: new OA\Schema(type: 'integer')),
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Fasilitas berhasil dihapus',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'Fasilitas berhasil dihapus.'),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 403, description: 'Akses khusus admin'),
            new OA\Response(response: 404, description: 'Fasilitas tidak ditemukan'),
            new OA\Response(response: 422, description: 'Fasilitas masih digunakan pada laporan'),
        ],
    )]
    public function destroy(Fasilitas $fasilitas)
    {
        if ($fasilitas->laporan()->exists()) {
            return response()->json([
                'message' => 'Fasilitas tidak dapat dihapus karena sudah digunakan pada laporan.',
            ], 422);
        }

        $fasilitas->delete();

        return response()->json(['message' => 'Fasilitas berhasil dihapus.']);
    }
}
