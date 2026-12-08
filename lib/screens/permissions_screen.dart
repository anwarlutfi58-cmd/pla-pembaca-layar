import 'package:flutter/material.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';

/// Layar "Izin & Kenapa Diperlukan" (pengungkapan jelas / prominent
/// disclosure, sesuai kebijakan Play Store untuk aplikasi yang memakai
/// Accessibility API).
///
/// Layar ini muncul saat pertama kali aplikasi dibuka, SEBELUM layanan
/// diaktifkan. Tiap izin cukup ditulis singkat satu baris penjelasannya
/// — tanpa kotak centang per izin — dan di bawah cukup SATU tombol
/// "Saya Mengerti & Lanjutkan". Persetujuan disimpan di
/// [ReaderSettings.disclosureAccepted].
///
/// Layar yang sama bisa dibuka lagi dari layar Tentang untuk dibaca
/// ulang (mode tinjau: tombolnya menjadi "Tutup").
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({
    super.key,
    required this.settings,
    required this.firstRun,
    required this.onAccepted,
  });

  final ReaderSettings settings;

  /// Benar bila ini pembukaan pertama (wajib disetujui untuk lanjut).
  final bool firstRun;

  /// Dipanggil sesudah pengguna menyetujui semua izin.
  final VoidCallback onAccepted;

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionItem {
  const _PermissionItem({
    required this.title,
    required this.line,
  });

  final String title;

  /// Satu baris pendek penjelasan izin ini.
  final String line;
}

const List<_PermissionItem> _permissions = <_PermissionItem>[
  _PermissionItem(
    title: '1. Layanan Aksesibilitas',
    line: 'Membaca elemen layar untuk dibacakan, tanpa merekam atau '
        'mengirim data.',
  ),
  _PermissionItem(
    title: '2. Pengecualian Optimasi Baterai',
    line: 'Supaya sistem tidak mematikan layanan saat menghemat baterai.',
  ),
  _PermissionItem(
    title: '3. Notifikasi Tetap (Layanan Latar Depan)',
    line: 'Penanda layanan hidup di bilah notifikasi.',
  ),
  _PermissionItem(
    title: '4. Suara (Text-to-Speech / TTS)',
    line: 'Membacakan layar dengan mesin suara di HP ini.',
  ),
  _PermissionItem(
    title: '5. Mulai Saat HP Dinyalakan',
    line: 'Memeriksa layanan lagi sesudah HP dinyalakan ulang.',
  ),
  _PermissionItem(
    title: '6. Mikrofon (hanya bila memakai Dikte Suara)',
    line: 'Hanya dipakai saat Dikte Suara, tidak merekam.',
  ),
  _PermissionItem(
    title: '7. Internet (hanya untuk unduh model terjemahan)',
    line: 'Hanya untuk mengunduh model bahasa terjemahan.',
  ),
];

class _PermissionsScreenState extends State<PermissionsScreen> {
  Future<void> _accept() async {
    widget.settings.disclosureAccepted = true;
    await widget.settings.save();
    widget.onAccepted();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Izin & Kenapa Diperlukan'),
        automaticallyImplyLeading: !widget.firstRun,
      ),
      body: Semantics(
        label: 'Layar izin dan kenapa diperlukan',
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            Text(
              'Sebelum memakai PLA Pembaca Layar, baca dulu izin yang '
              'dipakai aplikasi ini dan kenapa diperlukan.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Aplikasi ini tidak mengumpulkan, merekam, atau mengirim '
              'data pengguna ke mana pun.',
              style: TextStyle(fontSize: 17, height: 1.6),
            ),
            const SizedBox(height: 16),
            for (final _PermissionItem item in _permissions)
              _PermissionCard(item: item),
            const SizedBox(height: 20),
            if (widget.firstRun)
              ElevatedButton(
                onPressed: _accept,
                child: const Text('Saya Mengerti & Lanjutkan'),
              )
            else
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('Tutup'),
              ),
            const SizedBox(height: 24),
            const Text(
              'Layanan Aksesibilitas hanya bisa diaktifkan oleh pengguna '
              'sendiri di Pengaturan Aksesibilitas.',
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.item,
  });

  final _PermissionItem item;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${item.title}. ${item.line}',
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                item.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                item.line,
                style: const TextStyle(fontSize: 17, height: 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
