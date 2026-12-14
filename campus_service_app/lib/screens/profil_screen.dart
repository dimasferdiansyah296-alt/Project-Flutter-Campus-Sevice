import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/snack.dart';
import 'login_screen.dart';

/// Layar profil pengguna: lihat dan perbarui data profil serta kata sandi.
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  bool _menyimpan = false;

  Future<void> _ubahProfil() async {
    final auth = context.read<AuthProvider>();
    final user = auth.user!;

    final namaController = TextEditingController(text: user.nama);
    final emailController = TextEditingController(text: user.email);
    final nimController = TextEditingController(text: user.nim ?? '');
    final passwordController = TextEditingController();
    final konfirmasiController = TextEditingController();
    final picker = ImagePicker();

    Uint8List? fotoBytes;
    String? fotoNama;

    final disimpan = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Ubah Profil',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 16),
                    Center(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                            backgroundImage: fotoBytes != null
                                ? MemoryImage(fotoBytes!)
                                : (user.urlFotoProfil.isNotEmpty
                                    ? NetworkImage(user.urlFotoProfil)
                                    : null),
                            child: fotoBytes == null && user.urlFotoProfil.isEmpty
                                ? Text(user.inisial,
                                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800))
                                : null,
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              final hasil =
                                  await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
                              if (hasil == null) return;
                              final bytes = await hasil.readAsBytes();
                              setSheetState(() {
                                fotoBytes = bytes;
                                fotoNama = hasil.name;
                              });
                            },
                            icon: const Icon(Icons.photo_camera_outlined, size: 18),
                            label: const Text('Ganti Foto Profil'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: namaController,
                      decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    if (!user.isAdmin) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: nimController,
                        decoration: const InputDecoration(labelText: 'NIM'),
                      ),
                    ],
                    const SizedBox(height: 18),
                    const Text('Ganti Kata Sandi (opsional)',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    const SizedBox(height: 10),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Kata Sandi Baru',
                        helperText: 'Biarkan kosong bila tidak ingin mengubah.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: konfirmasiController,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Konfirmasi Kata Sandi Baru'),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => Navigator.pop(sheetContext, true),
                      child: const Text('Simpan Perubahan'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (disimpan != true) return;

    if (passwordController.text.isNotEmpty &&
        passwordController.text != konfirmasiController.text) {
      if (!mounted) return;
      showSnack(context, 'Konfirmasi kata sandi tidak sama.', error: true);
      return;
    }

    setState(() => _menyimpan = true);
    try {
      final updated = await ApiService.instance.updateProfile(
        nama: namaController.text.trim(),
        email: emailController.text.trim(),
        nim: user.isAdmin ? null : nimController.text.trim(),
        password: passwordController.text.isEmpty ? null : passwordController.text,
        konfirmasiPassword: passwordController.text.isEmpty ? null : konfirmasiController.text,
        fotoProfil: fotoBytes == null
            ? null
            : UploadFile(fotoBytes!, filename: fotoNama ?? 'foto_profil.jpg', mimeType: 'image/jpeg'),
      );
      if (!mounted) return;
      context.read<AuthProvider>().setUser(updated);
      showSnack(context, 'Profil berhasil diperbarui.');
    } on ApiException catch (error) {
      if (!mounted) return;
      showSnack(context, error.message, error: true);
    } catch (_) {
      if (!mounted) return;
      showSnack(context, 'Gagal memperbarui profil.', error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  Future<void> _keluar() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (konfirmasi != true) return;

    if (!mounted) return;
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
              children: [
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 46,
                        backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                        backgroundImage: user.urlFotoProfil.isNotEmpty
                            ? NetworkImage(user.urlFotoProfil)
                            : null,
                        child: user.urlFotoProfil.isEmpty
                            ? Text(user.inisial,
                                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800))
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Text(user.nama,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          user.isAdmin ? 'Admin' : 'Mahasiswa',
                          style: const TextStyle(
                              color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Column(
                    children: [
                      _baris(Icons.person_outline, 'Nama Lengkap', user.nama),
                      const Divider(height: 1),
                      _baris(Icons.mail_outline, 'Email', user.email),
                      if (user.nim != null) ...[
                        const Divider(height: 1),
                        _baris(Icons.badge_outlined, 'NIM', user.nim!),
                      ],
                      const Divider(height: 1),
                      _baris(Icons.verified_user_outlined, 'Peran', user.isAdmin ? 'Admin' : 'User'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _menyimpan ? null : _ubahProfil,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Ubah Profil'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: AppTheme.danger,
                    side: const BorderSide(color: AppTheme.danger),
                  ),
                  onPressed: _keluar,
                  icon: const Icon(Icons.logout),
                  label: const Text('Keluar'),
                ),
              ],
            ),
    );
  }

  Widget _baris(IconData icon, String label, String nilai) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primary),
      title: Text(label, style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600)),
      subtitle: Text(nilai,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: Colors.black87)),
    );
  }
}
