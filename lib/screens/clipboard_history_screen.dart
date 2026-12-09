import 'package:flutter/material.dart';

import '../services/reader_channel.dart';

/// Riwayat papan klip: daftar salinan yang sama dengan menu
/// gestur bawah-kiri. Ketuk salinan untuk menyalinnya kembali,
/// tombol hapus per baris, dan hapus semua di atas.
class ClipboardHistoryScreen extends StatefulWidget {
  const ClipboardHistoryScreen({super.key});

  @override
  State<ClipboardHistoryScreen> createState() =>
      _ClipboardHistoryScreenState();
}

class _ClipboardHistoryScreenState extends State<ClipboardHistoryScreen> {
  List<String> _items = <String>[];
  String _status = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final List<String> items = await ReaderChannel.getClipHistory();
    if (mounted) {
      setState(() => _items = items);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat papan klip'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Hapus semua',
            onPressed: () async {
              await ReaderChannel.clearClipHistory();
              await _load();
              if (mounted) {
                setState(() => _status = 'Semua salinan dihapus.');
              }
            },
          ),
        ],
      ),
      body: ListView(
        children: <Widget>[
          if (_status.isNotEmpty)
            ListTile(title: Text(_status)),
          if (_items.isEmpty)
            const ListTile(title: Text('Belum ada salinan.')),
          for (int i = 0; i < _items.length; i++)
            ListTile(
              title: Text(
                _items[i].replaceAll('\n', ' '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                tooltip: 'Hapus salinan ini',
                onPressed: () async {
                  await ReaderChannel.deleteClipItem(i);
                  await _load();
                },
              ),
              onTap: () async {
                final bool ok = await ReaderChannel.copyClipItem(i);
                if (mounted) {
                  setState(() => _status =
                      ok ? 'Disalin ke papan klip.' : 'Gagal menyalin.');
                }
                await _load();
              },
            ),
        ],
      ),
    );
  }
}
