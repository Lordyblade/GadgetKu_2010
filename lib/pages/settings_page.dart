
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:gadgetku_2010/providers/settings_provider.dart';
import 'package:gadgetku_2010/services/auth_service.dart';
import 'package:gadgetku_2010/providers/favorite_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _logout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar dari Akun?'),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun GadgetKu?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;

    try {
      await AuthService().logout();

      if (!context.mounted) return;

      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal keluar dari akun. Silakan coba lagi.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final settingsProvider = context.watch<SettingsProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    final storedName = user?.displayName?.trim() ?? '';
    final displayName = storedName.isNotEmpty
        ? storedName
        : 'Pengguna GadgetKu';

    final email = user?.email ?? '-';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Akun & Pengaturan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            // Header profil
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 20,
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: colorScheme.primaryContainer,
                    child: Text(
                      displayName.substring(0, 1).toUpperCase(),
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    displayName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    email,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Akun aktif',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Pengaturan aplikasi
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text(
                'PENGATURAN APLIKASI',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),

            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Mode Gelap'),
              subtitle: const Text('Mengubah tema tampilan aplikasi'),
              value: settingsProvider.isDarkMode,
              onChanged: (value) {
                context.read<SettingsProvider>().setDarkMode(value);
              },
            ),

            SwitchListTile(
              secondary: const Icon(Icons.grid_view_rounded),
              title: const Text('Tampilan Grid'),
              subtitle: Text(
                settingsProvider.isGridView
                    ? 'Produk ditampilkan dalam dua kolom'
                    : 'Produk ditampilkan dalam bentuk daftar',
              ),
              value: settingsProvider.isGridView,
              onChanged: (_) {
                context.read<SettingsProvider>().toggleView();
              },
            ),

            const Divider(height: 1),

            // Pengelolaan favorit
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 2, 2, 2),
            ),

            ListTile(
              leading: Icon(
                Icons.delete_sweep_outlined,
                color: colorScheme.error,
              ),
              title: Text(
                'Hapus Semua Favorit',
                style: TextStyle(
                  color: colorScheme.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: const Text(
                'Menghapus seluruh produk dari daftar favorit',
              ),
              onTap: () => _deleteAllFavorites(context),
            ),

            const Divider(height: 1),

            // Tentang aplikasi
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
              child: Text(
                'TENTANG APLIKASI',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),

            ListTile(
               leading: Image.asset(
                'assets/images/logo_gadgetku.png',
                width: 32,
                height: 32,
                fit: BoxFit.contain,
              ),
              title: const Text(
                'GadgetKu 2010',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              subtitle: const Text('Versi 1.0.0'),
            ),

            const Divider(height: 1),

            const SizedBox(height: 8),

            // Logout
            ListTile(
              leading: Icon(
                Icons.logout_rounded,
                color: colorScheme.error,
              ),
              title: Text(
                'Keluar',
                style: TextStyle(
                  color: colorScheme.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () => _logout(context),
            ),
          ],
        ),
      ),
    );
  }

    Future<void> _deleteAllFavorites(BuildContext context) async {
    final favoriteProvider = context.read<FavoriteProvider>();

    if (favoriteProvider.favoriteCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada produk favorit untuk dihapus.'),
        ),
      );
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Semua Favorit?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus '
            '${favoriteProvider.favoriteCount} produk dari daftar favorit? '
            'Tindakan ini tidak dapat dibatalkan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus Semua'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !context.mounted) return;

    try {
      await favoriteProvider.removeAllFavorites();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua produk favorit berhasil dihapus.'),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menghapus semua favorit. Silakan coba lagi.'),
        ),
      );
    }
  }

}