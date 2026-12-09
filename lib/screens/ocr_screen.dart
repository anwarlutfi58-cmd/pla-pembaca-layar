import 'package:flutter/material.dart';

import '../services/reader_channel.dart';

/// OCR: pilih gambar dari penyimpanan, teksnya dikenali di
/// perangkat dengan ML Kit Text Recognition dan diucapkan.
class OcrScreen extends StatefulWidget {
  const OcrScreen({super.key});

  @override
  State<OcrScreen> createState() => _OcrScreenState();
}

class _OcrScreenState extends State<OcrScreen> {
  String _text = 'Belum ada hasil.';
  bool _busy = false;

  Future<void> _pick() async {
    setState(() => _busy = true);
    final String? text = await ReaderChannel.ocrPickImage();
    if (mounted) {
      setState(() {
        _busy = false;
        _text = (text == null || text.isEmpty)
            ? 'Tidak ada teks yang dikenali.'
            : text;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('OCR')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          ElevatedButton(
            onPressed: _busy ? null : _pick,
            child: const Text('Pilih gambar'),
          ),
          const SizedBox(height: 12),
          Text(_text),
        ],
      ),
    );
  }
}
