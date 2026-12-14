<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('laporan', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->restrictOnDelete();
            $table->foreignId('fasilitas_id')->constrained('fasilitas')->restrictOnDelete();
            $table->foreignId('kategori_id')->constrained('kategori_kerusakan')->restrictOnDelete();
            $table->string('judul', 150);
            $table->text('deskripsi');
            $table->enum('status', ['Menunggu', 'Diverifikasi', 'Diproses', 'Selesai', 'Ditolak'])
                ->default('Menunggu');
            $table->timestamps();

            $table->index('status');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('laporan');
    }
};
