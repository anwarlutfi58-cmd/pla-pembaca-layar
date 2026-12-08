import 'package:flutter/material.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/permissions_screen.dart';

/// Layar Tentang: identitas aplikasi, catatan teknis yang jujur,
/// dan sumber riset CSR.
class AboutScreen extends StatelessWidget {
  const AboutScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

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
            'Izin yang dipakai dan kenapa',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Aplikasi ini memakai 5 hal: (1) Layanan Aksesibilitas — '
            'membaca elemen layar untuk dibacakan, tidak merekam dan '
            'tidak mengirim data; (2) Pengecualian Optimasi Baterai — '
            'supaya layanan tidak dimatikan sistem; (3) Notifikasi tetap '
            '— supaya layanan tetap hidup; (4) Suara (TTS) — memakai '
            'mesin suara sistem; (5) Mulai saat HP dinyalakan — supaya '
            'layanan diperiksa lagi sesudah restart. Penjelasan lengkap '
            'ada di layar "Izin & Kenapa Diperlukan", dan dokumen '
            'Kebijakan Privasi (PRIVACY_POLICY.md) serta Pernyataan '
            'Aksesibilitas (ACCESSIBILITY_DECLARATION.md) ada di repositori '
            'proyek.',
            style: TextStyle(fontSize: 17, height: 1.6),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) {
                    return PermissionsScreen(
                      settings: settings,
                      firstRun: false,
                      onAccepted: () {},
                    );
                  },
                ),
              );
              await onSettingsChanged();
            },
            child: const Text('Lihat Izin & Kenapa Diperlukan'),
          ),
          const SizedBox(height: 24),
          Text(
            'Masukan',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Masukan dan laporan masalah bisa disampaikan lewat '
            'repositori proyek PLA Pembaca Layar di GitHub '
            '(anwarlutfi58-cmd/pla-pembaca-layar). Belum ada alamat '
            'email pengembang; tombol "KIRIM MASUKAN" di Beranda membuka '
            'layar ini.',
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
