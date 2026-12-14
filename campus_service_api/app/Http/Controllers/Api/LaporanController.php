<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Laporan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use OpenApi\Attributes as OA;

class LaporanController extends Controller
{
    /**
     * Daftar laporan dengan pencarian dan filter.
     * User hanya melihat laporannya sendiri, admin melihat seluruh laporan.
     */
    #[OA\Get(
        path: '/api/laporan',
        operationId: 'laporan-index',
        summary: 'Daftar laporan',
        description: 'Mengembalikan daftar laporan berpaginasi. User biasa hanya melihat laporannya sendiri, admin melihat seluruh laporan. Mendukung pencarian dan filter status/kategori/fasilitas.',
        security: [['bearerAuth' => []]],
        tags: ['Laporan'],
        parameters: [
            new OA\QueryParameter(name: 'q', description: 'Pencarian pada judul atau deskripsi', required: false, schema: new OA\Schema(type: 'string')),
            new OA\QueryParameter(name: 'status', description: 'Filter status laporan', required: false, schema: new OA\Schema(type: 'string', enum: ['Menunggu', 'Diverifikasi', 'Diproses', 'Selesai', 'Ditolak'])),
            new OA\QueryParameter(name: 'kategori_id', description: 'Filter berdasarkan ID kategori', required: false, schema: new OA\Schema(type: 'integer')),
            new OA\QueryParameter(name: 'fasilitas_id', description: 'Filter berdasarkan ID fasilitas', required: false, schema: new OA\Schema(type: 'integer')),
            new OA\QueryParameter(name: 'per_page', description: 'Jumlah item per halaman (1-50, default 10)', required: false, schema: new OA\Schema(type: 'integer', default: 10)),
            new OA\QueryParameter(name: 'page', description: 'Nomor halaman', required: false, schema: new OA\Schema(type: 'integer')),
        ],
        responses: [
            new OA\Response(response: 200, description: 'Daftar laporan'),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
        ],
    )]
    public function index(Request $request)
    {
        $user = $request->user();

        $query = Laporan::query()->with(['fasilitas', 'kategori', 'user', 'foto']);

        if (! $user->isAdmin()) {
            $query->where('user_id', $user->id);
        }

        if ($q = $request->query('q')) {
            $query->where(function ($sub) use ($q) {
                $sub->where('judul', 'like', "%{$q}%")
                    ->orWhere('deskripsi', 'like', "%{$q}%");
            });
        }

        if ($status = $request->query('status')) {
            $query->where('status', $status);
        }

        if ($kategoriId = $request->query('kategori_id')) {
            $query->where('kategori_id', $kategoriId);
        }

        if ($fasilitasId = $request->query('fasilitas_id')) {
            $query->where('fasilitas_id', $fasilitasId);
        }

        $perPage = (int) $request->query('per_page', 10);
        $perPage = max(1, min($perPage, 50));

        $data = $query->latest()->paginate($perPage)->withQueryString();

        return response()->json($data);
    }

    /**
     * Buat laporan kerusakan beserta foto.
     */
    #[OA\Post(
        path: '/api/laporan',
        operationId: 'laporan-store',
        summary: 'Buat laporan',
        description: 'Membuat laporan kerusakan baru. Status awal selalu "Menunggu". Dapat menyertakan satu atau beberapa foto (foto[]).',
        security: [['bearerAuth' => []]],
        tags: ['Laporan'],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\MediaType(
                mediaType: 'multipart/form-data',
                schema: new OA\Schema(
                    required: ['judul', 'deskripsi', 'fasilitas_id', 'kategori_id'],
                    properties: [
                        new OA\Property(property: 'judul', type: 'string', maxLength: 150, example: 'Lampu ruang kelas mati'),
                        new OA\Property(property: 'deskripsi', type: 'string', example: 'Lampu di ruang 201 mati sejak pagi.'),
                        new OA\Property(property: 'fasilitas_id', type: 'integer', example: 1),
                        new OA\Property(property: 'kategori_id', type: 'integer', example: 2),
                        new OA\Property(
                            property: 'foto',
                            description: 'Berkas foto (boleh lebih dari satu, dikirim sebagai foto[])',
                            type: 'array',
                            items: new OA\Items(type: 'string', format: 'binary'),
                            nullable: true,
                        ),
                    ],
                ),
            ),
        ),
        responses: [
            new OA\Response(
                response: 201,
                description: 'Laporan berhasil dibuat',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'Laporan berhasil dibuat.'),
                        new OA\Property(property: 'laporan', type: 'object'),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 422, description: 'Validasi gagal'),
        ],
    )]
    public function store(Request $request)
    {
        $data = $request->validate([
            'judul' => ['required', 'string', 'max:150'],
            'deskripsi' => ['required', 'string'],
            'fasilitas_id' => ['required', 'exists:fasilitas,id'],
            'kategori_id' => ['required', 'exists:kategori_kerusakan,id'],
            'foto' => ['nullable'],
            'foto.*' => ['image', 'max:4096'],
        ]);

        $laporan = $request->user()->laporan()->create([
            'fasilitas_id' => $data['fasilitas_id'],
            'kategori_id' => $data['kategori_id'],
            'judul' => $data['judul'],
            'deskripsi' => $data['deskripsi'],
            'status' => 'Menunggu',
        ]);

        $this->simpanFoto($laporan, $request);

        $laporan->riwayatStatus()->create([
            'status' => 'Menunggu',
            'keterangan' => 'Laporan dibuat oleh pelapor.',
        ]);

        return response()->json([
            'message' => 'Laporan berhasil dibuat.',
            'laporan' => $laporan->load(['fasilitas', 'kategori', 'user', 'foto']),
        ], 201);
    }

    /**
     * Detail laporan beserta foto, verifikasi, dan riwayat status.
     */
    #[OA\Get(
        path: '/api/laporan/{laporan}',
        operationId: 'laporan-show',
        summary: 'Detail laporan',
        description: 'Mengembalikan detail laporan beserta foto, data verifikasi, dan riwayat status. Hanya pemilik atau admin.',
        security: [['bearerAuth' => []]],
        tags: ['Laporan'],
        parameters: [
            new OA\PathParameter(name: 'laporan', description: 'ID laporan', required: true, schema: new OA\Schema(type: 'integer')),
        ],
        responses: [
            new OA\Response(response: 200, description: 'Detail laporan'),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 403, description: 'Tidak berhak melihat laporan ini'),
            new OA\Response(response: 404, description: 'Laporan tidak ditemukan'),
        ],
    )]
    public function show(Request $request, Laporan $laporan)
    {
        $this->authorizeAccess($request, $laporan);

        $laporan->load([
            'fasilitas',
            'kategori',
            'user',
            'foto',
            'verifikasi.admin',
            'riwayatStatus' => fn ($q) => $q->latest(),
        ]);

        return response()->json(['laporan' => $laporan]);
    }

    /**
     * Perbarui laporan milik sendiri (hanya saat status Menunggu).
     */
    #[OA\Put(
        path: '/api/laporan/{laporan}',
        operationId: 'laporan-update',
        summary: 'Perbarui laporan',
        description: 'Memperbarui laporan milik sendiri. Hanya dapat dilakukan saat status laporan "Menunggu". Bisa menambah foto baru dan menghapus foto lama.',
        security: [['bearerAuth' => []]],
        tags: ['Laporan'],
        parameters: [
            new OA\PathParameter(name: 'laporan', description: 'ID laporan', required: true, schema: new OA\Schema(type: 'integer')),
        ],
        requestBody: new OA\RequestBody(
            required: false,
            content: new OA\MediaType(
                mediaType: 'multipart/form-data',
                schema: new OA\Schema(
                    properties: [
                        new OA\Property(property: 'judul', type: 'string', maxLength: 150),
                        new OA\Property(property: 'deskripsi', type: 'string'),
                        new OA\Property(property: 'fasilitas_id', type: 'integer'),
                        new OA\Property(property: 'kategori_id', type: 'integer'),
                        new OA\Property(
                            property: 'foto',
                            description: 'Foto tambahan (boleh lebih dari satu, dikirim sebagai foto[])',
                            type: 'array',
                            items: new OA\Items(type: 'string', format: 'binary'),
                            nullable: true,
                        ),
                        new OA\Property(
                            property: 'hapus_foto',
                            description: 'Daftar ID foto laporan yang ingin dihapus (dikirim sebagai hapus_foto[])',
                            type: 'array',
                            items: new OA\Items(type: 'integer'),
                            nullable: true,
                        ),
                    ],
                ),
            ),
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: 'Laporan berhasil diperbarui',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'Laporan berhasil diperbarui.'),
                        new OA\Property(property: 'laporan', type: 'object'),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 403, description: 'Tidak berhak mengubah laporan ini'),
            new OA\Response(response: 404, description: 'Laporan tidak ditemukan'),
            new OA\Response(response: 422, description: 'Validasi gagal / laporan tidak berstatus Menunggu'),
        ],
    )]
    public function update(Request $request, Laporan $laporan)
    {
        $user = $request->user();

        if ($laporan->user_id !== $user->id) {
            return response()->json(['message' => 'Anda tidak berhak mengubah laporan ini.'], 403);
        }

        if ($laporan->status !== 'Menunggu') {
            return response()->json(['message' => 'Laporan hanya dapat diubah saat berstatus Menunggu.'], 422);
        }

        $data = $request->validate([
            'judul' => ['sometimes', 'required', 'string', 'max:150'],
            'deskripsi' => ['sometimes', 'required', 'string'],
            'fasilitas_id' => ['sometimes', 'required', 'exists:fasilitas,id'],
            'kategori_id' => ['sometimes', 'required', 'exists:kategori_kerusakan,id'],
            'foto' => ['nullable'],
            'foto.*' => ['image', 'max:4096'],
            'hapus_foto' => ['nullable', 'array'],
            'hapus_foto.*' => ['integer', 'exists:foto_laporan,id'],
        ]);

        $laporan->update($request->only(['judul', 'deskripsi', 'fasilitas_id', 'kategori_id']));

        if ($request->filled('hapus_foto')) {
            $fotos = $laporan->foto()->whereIn('id', $data['hapus_foto'])->get();
            foreach ($fotos as $foto) {
                Storage::disk('public')->delete($foto->path_foto);
                $foto->delete();
            }
        }

        $this->simpanFoto($laporan, $request);

        return response()->json([
            'message' => 'Laporan berhasil diperbarui.',
            'laporan' => $laporan->fresh()->load(['fasilitas', 'kategori', 'user', 'foto']),
        ]);
    }

    /**
     * Hapus laporan. Admin dapat menghapus laporan apa pun; pemilik hanya
     * saat status Menunggu.
     */
    #[OA\Delete(
        path: '/api/laporan/{laporan}',
        operationId: 'laporan-destroy',
        summary: 'Hapus laporan',
        description: 'Menghapus laporan beserta fotonya. Admin dapat menghapus laporan apa pun; pemilik hanya dapat menghapus laporannya sendiri saat berstatus "Menunggu".',
        security: [['bearerAuth' => []]],
        tags: ['Laporan'],
        parameters: [
            new OA\PathParameter(name: 'laporan', description: 'ID laporan', required: true, schema: new OA\Schema(type: 'integer')),
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Laporan berhasil dihapus',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'Laporan berhasil dihapus.'),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 403, description: 'Tidak berhak menghapus laporan ini'),
            new OA\Response(response: 404, description: 'Laporan tidak ditemukan'),
            new OA\Response(response: 422, description: 'Laporan tidak berstatus Menunggu'),
        ],
    )]
    public function destroy(Request $request, Laporan $laporan)
    {
        $user = $request->user();
        $isAdmin = $user->isAdmin();

        // Admin dapat menghapus laporan apa pun; pemilik hanya laporannya sendiri.
        if (! $isAdmin && $laporan->user_id !== $user->id) {
            return response()->json(['message' => 'Anda tidak berhak menghapus laporan ini.'], 403);
        }

        // Pemilik hanya boleh menghapus saat status Menunggu; admin tanpa batasan.
        if (! $isAdmin && $laporan->status !== 'Menunggu') {
            return response()->json(['message' => 'Laporan hanya dapat dihapus saat berstatus Menunggu.'], 422);
        }

        foreach ($laporan->foto as $foto) {
            Storage::disk('public')->delete($foto->path_foto);
        }

        $laporan->delete();

        return response()->json(['message' => 'Laporan berhasil dihapus.']);
    }

    /**
     * Simpan berkas foto yang diunggah ke laporan.
     * Menerima satu file (foto) maupun banyak file (foto[]).
     */
    private function simpanFoto(Laporan $laporan, Request $request): void
    {
        $files = $request->file('foto');

        if (! $files) {
            return;
        }

        $files = is_array($files) ? $files : [$files];

        foreach ($files as $file) {
            $path = $file->store('foto_laporan', 'public');
            $laporan->foto()->create(['path_foto' => $path]);
        }
    }

    /**
     * Pastikan pengguna berhak melihat laporan (pemilik atau admin).
     */
    private function authorizeAccess(Request $request, Laporan $laporan): void
    {
        $user = $request->user();

        if (! $user->isAdmin() && $laporan->user_id !== $user->id) {
            abort(403, 'Anda tidak berhak melihat laporan ini.');
        }
    }
}
