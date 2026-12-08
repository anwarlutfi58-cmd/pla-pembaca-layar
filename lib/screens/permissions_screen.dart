import 'package:flutter/material.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';

/// Layar "Izin & Kenapa Diperlukan" (pengungkapan jelas / prominent
/// disclosure, sesuai kebijakan Play Store untuk aplikasi yang memakai
/// Accessibility API).
///
/// Layar ini muncul saat pertama kali aplikasi dibuka, SEBELUM layanan
/// diaktifkan. Setiap izin dijelaskan dengan bahasa yang jelas, dan
/// pengguna harus mengetuk "Saya Mengerti" pada tiap izin sebelum tombol
/// "Saya Mengerti Semua & Lanjutkan" bisa ditekan. Persetujuan disimpan
/// di [ReaderSettings.disclosureAccepted].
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
    required this.why,
    required this.dataNote,
  });

  final String title;
  final String why;
  final String dataNote;
}

const List<_PermissionItem> _permissions = <_PermissionItem>[
  _PermissionItem(
    title: '1. Layanan Aksesibilitas',
    why: 'Supaya aplikasi bisa membaca elemen layar — tombol, teks, dan '
        'menu — lalu membacakannya dengan suara untuk pengguna tunanetra. '
        'Tanpa izin ini aplikasi tidak bisa membaca layar sama sekali.',
    dataNote: 'Tidak merekam layar. Tidak mengambil tangkapan layar. '
        'Tidak mengirim isi layar ke mana pun. Semua dibaca di HP ini saja.',
  ),
  _PermissionItem(
    title: '2. Pengecualian Optimasi Baterai',
    why: 'Supaya sistem Android tidak mematikan layanan pembaca layar '
        'saat HP menghemat baterai atau saat layar lama mati. Pembaca '
        'layar yang sering mati sendiri itu kacau, karena pengguna '
        'tiba-tiba tidak bisa memakai HP.',
    dataNote: 'Tidak mengumpulkan data. Hanya meminta sistem untuk tidak '
        'mematikan layanan ini.',
  ),
  _PermissionItem(
    title: '3. Notifikasi Tetap (Layanan Latar Depan)',
    why: 'Supaya layanan tetap hidup di latar belakang dan terlihat di '
        'bilah notifikasi sebagai "PLA Pembaca Layar aktif". Notifikasi '
        'ini yang membuat sistem tidak mudah mematikan layanan.',
    dataNote: 'Notifikasi ini hanya penanda layanan hidup. Isinya tidak '
        'berisi data pribadi.',
  ),
  _PermissionItem(
    title: '4. Suara (Text-to-Speech / TTS)',
    why: 'Supaya aplikasi bisa membacakan layar dengan suara memakai '
        'mesin suara yang sudah ada di HP (mesin suara sistem). Kecepatan, '
        'nada, dan bahasa suara bisa diatur di Pengaturan.',
    dataNote: 'Suara dihasilkan di HP ini saja. Tidak ada suara atau teks '
        'yang dikirim ke internet.',
  ),
  _PermissionItem(
    title: '5. Mulai Saat HP Dinyalakan',
    why: 'Supaya layanan diperiksa dan dihidupkan lagi sesudah HP '
        'dinyalakan ulang, bila layanan sebelumnya sudah diaktifkan. '
        'Tanpa ini, pengguna harus mengaktifkan layanan sendiri setiap '
        'kali HP dinyalakan ulang.',
    dataNote: 'Hanya memeriksa apakah layanan masih aktif. Tidak '
        'mengumpulkan data.',
  ),
  _PermissionItem(
    title: '6. Mikrofon (hanya bila memakai Dikte Suara)',
    why: 'Supaya gerakan "Dikte suara" bisa mendengarkan suara pengguna '
        'dan membacakan hasil yang dikenali. Izin ini hanya diminta saat '
        'Dikte Suara pertama kali dipakai; tanpa memakainya, mikrofon '
        'tidak pernah dihidupkan.',
    dataNote: 'Suara dikenali oleh layanan pengenal suara sistem di HP '
        'ini. Aplikasi tidak merekam dan tidak menyimpan suara.',
  ),
  _PermissionItem(
    title: '7. Internet (hanya untuk unduh model terjemahan)',
    why: 'Supaya model bahasa terjemahan bisa diunduh saat pengguna '
        'memilih bahasa di layar Terjemahan. Sesudah model diunduh, '
        'terjemahan jalan offline tanpa internet.',
    dataNote: 'Hanya dipakai untuk mengunduh model bahasa. Isi layar dan '
        'suara tidak dikirim ke internet.',
  ),
];

class _PermissionsScreenState extends State<PermissionsScreen> {
  late final List<bool> _understood;

  @override
  void initState() {
    super.initState();
    _understood = List<bool>.filled(_permissions.length, false);
  }

  bool get _allUnderstood => _understood.every((bool v) => v);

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
              'Aplikasi ini TIDAK mengumpulkan, TIDAK merekam, dan TIDAK '
              'mengirim data pengguna ke mana pun. Semua pemrosesan '
              'dilakukan di HP ini saja. Penjelasan lengkap ada di dokumen '
              'Kebijakan Privasi dan Pernyataan Aksesibilitas di repositori '
              'proyek.',
              style: TextStyle(fontSize: 17, height: 1.6),
            ),
            const SizedBox(height: 16),
            for (int i = 0; i < _permissions.length; i++)
              _PermissionCard(
                item: _permissions[i],
                understood: _understood[i],
                onToggle: (bool value) {
                  setState(() {
                    _understood[i] = value;
                  });
                },
              ),
            const SizedBox(height: 20),
            if (widget.firstRun)
              ElevatedButton(
                onPressed: _allUnderstood ? _accept : null,
                child: const Text('Saya Mengerti Semua & Lanjutkan'),
              )
            else
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('Tutup'),
              ),
            if (widget.firstRun && !_allUnderstood) ...<Widget>[
              const SizedBox(height: 12),
              const Text(
                'Ketuk "Saya Mengerti" pada semua izin di atas untuk '
                'melanjutkan.',
                style: TextStyle(fontSize: 16),
              ),
            ],
            const SizedBox(height: 24),
            const Text(
              'Layanan Aksesibilitas hanya bisa diaktifkan oleh pengguna '
              'sendiri di Pengaturan Aksesibilitas. Aplikasi ini tidak '
              'bisa mengaktifkan layanannya sendiri.',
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
    required this.understood,
    required this.onToggle,
  });

  final _PermissionItem item;
  final bool understood;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${item.title}. ${item.why} ${item.dataNote}',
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
                item.why,
                style: const TextStyle(fontSize: 17, height: 1.6),
              ),
              const SizedBox(height: 8),
              Text(
                item.dataNote,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Checkbox(
                    value: understood,
                    onChanged: (bool? value) {
                      onToggle(value ?? false);
                    },
                    semanticLabel: 'Saya mengerti ${item.title}',
                  ),
                  const Expanded(
                    child: Text(
                      'Saya Mengerti',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
