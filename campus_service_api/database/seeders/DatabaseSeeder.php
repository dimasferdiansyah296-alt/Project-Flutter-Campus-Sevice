<?php

namespace Database\Seeders;

use App\Models\Fasilitas;
use App\Models\FotoLaporan;
use App\Models\KategoriKerusakan;
use App\Models\Laporan;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed data awal aplikasi Campus Service.
     */
    public function run(): void
    {
        $admin = User::create([
            'nama' => 'Admin Campus Service',
            'nim' => null,
            'email' => 'admin@campus.test',
            'password' => Hash::make('password'),
            'role' => 'admin',
        ]);

        $mahasiswa = User::create([
            'nama' => 'Hanifatul Khoir',
            'nim' => '2021001001',
            'email' => 'mahasiswa@campus.test',
            'password' => Hash::make('password'),
            'role' => 'user',
        ]);

        $nurul = User::create([
            'nama' => 'Nurul Lailatus Sholekah',
            'nim' => '2021001002',
            'email' => 'nurul@campus.test',
            'password' => Hash::make('password'),
            'role' => 'user',
        ]);

        $kategori = collect([
            ['nama_kategori' => 'Kelistrikan', 'deskripsi' => 'Lampu, saklar, stop kontak, atau instalasi listrik bermasalah.'],
            ['nama_kategori' => 'Perairan', 'deskripsi' => 'Kebocoran air, kran rusak, atau saluran air tersumbat.'],
            ['nama_kategori' => 'Pendingin Ruangan', 'deskripsi' => 'AC tidak dingin, bocor, atau menimbulkan suara.'],
            ['nama_kategori' => 'Furnitur', 'deskripsi' => 'Kursi, meja, lemari, atau papan tulis rusak.'],
            ['nama_kategori' => 'Jaringan', 'deskripsi' => 'WiFi, kabel jaringan, atau koneksi internet bermasalah.'],
        ])->map(fn ($data) => KategoriKerusakan::create($data));

        $fasilitas = collect([
            ['nama_fasilitas' => 'Ruang Kelas A101', 'lokasi' => 'Gedung A, Lantai 1', 'deskripsi' => 'Ruang kelas utama Fakultas Teknik.'],
            ['nama_fasilitas' => 'Laboratorium Komputer', 'lokasi' => 'Gedung B, Lantai 2', 'deskripsi' => 'Laboratorium komputer 40 unit.'],
            ['nama_fasilitas' => 'Toilet Gedung C', 'lokasi' => 'Gedung C, Lantai 1', 'deskripsi' => 'Toilet umum mahasiswa.'],
            ['nama_fasilitas' => 'Perpustakaan Pusat', 'lokasi' => 'Gedung D, Lantai 1-2', 'deskripsi' => 'Perpustakaan dan ruang baca.'],
            ['nama_fasilitas' => 'Area Parkir Mahasiswa', 'lokasi' => 'Area Belakang Kampus', 'deskripsi' => 'Lahan parkir roda dua dan roda empat.'],
            ['nama_fasilitas' => 'Jaringan WiFi Kampus', 'lokasi' => 'Seluruh Area Kampus', 'deskripsi' => 'Akses internet kampus.'],
        ])->map(fn ($data) => Fasilitas::create($data));

        // 1) Laporan baru berstatus Menunggu
        $this->buatLaporan(
            user: $mahasiswa,
            fasilitas: $fasilitas[0],
            kategori: $kategori[0],
            judul: 'Lampu ruang kelas A101 mati',
            deskripsi: 'Dua lampu di baris belakang ruang kelas A101 mati sejak minggu lalu sehingga ruangan kurang terang saat perkuliahan sore.',
            foto: ['foto_laporan/contoh-1.png', 'foto_laporan/contoh-2.png'],
        );

        // 2) Laporan Diverifikasi
        $this->buatLaporan(
            user: $mahasiswa,
            fasilitas: $fasilitas[3],
            kategori: $kategori[3],
            judul: 'Kursi ruang baca perpustakaan rusak',
            deskripsi: 'Terdapat tiga kursi ruang baca yang sandarannya lepas dan berisiko membuat pengunjung terjatuh.',
            riwayat: [
                ['Menunggu', 'Laporan dibuat oleh pelapor.'],
                ['Diverifikasi', 'Laporan valid dan akan diteruskan ke bagian sarana prasarana.'],
            ],
            verifikasi: ['Diverifikasi', 'Laporan valid dan akan diteruskan ke bagian sarana prasarana.'],
            admin: $admin,
        );

        // 3) Laporan Diproses
        $this->buatLaporan(
            user: $mahasiswa,
            fasilitas: $fasilitas[1],
            kategori: $kategori[2],
            judul: 'AC laboratorium komputer tidak dingin',
            deskripsi: 'AC nomor 2 di laboratorium komputer tidak mengeluarkan udara dingin dan hanya mengeluarkan angin biasa.',
            riwayat: [
                ['Menunggu', 'Laporan dibuat oleh pelapor.'],
                ['Diverifikasi', 'Laporan valid, teknisi dijadwalkan.'],
                ['Diproses', 'Teknisi sedang melakukan pengecekan unit AC.'],
            ],
            verifikasi: ['Diproses', 'Teknisi sedang melakukan pengecekan unit AC.'],
            admin: $admin,
            foto: ['foto_laporan/contoh-3.png'],
        );

        // 4) Laporan Selesai
        $this->buatLaporan(
            user: $nurul,
            fasilitas: $fasilitas[5],
            kategori: $kategori[4],
            judul: 'Jaringan WiFi Gedung C sangat lambat',
            deskripsi: 'Koneksi WiFi di Gedung C sangat lambat pada jam perkuliahan sehingga menyulitkan akses materi daring.',
            riwayat: [
                ['Menunggu', 'Laporan dibuat oleh pelapor.'],
                ['Diverifikasi', 'Laporan valid, akan dicek oleh tim jaringan.'],
                ['Diproses', 'Penggantian access point sedang dilakukan.'],
                ['Selesai', 'Access point telah diganti dan koneksi kembali normal.'],
            ],
            verifikasi: ['Selesai', 'Access point telah diganti dan koneksi kembali normal.'],
            admin: $admin,
        );

        // 5) Laporan Ditolak
        $this->buatLaporan(
            user: $nurul,
            fasilitas: $fasilitas[2],
            kategori: $kategori[1],
            judul: 'Toilet Gedung C bocor',
            deskripsi: 'Ada genangan air di dekat wastafel toilet Gedung C lantai 1.',
            riwayat: [
                ['Menunggu', 'Laporan dibuat oleh pelapor.'],
                ['Ditolak', 'Bukan kerusakan fasilitas karena genangan berasal dari air hujan yang masuk.'],
            ],
            verifikasi: ['Ditolak', 'Bukan kerusakan fasilitas karena genangan berasal dari air hujan yang masuk.'],
            admin: $admin,
        );

        // 6) Laporan tambahan (Menunggu)
        $this->buatLaporan(
            user: $nurul,
            fasilitas: $fasilitas[4],
            kategori: $kategori[0],
            judul: 'Lampu penerangan area parkir mati',
            deskripsi: 'Lampu penerangan di area parkir belakang mati sehingga area menjadi gelap pada malam hari.',
            foto: ['foto_laporan/contoh-2.png'],
        );
    }

    /**
     * Buat satu laporan beserta foto, riwayat status, verifikasi, dan notifikasi.
     */
    private function buatLaporan(
        User $user,
        Fasilitas $fasilitas,
        KategoriKerusakan $kategori,
        string $judul,
        string $deskripsi,
        array $riwayat = [['Menunggu', 'Laporan dibuat oleh pelapor.']],
        ?array $verifikasi = null,
        ?User $admin = null,
        array $foto = [],
    ): Laporan {
        $laporan = Laporan::create([
            'user_id' => $user->id,
            'fasilitas_id' => $fasilitas->id,
            'kategori_id' => $kategori->id,
            'judul' => $judul,
            'deskripsi' => $deskripsi,
            'status' => end($riwayat)[0],
        ]);

        foreach ($foto as $path) {
            FotoLaporan::create([
                'laporan_id' => $laporan->id,
                'path_foto' => $path,
            ]);
        }

        foreach ($riwayat as $index => [$status, $keterangan]) {
            $laporan->riwayatStatus()->create([
                'status' => $status,
                'keterangan' => $keterangan,
                'created_at' => now()->subDays(6 - $index),
                'updated_at' => now()->subDays(6 - $index),
            ]);
        }

        if ($verifikasi && $admin) {
            [$statusBaru, $catatan] = $verifikasi;

            $laporan->verifikasi()->create([
                'admin_id' => $admin->id,
                'status_baru' => $statusBaru,
                'catatan' => $catatan,
            ]);

            $laporan->notifikasi()->create([
                'user_id' => $user->id,
                'judul' => 'Perkembangan laporan: '.$statusBaru,
                'pesan' => "Laporan \"{$judul}\" kini berstatus {$statusBaru}. Catatan: {$catatan}",
                'is_read' => false,
            ]);
        }

        return $laporan;
    }
}
