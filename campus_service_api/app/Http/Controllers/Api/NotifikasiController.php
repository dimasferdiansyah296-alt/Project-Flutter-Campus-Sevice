<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Notifikasi;
use Illuminate\Http\Request;
use OpenApi\Attributes as OA;

class NotifikasiController extends Controller
{
    /**
     * Daftar notifikasi milik pengguna yang sedang login.
     */
    #[OA\Get(
        path: '/api/notifikasi',
        operationId: 'notifikasi-index',
        summary: 'Daftar notifikasi',
        description: 'Mengembalikan jumlah notifikasi belum dibaca dan daftar notifikasi milik pengguna aktif (berpaginasi 15 per halaman).',
        security: [['bearerAuth' => []]],
        tags: ['Notifikasi'],
        parameters: [
            new OA\QueryParameter(name: 'unread', description: 'Bila true, hanya tampilkan notifikasi yang belum dibaca', required: false, schema: new OA\Schema(type: 'boolean')),
            new OA\QueryParameter(name: 'page', description: 'Nomor halaman', required: false, schema: new OA\Schema(type: 'integer')),
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Daftar notifikasi',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'belum_dibaca', type: 'integer', example: 3),
                        new OA\Property(property: 'notifikasi', type: 'object'),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
        ],
    )]
    public function index(Request $request)
    {
        $user = $request->user();

        $query = $user->notifikasi()->with('laporan')->latest();

        if ($request->boolean('unread')) {
            $query->where('is_read', false);
        }

        return response()->json([
            'belum_dibaca' => $user->notifikasi()->where('is_read', false)->count(),
            'notifikasi' => $query->paginate(15)->withQueryString(),
        ]);
    }

    /**
     * Tandai satu notifikasi sebagai sudah dibaca.
     */
    #[OA\Patch(
        path: '/api/notifikasi/{notifikasi}/read',
        operationId: 'notifikasi-mark-read',
        summary: 'Tandai notifikasi sudah dibaca',
        description: 'Menandai satu notifikasi sebagai sudah dibaca. Hanya pemilik notifikasi.',
        security: [['bearerAuth' => []]],
        tags: ['Notifikasi'],
        parameters: [
            new OA\PathParameter(name: 'notifikasi', description: 'ID notifikasi', required: true, schema: new OA\Schema(type: 'integer')),
        ],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Notifikasi ditandai sudah dibaca',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'Notifikasi ditandai sudah dibaca.'),
                        new OA\Property(property: 'notifikasi', type: 'object'),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
            new OA\Response(response: 403, description: 'Tidak berhak mengakses notifikasi ini'),
            new OA\Response(response: 404, description: 'Notifikasi tidak ditemukan'),
        ],
    )]
    public function markRead(Request $request, Notifikasi $notifikasi)
    {
        if ($notifikasi->user_id !== $request->user()->id) {
            return response()->json(['message' => 'Anda tidak berhak mengakses notifikasi ini.'], 403);
        }

        $notifikasi->update(['is_read' => true]);

        return response()->json([
            'message' => 'Notifikasi ditandai sudah dibaca.',
            'notifikasi' => $notifikasi,
        ]);
    }

    /**
     * Tandai semua notifikasi sebagai sudah dibaca.
     */
    #[OA\Patch(
        path: '/api/notifikasi/read-all',
        operationId: 'notifikasi-mark-all-read',
        summary: 'Tandai semua notifikasi sudah dibaca',
        description: 'Menandai seluruh notifikasi milik pengguna aktif sebagai sudah dibaca.',
        security: [['bearerAuth' => []]],
        tags: ['Notifikasi'],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Semua notifikasi ditandai sudah dibaca',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'message', type: 'string', example: 'Semua notifikasi ditandai sudah dibaca.'),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
        ],
    )]
    public function markAllRead(Request $request)
    {
        $request->user()->notifikasi()->where('is_read', false)->update(['is_read' => true]);

        return response()->json(['message' => 'Semua notifikasi ditandai sudah dibaca.']);
    }
}
