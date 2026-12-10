import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gadgetku_2010/providers/settings_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pengaturan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Pengaturan tampilan
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(
                    settingsProvider.isDarkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                  ),
                  title: const Text(
                    'Mode Gelap',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    settingsProvider.isDarkMode
                        ? 'Tema gelap sedang aktif'
                        : 'Tema terang sedang aktif',
                  ),
                  value: settingsProvider.isDarkMode,
                  onChanged: (value) {
                    context.read<SettingsProvider>().setDarkMode(value);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
