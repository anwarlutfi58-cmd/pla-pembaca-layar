import 'package:flutter/material.dart';

import '../services/reader_channel.dart';

/// Asisten suara: perintah suara nyata lewat SpeechRecognizer
/// layanan (baca layar, kembali, beranda, jam, gulir, salin,
/// berhenti, notifikasi, menu, aplikasi terakhir).
class AsistenScreen extends StatelessWidget {
  const AsistenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Asisten suara')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const Text(
            'Ketuk tombol lalu ucapkan perintah, misalnya: '
            'baca layar, kembali, beranda, jam, gulir ke bawah, '
            'salin, berhenti, notifikasi, menu, aplikasi terakhir.',
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => ReaderChannel.startVoiceAssistant(),
            child: const Text('Mulai mendengarkan'),
          ),
        ],
      ),
    );
  }
}
