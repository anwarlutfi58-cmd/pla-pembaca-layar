import 'dart:async';

import 'package:flutter/material.dart';

import '../services/reader_channel.dart';

/// Pengatur waktu (ekstensi): hitung mundur, selesai diucapkan.
class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  final TextEditingController _minutes = TextEditingController(text: '5');
  Timer? _timer;
  int _remaining = 0;
  String _status = 'Belum berjalan.';

  @override
  void dispose() {
    _timer?.cancel();
    _minutes.dispose();
    super.dispose();
  }

  void _start() {
    final int m = int.tryParse(_minutes.text.trim()) ?? 0;
    if (m <= 0) {
      setState(() => _status = 'Isi menit yang benar.');
      return;
    }
    _timer?.cancel();
    setState(() {
      _remaining = m * 60;
      _status = 'Berjalan: $m menit.';
    });
    ReaderChannel.speak('Pengatur waktu $m menit dimulai.');
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _remaining--);
      if (_remaining <= 0) {
        t.cancel();
        setState(() => _status = 'Selesai.');
        ReaderChannel.testSound('notify');
        ReaderChannel.speak('Pengatur waktu selesai.');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengatur waktu')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _minutes,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Menit'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _start,
            child: const Text('Mulai'),
          ),
          ElevatedButton(
            onPressed: () {
              _timer?.cancel();
              setState(() => _status = 'Dibatalkan.');
            },
            child: const Text('Batal'),
          ),
          ListTile(
            title: Text(_status),
            subtitle: Text('Sisa detik: $_remaining'),
          ),
        ],
      ),
    );
  }
}
