# -*- coding: utf-8 -*-
"""Membangun dokumen Word dokumentasi hasil frontend Campus Service (Sesi #13)."""
import os
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
SHOTS = os.path.join(HERE, 'shots')
OUT_DOCX = r'C:\flutter\campus service\campus_service_app\Laporan-Frontend-Campus-Service-Sesi13.docx'

PRIMARY = RGBColor(0x1B, 0x3A, 0x6B)
ACCENT = RGBColor(0x2E, 0x6F, 0xB8)

# (file, judul, [paragraf...])
MAHASISWA = [
    ('00-splash.png', 'Splash Screen (Layar Pembuka)', [
        'Layar pembuka tampil saat aplikasi pertama kali dimuat. Halaman ini menampilkan logo aplikasi, '
        'nama "Campus Service", deskripsi singkat "Pengaduan & Pemeliharaan Fasilitas Kampus", serta '
        'indikator proses (spinner). Di balik layar, aplikasi memulihkan sesi pengguna; bila sesi masih valid '
        'pengguna diarahkan ke halaman utama, jika tidak diarahkan ke halaman Login.']),
    ('01-halaman-login.png', 'Halaman Login', [
        'Halaman Login merupakan pintu masuk aplikasi bagi User (mahasiswa) maupun Admin. Terdapat dua bidang '
        'isian yaitu Email dan Kata Sandi, tombol "Masuk", serta tautan "Daftar Mahasiswa" bagi pengguna yang '
        'belum memiliki akun. Sistem menentukan tampilan selanjutnya berdasarkan peran akun yang berhasil masuk.']),
    ('02-halaman-registrasi.png', 'Halaman Registrasi Mahasiswa', [
        'Halaman Registrasi Mahasiswa digunakan untuk membuat akun baru. Form memuat bidang Nama Lengkap, NIM, '
        'Email, Kata Sandi, dan Konfirmasi Kata Sandi. Terdapat validasi masukan: NIM wajib diisi (maksimal 20 '
        'karakter), format email harus valid, kata sandi minimal 6 karakter, dan konfirmasi harus sama dengan '
        'kata sandi. Tombol "Daftar dan Masuk" mendaftarkan akun sekaligus mengarahkan pengguna ke halaman utama.']),
    ('03-dashboard-mahasiswa.png', 'Dashboard Mahasiswa', [
        'Dashboard Mahasiswa menampilkan sapaan "Halo, {nama}" beserta badge peran (Mahasiswa/Pelapor). '
        'Terdapat kartu total laporan milik pengguna serta ringkasan jumlah laporan per status '
        '(Menunggu, Diverifikasi, Diproses, Selesai, Ditolak) dan daftar laporan terbaru. Data dimuat dari '
        'endpoint /api/dashboard.']),
    ('04-daftar-laporan-mahasiswa.png', 'Daftar Laporan (Laporan Saya)', [
        'Halaman ini menampilkan laporan milik pengguna dalam bentuk kartu yang memuat judul, fasilitas, '
        'kategori, status, jumlah foto, dan waktu pelaporan. Tersedia kolom pencarian kata kunci, tombol Filter '
        '(berdasarkan status, kategori, dan fasilitas), serta tombol tambah "Buat Laporan". Daftar dimuat '
        'bertahap (pagination) dan menambah data secara otomatis saat pengguna menggulir.']),
    ('05-detail-laporan.png', 'Detail Laporan', [
        'Halaman Detail Laporan menampilkan informasi lengkap sebuah laporan: nomor dan status laporan, fasilitas '
        'beserta lokasi, kategori kerusakan, tanggal dibuat dan diperbarui, deskripsi kerusakan, foto bukti, serta '
        'riwayat status. Bagi pemilik laporan tersedia aksi "Hapus" dan "Ubah" selama status laporan masih '
        'Menunggu.']),
    ('06-form-buat-laporan.png', 'Form Buat Laporan', [
        'Form Buat Laporan digunakan untuk menyusun laporan kerusakan baru. Pengguna mengisi Judul Laporan, '
        'memilih Fasilitas, memilih Kategori Kerusakan, menuliskan Deskripsi Kerusakan, dan menambahkan Foto '
        'Bukti (dapat lebih dari satu foto). Tombol "Kirim Laporan" mengirim data ke backend melalui REST API, '
        'dan laporan baru berstatus Menunggu.']),
    ('07-riwayat-pengaduan.png', 'Riwayat Pengaduan', [
        'Halaman Riwayat Pengaduan merangkum seluruh laporan yang pernah dibuat pengguna, dilengkapi ringkasan '
        'total laporan dan penyaring berdasarkan status (Semua, Menunggu, Diproses, Selesai, dan lainnya). '
        'Halaman ini menjadi jejak dokumentasi pengaduan yang dapat ditelusuri sebagai bahan evaluasi.']),
    ('08-notifikasi.png', 'Notifikasi (Mahasiswa)', [
        'Halaman Notifikasi menampilkan pemberitahuan perkembangan status laporan pengguna. Setiap perubahan '
        'status oleh Admin memicu notifikasi, misalnya ketika laporan berubah menjadi Diverifikasi. Terdapat '
        'tombol "Tandai semua dibaca", dan jumlah notifikasi belum dibaca ditandai dengan badge pada tab '
        'navigasi.']),
    ('09-profil.png', 'Profil Pengguna', [
        'Halaman Profil menampilkan data pengguna: avatar/inisial, nama lengkap, email, NIM, dan peran. Pengguna '
        'dapat memperbarui profil (nama, email, foto profil, dan kata sandi) melalui tombol "Ubah Profil", serta '
        'keluar dari aplikasi melalui tombol "Keluar".']),
]

ADMIN = [
    ('10-dashboard-admin.png', 'Dashboard Admin', [
        'Dashboard Admin menampilkan ringkasan terpusat: total fasilitas, total kategori, dan total seluruh '
        'laporan pengguna, beserta ringkasan jumlah laporan per status dan daftar laporan terbaru dari semua '
        'pelapor.']),
    ('11-semua-laporan-admin.png', 'Daftar Semua Laporan (Admin)', [
        'Halaman ini menampilkan seluruh laporan dari semua mahasiswa. Setiap kartu memuat judul, fasilitas, '
        'kategori, status, serta nama pelapor. Admin dapat menggunakan pencarian dan filter untuk menelusuri '
        'laporan sebelum menindaklanjutinya.']),
    ('13-kelola-fasilitas.png', 'Kelola Data Fasilitas', [
        'Halaman Kelola Data memuat daftar fasilitas kampus beserta aksi "Ubah" dan "Hapus" untuk setiap baris, '
        'serta tombol "Tambah Fasilitas". Halaman ini memiliki dua tab, yaitu Fasilitas dan Kategori.']),
    ('14-kelola-kategori.png', 'Kelola Data Kategori Kerusakan', [
        'Tab Kategori pada halaman Kelola menampilkan daftar kategori kerusakan (misalnya kelistrikan, pendingin '
        'ruangan, furnitur) dengan aksi "Ubah"/"Hapus" dan tombol "Tambah Kategori". Data kategori ini digunakan '
        'pengguna saat membuat laporan.']),
    ('15-notifikasi-admin.png', 'Notifikasi (Admin)', [
        'Halaman Notifikasi Admin menampilkan pemberitahuan terkait laporan. Ketika belum ada notifikasi, '
        'aplikasi menampilkan keadaan kosong (empty state) beserta keterangan bahwa pemberitahuan akan tampil '
        'di sini.']),
    ('16-profil-admin.png', 'Profil Admin', [
        'Halaman Profil Admin menampilkan data akun admin (avatar, nama, email, dan peran Admin) beserta aksi '
        '"Ubah Profil" untuk memperbarui data dan "Keluar" untuk mengakhiri sesi.']),
    ('12-detail-laporan-admin.png', 'Detail Laporan (Admin)', [
        'Halaman Detail Laporan bagi Admin menampilkan informasi laporan termasuk identitas pelapor. Admin '
        'memiliki akses tambahan berupa tombol "Verifikasi" pada bilah atas serta tombol "Verifikasi / Ubah '
        'Status" untuk menetapkan status penanganan laporan.']),
    ('17-verifikasi-status.png', 'Verifikasi & Ubah Status Laporan', [
        'Lembar (bottom sheet) "Verifikasi & Ubah Status" memungkinkan Admin menetapkan status baru laporan '
        'melalui pilihan Status Baru (misalnya Diverifikasi, Diproses, Selesai, atau Ditolak) dan menambahkan '
        'catatan, lalu menyimpannya dengan tombol "Simpan Perubahan Status". Perubahan status tercatat pada '
        'riwayat dan memicu notifikasi kepada pelapor.']),
]


def shade(cell, color):
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:fill'), color)
    tc_pr.append(shd)


def set_col_widths(table, widths):
    for row in table.rows:
        for cell, w in zip(row.cells, widths):
            cell.width = Inches(w)


def make_table(doc, headers, rows, widths=None):
    table = doc.add_table(rows=1, cols=len(headers))
    table.style = 'Table Grid'
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr = table.rows[0].cells
    for i, h in enumerate(headers):
        hdr[i].text = ''
        p = hdr[i].paragraphs[0]
        run = p.add_run(h)
        run.bold = True
        run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
        run.font.size = Pt(10)
        shade(hdr[i], '1B3A6B')
    for r in rows:
        cells = table.add_row().cells
        for i, val in enumerate(r):
            cells[i].text = ''
            p = cells[i].paragraphs[0]
            run = p.add_run(str(val))
            run.font.size = Pt(10)
    if widths:
        set_col_widths(table, widths)
    return table


def add_page_number(paragraph):
    run = paragraph.add_run()
    fld = OxmlElement('w:fldSimple')
    fld.set(qn('w:instr'), 'PAGE')
    run._r.addnext(fld)


def screen_block(doc, filename, title, paras, width_in=2.95):
    doc.add_heading(title, level=2)
    for t in paras:
        p = doc.add_paragraph(t)
        p.paragraph_format.space_after = Pt(8)
    path = os.path.join(SHOTS, filename)
    img = Image.open(path)
    w, h = img.size
    pic_p = doc.add_paragraph()
    pic_p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    pic_p.add_run().add_picture(path, width=Inches(width_in))
    cap = doc.add_paragraph()
    cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = cap.add_run(f'Gambar - {title}')
    r.italic = True
    r.font.size = Pt(9)
    r.font.color.rgb = RGBColor(0x55, 0x55, 0x55)


def build():
    doc = Document()
    # Gaya dasar
    normal = doc.styles['Normal']
    normal.font.name = 'Calibri'
    normal.font.size = Pt(11)

    for s in doc.sections:
        s.top_margin = Inches(0.8)
        s.bottom_margin = Inches(0.8)
        s.left_margin = Inches(0.9)
        s.right_margin = Inches(0.9)

    # Footer nomor halaman
    footer = doc.sections[0].footer
    fp = footer.paragraphs[0]
    fp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    fp.add_run('Dokumentasi Frontend Campus Service | Sesi #13 | Halaman ')
    add_page_number(fp)

    # ---------------------------------------------------------- COVER
    for _ in range(3):
        doc.add_paragraph()
    t = doc.add_paragraph()
    t.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = t.add_run('LAPORAN HASIL PENGUJIAN DAN DOKUMENTASI\nANTARMUKA (FRONTEND)')
    r.bold = True
    r.font.size = Pt(22)
    r.font.color.rgb = PRIMARY
    sub = doc.add_paragraph()
    sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
    rs = sub.add_run('Aplikasi Campus Service')
    rs.bold = True
    rs.font.size = Pt(20)
    rs.font.color.rgb = ACCENT
    d = doc.add_paragraph()
    d.alignment = WD_ALIGN_PARAGRAPH.CENTER
    rd = d.add_run('Aplikasi Pengaduan dan Pemeliharaan Fasilitas Kampus')
    rd.font.size = Pt(13)
    doc.add_paragraph()
    q = doc.add_paragraph()
    q.alignment = WD_ALIGN_PARAGRAPH.CENTER
    rq = q.add_run('Tugas Sesi #13 — Hasil Frontend dan Dokumentasi Aplikasi\nMetode Pengujian: QA Skill (Otomasi UI dengan Playwright)')
    rq.font.size = Pt(12)
    rq.italic = True
    doc.add_paragraph()
    tech = doc.add_paragraph()
    tech.alignment = WD_ALIGN_PARAGRAPH.CENTER
    tech.add_run('Flutter  •  Laravel  •  MySQL').bold = True
    for _ in range(4):
        doc.add_paragraph()
    by = doc.add_paragraph()
    by.alignment = WD_ALIGN_PARAGRAPH.CENTER
    by.add_run('Disusun oleh Kelompok 1:\n').bold = True
    by.add_run('1. Hanifatul Khoir\n2. Nurul Lailatus Sholekah\n3. Dimas Ferdiansyah')
    yr = doc.add_paragraph()
    yr.alignment = WD_ALIGN_PARAGRAPH.CENTER
    yr.add_run('Mini Project Mata Kuliah Mobile Programming — 2026')

    doc.add_page_break()

    # ---------------------------------------------------------- BAB I
    doc.add_heading('BAB I  PENDAHULUAN', level=1)
    doc.add_heading('1.1  Latar Belakang', level=2)
    doc.add_paragraph(
        'Campus Service adalah aplikasi pengaduan dan pemeliharaan fasilitas kampus yang dikembangkan dengan '
        'Flutter sebagai antarmuka (frontend), Laravel sebagai backend REST API, dan MySQL sebagai basis data. '
        'Setelah tahap perancangan dan implementasi backend selesai, tahap berikutnya adalah memastikan seluruh '
        'antarmuka aplikasi (frontend) berjalan sesuai rancangan dan dapat diuji secara terukur.')
    doc.add_heading('1.2  Tujuan', level=2)
    for x in [
        'Mendokumentasikan hasil pengujian antarmuka (frontend) aplikasi Campus Service.',
        'Menampilkan tangkapan layar (screenshot) setiap layar utama beserta penjelasannya.',
        'Memverifikasi bahwa alur utama User (mahasiswa) dan Admin berjalan dengan baik melalui metode QA Skill.',
    ]:
        doc.add_paragraph(x, style='List Bullet')
    doc.add_heading('1.3  Ruang Lingkup', level=2)
    doc.add_paragraph(
        'Dokumentasi ini mencakup 18 layar utama aplikasi yang terbagi menjadi dua sesi pengujian: 10 layar '
        'antarmuka User (mahasiswa) dan 8 layar antarmuka Admin. Pengujian dilakukan secara otomatis pada '
        'aplikasi Flutter Web yang terhubung dengan backend Laravel dan basis data MySQL.')

    doc.add_page_break()

    # ---------------------------------------------------------- BAB II
    doc.add_heading('BAB II  METODE PENGUJIAN (QA SKILL)', level=1)
    doc.add_heading('2.1  Pendekatan QA Skill', level=2)
    doc.add_paragraph(
        'Pengujian dilakukan dengan metode QA Skill, yaitu otomasi pengujian antarmuka menggunakan Playwright '
        '(Chromium headless). Aplikasi Flutter dibangun sebagai aplikasi web (flutter build web) lalu dijalankan '
        'pada server statis lokal. Karena Flutter Web merender ke canvas, pengujian memanfaatkan pohon '
        'accessibility (semantics) Flutter agar elemen-elemen antarmuka dapat dikenali dan dikendalikan oleh '
        'skrip otomasi secara terprogram.')
    doc.add_heading('2.2  Lingkungan Pengujian', level=2)
    make_table(doc, ['Komponen', 'Keterangan'], [
        ['Frontend', 'Flutter (Dart) dibangun sebagai aplikasi web, disajikan oleh server statis pada http://127.0.0.1:8085'],
        ['Backend', 'Laravel 12 (PHP) — REST API pada http://127.0.0.1:8000'],
        ['Basis data', 'MySQL (basis data campus_service)'],
        ['Otomasi UI', 'Playwright + Chromium, viewport 412x915 (device scale factor 2) meniru perangkat ponsel'],
        ['Metode', 'QA Skill — otomasi UI + aktivasi accessibility semantics Flutter Web untuk menelusuri DOM'],
    ], widths=[1.4, 5.0])
    doc.add_heading('2.3  Tahapan Pengujian', level=2)
    steps = [
        'Membangun aplikasi Flutter menjadi berkas web (flutter build web).',
        'Menjalankan backend REST API Laravel dan basis data MySQL.',
        'Menyajikan hasil build pada server statis lokal.',
        'Meluncurkan Chromium melalui Playwright dengan viewport perangkat ponsel.',
        'Mengaktifkan pohon accessibility (semantics) Flutter Web agar elemen UI dapat ditelusuri.',
        'Melakukan proses login sebagai User dan sebagai Admin, lalu menelusuri setiap layar sesuai skenario.',
        'Mengambil tangkapan layar (screenshot) setiap layar dan mencatat hasilnya.',
    ]
    for s in steps:
        doc.add_paragraph(s, style='List Number')
    doc.add_heading('2.4  Skenario Pengujian', level=2)
    make_table(doc, ['Sesi', 'Aktor', 'Cakupan Pengujian'], [
        ['Sesi 1', 'User (Mahasiswa)', 'Splash, Login, Registrasi, Dashboard, Daftar Laporan, Detail Laporan, Form Buat Laporan, Riwayat, Notifikasi, Profil (10 layar)'],
        ['Sesi 2', 'Admin', 'Dashboard, Semua Laporan, Kelola Fasilitas, Kelola Kategori, Notifikasi, Profil, Detail Laporan, Verifikasi & Ubah Status (8 layar)'],
    ], widths=[0.8, 1.5, 4.1])
    doc.add_heading('2.5  Catatan Teknis Pengujian', level=2)
    doc.add_paragraph(
        'Selama pengujian ditemukan bahwa server bawaan PHP (php -S) bersifat single-thread sehingga permintaan '
        'API yang datang bersamaan dari aplikasi Flutter saling menunggu. Hal ini diatasi dengan menjalankan '
        'beberapa worker PHP yang dibagi beban melalui sebuah proxy, sehingga seluruh permintaan dapat dilayani '
        'secara paralel dan setiap layar berhasil memuat data dengan benar.')

    doc.add_page_break()

    # ---------------------------------------------------------- BAB III
    doc.add_heading('BAB III  HASIL PENGUJIAN ANTARMUKA MAHASISWA (USER)', level=1)
    doc.add_paragraph(
        'Bab ini menampilkan hasil pengujian pada Sesi 1, yaitu antarmuka yang diakses oleh User (mahasiswa) '
        'sebagai pelapor. Pengujian mencakup 10 layar, mulai dari layar pembuka hingga pengelolaan profil.')
    for i, (fn, title, paras) in enumerate(MAHASISWA, start=1):
        screen_block(doc, fn, f'3.{i}  {title}', paras)

    doc.add_page_break()

    # ---------------------------------------------------------- BAB IV
    doc.add_heading('BAB IV  HASIL PENGUJIAN ANTARMUKA ADMIN', level=1)
    doc.add_paragraph(
        'Bab ini menampilkan hasil pengujian pada Sesi 2, yaitu antarmuka yang diakses oleh Admin sebagai '
        'pengelola data dan penanggung jawab verifikasi laporan. Pengujian mencakup 8 layar.')
    for i, (fn, title, paras) in enumerate(ADMIN, start=1):
        screen_block(doc, fn, f'4.{i}  {title}', paras)

    doc.add_page_break()

    # ---------------------------------------------------------- BAB V
    doc.add_heading('BAB V  RINGKASAN DAN KESIMPULAN', level=1)
    doc.add_heading('5.1  Ringkasan Hasil Pengujian', level=2)
    rows = []
    n = 0
    for fn, title, _ in MAHASISWA:
        n += 1
        rows.append([str(n), title, 'User (Mahasiswa)', 'Berhasil'])
    for fn, title, _ in ADMIN:
        n += 1
        rows.append([str(n), title, 'Admin', 'Berhasil'])
    make_table(doc, ['No', 'Layar', 'Aktor', 'Status'], rows, widths=[0.5, 3.6, 1.5, 0.9])

    doc.add_heading('5.2  Kesimpulan', level=2)
    doc.add_paragraph(
        'Berdasarkan hasil pengujian menggunakan metode QA Skill, seluruh 18 layar utama aplikasi Campus Service '
        'berhasil dimuat dan berfungsi sebagaimana rancangan. Antarmuka User (mahasiswa) mendukung alur pelaporan '
        'mulai dari registrasi, membuat laporan beserta foto, memantau status melalui dashboard, riwayat, dan '
        'notifikasi, hingga pengelolaan profil. Antarmuka Admin mendukung pengelolaan data fasilitas dan kategori, '
        'penelusuran seluruh laporan, serta verifikasi dan perubahan status laporan.')
    doc.add_paragraph(
        'Dengan demikian, hasil frontend aplikasi Campus Service dinyatakan berjalan dengan baik dan siap '
        'digunakan sesuai kebutuhan pengaduan dan pemeliharaan fasilitas kampus.')

    doc.save(OUT_DOCX)
    print('SAVED:', OUT_DOCX)


if __name__ == '__main__':
    build()
