<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Fasilitas;
use App\Models\KategoriKerusakan;
use App\Models\Laporan;
use Illuminate\Http\Request;
use OpenApi\Attributes as OA;

class DashboardController extends Controller
{
    /**
     * Ringkasan dashboard pengaduan.
     */
    #[OA\Get(
        path: '/api/dashboard',
        operationId: 'dashboard-index',
        summary: 'Ringkasan dashboard',
        description: 'Mengembalikan total laporan, ringkasan status, dan 5 laporan terbaru. Untuk admin ditambah total fasilitas, total kategori, dan jumlah notifikasi belum dibaca. User biasa hanya melihat laporannya sendiri.',
        security: [['bearerAuth' => []]],
        tags: ['Dashboard'],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Ringkasan dashboard',
                content: new OA\JsonContent(
                    properties: [
                        new OA\Property(property: 'total_laporan', type: 'integer', example: 12),
                        new OA\Property(
                            property: 'ringkasan_status',
                            type: 'object',
                            example: ['Menunggu' => 5, 'Diverifikasi' => 2, 'Diproses' => 1, 'Selesai' => 4, 'Ditolak' => 0],
                        ),
                        new OA\Property(property: 'laporan_terbaru', type: 'array', items: new OA\Items(type: 'object')),
                    ],
                ),
            ),
            new OA\Response(response: 401, description: 'Tidak terautentikasi'),
        ],
    )]
    public function index(Request $request)
    {
        $user = $request->user();

        $query = Laporan::query();
        if (! $user->isAdmin()) {
            $query->where('user_id', $user->id);
        }

        $counts = (clone $query)
            ->selectRaw('status, COUNT(*) as total')
            ->groupBy('status')
            ->pluck('total', 'status');

        $ringkasan = [];
        foreach (Laporan::STATUS as $status) {
            $ringkasan[$status] = (int) ($counts[$status] ?? 0);
        }

        $total = (clone $query)->count();

        $terbaru = (clone $query)
            ->with(['fasilitas', 'kategori', 'user', 'foto'])
            ->latest()
            ->limit(5)
            ->get();

        $payload = [
            'total_laporan' => $total,
            'ringkasan_status' => $ringkasan,
            'laporan_terbaru' => $terbaru,
        ];

        if ($user->isAdmin()) {
            $payload['total_fasilitas'] = Fasilitas::count();
            $payload['total_kategori'] = KategoriKerusakan::count();
            $payload['notifikasi_belum_dibaca'] = $user->notifikasi()->where('is_read', false)->count();
        }

        return response()->json($payload);
    }
}
