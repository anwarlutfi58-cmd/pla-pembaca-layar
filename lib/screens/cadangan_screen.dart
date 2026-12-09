import 'package:flutter/material.dart';

import '../models/reader_settings.dart';
import '../services/reader_channel.dart';
import 'settings_apply.dart';

/// Pencadangan dan pemulihan: ekspor seluruh pengaturan ke
/// berkas JSON nyata dan impor kembali dari berkas.
class CadanganScreen extends StatefulWidget {
  const CadanganScreen({super.key});

  @override
  State<CadanganScreen> createState() => _CadanganScreenState();
}

class _CadanganScreenState extends State<CadanganScreen> {
  String _status = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pencadangan dan pemulihan')),
      body: ListView(
        children: <Widget>[
          ListTile(
            title: const Text('Ekspor pengaturan'),
            subtitle: const Text('Simpan ke berkas JSON.'),
            onTap: () async {
              final bool ok = await ReaderChannel.backupExport();
              if (mounted) {
                setState(() => _status =
                    ok ? 'Pengaturan diekspor.' : 'Ekspor dibatalkan.');
              }
            },
          ),
          ListTile(
            title: const Text('Impor pengaturan'),
            subtitle: const Text('Pulihkan dari berkas JSON.'),
            onTap: () async {
              final bool ok = await ReaderChannel.backupImport();
              if (ok) {
                await applySettings(await ReaderSettings.load());
              }
              if (mounted) {
                setState(() => _status = ok
                    ? 'Pengaturan dipulihkan.'
                    : 'Impor dibatalkan.');
              }
            },
          ),
          if (_status.isNotEmpty) ListTile(title: Text(_status)),
        ],
      ),
    );
  }
}
