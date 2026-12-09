import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/reader_settings.dart';
import '../services/reader_channel.dart';
import 'settings_apply.dart';

/// Kelola data: hapus data nyata aplikasi (riwayat papan klip,
/// suara impor, kamus, penyaring kata, profil).
class DataScreen extends StatelessWidget {
  const DataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola data')),
      body: ListView(
        children: <Widget>[
          ListTile(
            title: const Text('Hapus riwayat papan klip'),
            onTap: () async {
              await ReaderChannel.clearClipHistory();
              await ReaderChannel.speak('Riwayat papan klip dihapus.');
            },
          ),
          ListTile(
            title: const Text('Hapus suara impor'),
            onTap: () async {
              await ReaderChannel.clearCustomSounds();
              await ReaderChannel.speak('Suara impor dihapus.');
            },
          ),
          ListTile(
            title: const Text('Hapus kamus'),
            onTap: () async {
              final ReaderSettings settings =
                  await ReaderSettings.load();
              settings.dictionaryJson = '';
              await settings.save();
              await applySettings(settings);
              await ReaderChannel.speak('Kamus dihapus.');
            },
          ),
          ListTile(
            title: const Text('Hapus penyaring kata'),
            onTap: () async {
              final ReaderSettings settings =
                  await ReaderSettings.load();
              settings.filterWordsJson = '';
              await settings.save();
              await applySettings(settings);
              await ReaderChannel.speak('Penyaring kata dihapus.');
            },
          ),
          ListTile(
            title: const Text('Hapus semua profil'),
            onTap: () async {
              final SharedPreferences prefs =
                  await SharedPreferences.getInstance();
              for (final String k in prefs.getKeys().toList()) {
                if (k.startsWith('profile_')) {
                  await prefs.remove(k);
                }
              }
              await prefs.remove('profiles_index');
              await ReaderChannel.speak('Semua profil dihapus.');
            },
          ),
        ],
      ),
    );
  }
}
