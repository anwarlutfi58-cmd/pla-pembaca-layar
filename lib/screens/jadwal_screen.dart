import 'package:flutter/material.dart';

import '../services/reader_channel.dart';

/// Jadwal tugas: alarm nyata (AlarmManager) yang memicu
/// notifikasi + ucapan pada waktunya; daftar tugas bisa dibatalkan.
class JadwalScreen extends StatefulWidget {
  const JadwalScreen({super.key});

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  final TextEditingController _text = TextEditingController();
  final TextEditingController _minutes = TextEditingController(text: '10');
  List<Map<String, dynamic>> _tasks = <Map<String, dynamic>>[];
  String _status = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _text.dispose();
    _minutes.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final List<Map<String, dynamic>> tasks =
        await ReaderChannel.listTasks();
    if (mounted) {
      setState(() => _tasks = tasks);
    }
  }

  Future<void> _add() async {
    final int m = int.tryParse(_minutes.text.trim()) ?? 0;
    if (_text.text.trim().isEmpty || m <= 0) {
      setState(() => _status = 'Isi teks tugas dan menit yang benar.');
      return;
    }
    final int at = DateTime.now().millisecondsSinceEpoch + m * 60000;
    final bool ok = await ReaderChannel.scheduleTask(_text.text.trim(), at);
    setState(() => _status = ok ? 'Tugas dijadwalkan.' : 'Gagal menjadwalkan.');
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal tugas')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _text,
            decoration: const InputDecoration(labelText: 'Teks tugas'),
          ),
          TextField(
            controller: _minutes,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Berapa menit lagi'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _add, child: const Text('Jadwalkan')),
          if (_status.isNotEmpty) ListTile(title: Text(_status)),
          for (final Map<String, dynamic> t in _tasks)
            ListTile(
              title: Text(t['text']?.toString() ?? ''),
              subtitle: Text(
                DateTime.fromMillisecondsSinceEpoch(
                  (t['at'] as num?)?.toInt() ?? 0,
                ).toString(),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                tooltip: 'Batalkan tugas',
                onPressed: () async {
                  await ReaderChannel.cancelTask(
                    (t['id'] as num?)?.toInt() ?? -1,
                  );
                  await _load();
                },
              ),
            ),
        ],
      ),
    );
  }
}
