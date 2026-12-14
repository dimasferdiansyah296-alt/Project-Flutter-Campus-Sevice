<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Laporan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use OpenApi\Attributes as OA;

class VerifikasiController extends Controller
{
    /**
     * Daftar riwayat verifikasi sebuah laporan.
     */
    #[OA\Get(
        path: '/api/laporan/{laporan}/verifikasi',
        operationId: 'verifikasi-index',
        summary: 'Riwayat verifikasi laporan',
        description: 'Mengembalikan daftar riwayat verifikasi sebuah laporan beserta data admin yang memverifikasi. Hanya pemilik laporan atau admin.',
        security: [['bearerAuth' => []]],
        tags: ['Verifikasi'],
        parameters: [
            new OA\PathParameter(name: 'laporan', description: 'ID laporan', required: true, schema: new OA\Schema(type: 'integer')),
        ],
        responses: [
            new OA\Response(response: 200, description: 'Riwayat verifikasi'),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 403, description: 'Tidak berhak melihat data laporan ini'),
            new OA\Response(response: 404, description: 'Laporan tidak ditemukan'),
        ],
    )]
    public function index(Request $request, Laporan $laporan)
    {
        $this->authorizeAccess($request, $laporan);

        return response()->json([
            'verifikasi' => $laporan->verifikasi()->with('admin')->latest()->get(),
        ]);
    }

    /**
     * Verifikasi laporan dan tetapkan status baru (admin).
     * Mencatat riwayat status dan mengirim notifikasi kepada pelapor.
     */
    #[OA\Post(
        path: '/api/laporan/{laporan}/verifikasi',
        operationId: 'verifikasi-store',
        summary: 'Verifikasi laporan',
        description: 'Menetapkan status baru sebuah laporan, mencatat riwayat status, dan mengirim notifikasi kepada pelapor. Hanya admin.',
        security: [['bearerAuth' => []]],
        tags: ['Verifikasi'],
        parameters: [
            new OA\PathParameter(name: 'laporan', description: 'ID laporan', required: true, schema: new OA\Schema(type: 'integer')),
        ],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                required: ['status_baru'],
                properties: [
                    new OA\Property(property: 'status_baru', type: 'string', enum: ['Menunggu', 'Diverifikasi', 'Diproses', 'Selesai', 'Ditolak'], example: 'Diproses'),
                    new OA\Property(property: 'catatan', type: 'string', nullable: true, example: 'Sedang ditangani tim teknis.'),
                ],
            ),
        ),
        responses: [
            new OA\Response(
                response: 200,
                description: 'Laporan berhasil diverifikasi',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'Laporan berhasil diverifikasi dan status diperbarui.'),
                        new OA\Property(property: 'laporan', type: 'object'),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 403, description: 'Akses khusus admin'),
            new OA\Response(response: 404, description: 'Laporan tidak ditemukan'),
            new OA\Response(response: 422, description: 'Validasi gagal'),
        ],
    )]
    public function store(Request $request, Laporan $laporan)
    {
        $data = $request->validate([
            'status_baru' => ['required', 'in:'.implode(',', Laporan::STATUS)],
            'catatan' => ['nullable', 'string'],
        ]);

        $admin = $request->user();

        DB::transaction(function () use ($data, $laporan, $admin) {
            $laporan->verifikasi()->create([
                'admin_id' => $admin->id,
                'status_baru' => $data['status_baru'],
                'catatan' => $data['catatan'] ?? null,
            ]);

            $statusLama = $laporan->status;
            $laporan->update(['status' => $data['status_baru']]);

            $laporan->riwayatStatus()->create([
                'status' => $data['status_baru'],
                'keterangan' => $data['catatan']
                    ?: "Status diubah dari {$statusLama} menjadi {$data['status_baru']}.",
            ]);

            $laporan->notifikasi()->create([
                'user_id' => $laporan->user_id,
                'judul' => 'Perkembangan laporan: '.$data['status_baru'],
                'pesan' => "Laporan \"{$laporan->judul}\" kini berstatus {$data['status_baru']}."
                    .($data['catatan'] ? " Catatan: {$data['catatan']}" : ''),
            ]);
        });

        return response()->json([
            'message' => 'Laporan berhasil diverifikasi dan status diperbarui.',
            'laporan' => $laporan->fresh()->load(['fasilitas', 'kategori', 'user', 'foto', 'verifikasi.admin', 'riwayatStatus']),
        ]);
    }

    /**
     * Pastikan pengguna berhak melihat data verifikasi laporan.
     */
    private function authorizeAccess(Request $request, Laporan $laporan): void
    {
        $user = $request->user();

        if (! $user->isAdmin() && $laporan->user_id !== $user->id) {
            abort(403, 'Anda tidak berhak melihat data laporan ini.');
        }
    }
}
