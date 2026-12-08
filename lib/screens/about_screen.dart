import 'package:flutter/material.dart';

/// Layar Tentang: identitas aplikasi, catatan teknis yang jujur,
/// dan sumber riset CSR.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentang'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Text(
            'PLA Pembaca Layar',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Versi 1.0.0',
            style: TextStyle(fontSize: 17),
          ),
          const SizedBox(height: 24),
          Text(
            'Apa ini?',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'PLA Pembaca Layar adalah aplikasi pembaca layar (screen '
            'reader) untuk Android. Aplikasi ini membacakan isi layar '
            'dengan suara, supaya pengguna tunanetra bisa memakai HP '
            'tanpa melihat layar. Cara memakainya meniru CSR '
            '(Commentary Screen Reader / Jieshuo): ringan dan cepat, '
            'bukan seperti TalkBack yang terasa lambat.',
            style: TextStyle(fontSize: 17, height: 1.6),
          ),
          const SizedBox(height: 24),
          Text(
            'Catatan teknis yang jujur',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Inti pembaca layar tidak bisa dibuat murni dengan Dart. '
            'Yang membaca layar adalah layanan native Android '
            '(AccessibilityService, ditulis dengan Kotlin) yang membaca '
            'elemen layar lewat AccessibilityNodeInfo. Dart/Flutter '
            'dipakai untuk tampilan aplikasi, pengaturan, dan kendali. '
            'Keduanya dihubungkan lewat MethodChannel.',
            style: TextStyle(fontSize: 17, height: 1.6),
          ),
          const SizedBox(height: 24),
          Text(
            'Sumber riset CSR',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Panduan pengguna Commentary Screen Reader (Groups.io): '
            'daftar gerakan, menu utama, menu global, menu aksi, dan '
            'pengaturan TTS.\n'
            'Accessible Android: "Switching from TalkBack to Jieshuo", '
            '"Comparing TalkBack and Jieshuo", dan "Scenario-Adaptive '
            'TTS Configurations in Jieshuo Screen Reader".\n'
            'Sumber lengkap tercantum di README proyek.',
            style: TextStyle(fontSize: 17, height: 1.6),
          ),
          const SizedBox(height: 24),
          Text(
            'Batasan',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Butuh izin aksesibilitas. Beberapa aplikasi memblokir '
            'layanan aksesibilitas, sehingga isinya tidak bisa dibaca. '
            'OCR dan terjemahan otomatis belum tersedia di versi ini.',
            style: TextStyle(fontSize: 17, height: 1.6),
          ),
        ],
      ),
    );
  }
}
