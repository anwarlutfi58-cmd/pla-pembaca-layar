import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/about_screen.dart';
import 'package:pla_pembaca_layar/screens/action_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/permissions_screen.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Layar "Pengaturan lanjutan": perlindungan latar belakang supaya
/// layanan tidak sering mati — status, pengecualian baterai, dan
/// penjelasan singkat.
class AdvancedSettingsScreen extends StatefulWidget {
  const AdvancedSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<AdvancedSettingsScreen> createState() =>
      _AdvancedSettingsScreenState();
}

class _AdvancedSettingsScreenState extends State<AdvancedSettingsScreen> {
  bool _serviceEnabled = false;
  bool _batteryExempt = false;
  bool _foregroundActive = false;
  bool _checking = true;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _refreshStatus();
  }

  Future<void> _refreshStatus() async {
    bool enabled = false;
    bool batteryExempt = false;
    bool foregroundActive = false;
    try {
      enabled = await ReaderChannel.isServiceEnabled();
      batteryExempt = await ReaderChannel.isBatteryExemptionGranted();
      final Map<String, dynamic> status = await ReaderChannel.getStatus();
      foregroundActive = status['foregroundActive'] as bool? ?? false;
    } on PlatformException {
      enabled = false;
    }
    if (mounted) {
      setState(() {
        _serviceEnabled = enabled;
        _batteryExempt = batteryExempt;
        _foregroundActive = foregroundActive;
        _checking = false;
      });
    }
  }

  Future<void> _requestBatteryExemption() async {
    try {
      await ReaderChannel.requestBatteryExemption();
      setState(() {
        _message = 'Pilih "Izinkan" pada dialog pengecualian baterai, '
            'supaya sistem tidak mematikan layanan.';
      });
    } on PlatformException {
      setState(() {
        _message = 'Tidak bisa membuka dialog baterai. Buka sendiri: '
            'Pengaturan, Baterai, PLA Pembaca Layar, lalu pilih '
            '"Tidak dioptimalkan".';
      });
    }
    await _refreshStatus();
  }

  Future<void> _save() async {
    await applySettings(widget.settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool protected =
        _serviceEnabled && _foregroundActive && _batteryExempt;
    return JieshuoPage(
      title: 'Pengaturan lanjutan',
      children: <Widget>[
        const JieshuoGroupTitle('Perlindungan latar belakang'),
        JieshuoRow(
          title: 'Layanan hidup:',
          value: _checking
              ? 'Memeriksa...'
              : _serviceEnabled
                  ? 'Ya'
                  : 'Tidak',
        ),
        JieshuoRow(
          title: 'Notifikasi tetap aktif:',
          value: _checking
              ? 'Memeriksa...'
              : _foregroundActive
                  ? 'Ya'
                  : 'Tidak',
        ),
        JieshuoRow(
          title: 'Pengecualian baterai:',
          value: _checking
              ? 'Memeriksa...'
              : _batteryExempt
                  ? 'Sudah diberikan'
                  : 'Belum diberikan',
        ),
        JieshuoRow(
          title: 'Minta pengecualian baterai',
          subtitle: 'Supaya sistem tidak mematikan layanan saat HP '
              'menghemat baterai.',
          onTap: _requestBatteryExemption,
        ),
        JieshuoRow(
          title: 'Periksa status lagi',
          onTap: _refreshStatus,
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            protected
                ? 'Perlindungan lengkap: layanan hidup, notifikasi tetap '
                    'aktif, dan pengecualian baterai sudah diberikan.'
                : 'Supaya layanan tidak sering mati sendiri, beri '
                    'pengecualian baterai, matikan penghemat baterai '
                    'untuk aplikasi ini, dan jangan hapus notifikasi '
                    'tetap "PLA Pembaca Layar aktif", karena notifikasi '
                    'itu yang menjaga layanan tetap berjalan. Sesudah HP '
                    'dinyalakan ulang, layanan yang sudah diaktifkan '
                    'akan diperiksa lagi oleh aplikasi.',
            style: const TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
        if (_message.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _message,
              style: const TextStyle(fontSize: 17, height: 1.5),
            ),
          ),
        const JieshuoGroupTitle('Pengaturan lanjutan'),
        JieshuoRow(
          title: 'Gunakan item daftar untuk berpindah',
          subtitle: 'Saat berpindah elemen, hanya berpindah antar butir '
              'daftar. Bila daftar tidak ditemukan, berpindah seperti '
              'biasa.',
          checked: widget.settings.listItemNavigation,
          onChecked: (bool value) {
            widget.settings.listItemNavigation = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Jelajahi lebih banyak fokus',
          subtitle: 'Anda dapat memilih untuk menyalakannya atau tidak, '
              'tergantung pada kebutuhan anda.',
          checked: widget.settings.exploreMoreFocus,
          onChecked: (bool value) {
            widget.settings.exploreMoreFocus = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Mode kecepatan',
          subtitle: 'Setelah diaktifkan, perangkat lunak yang didukung '
              'merespons lebih cepat. Jika Anda menemukan '
              'ketidakcocokan, Anda dapat menonaktifkan opsi ini.',
          checked: widget.settings.speedMode,
          onChecked: (bool value) {
            widget.settings.speedMode = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gunakan navigasi loop',
          subtitle: 'Saat mencapai elemen terakhir, kembali ke elemen '
              'pertama, dan sebaliknya.',
          checked: widget.settings.loopNavigation,
          onChecked: (bool value) {
            widget.settings.loopNavigation = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Menambahkan prompt kosong sebelum loop',
          subtitle: 'Jeda hening singkat sebelum membacakan elemen '
              'pertama sesudah loop, supaya jelas sudah kembali ke awal.',
          checked: widget.settings.emptyPromptBeforeLoop,
          onChecked: (bool value) {
            widget.settings.emptyPromptBeforeLoop = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gunakan penjelajahan web default baru',
          subtitle: 'Metode gerakan fokus halaman web baru dapat mendapat '
              'kecepatan penelusuran yang lebih cepat, tetapi juga dapat '
              'menyebabkan ketidakcocokan. Jika gerakan fokus halaman '
              'web tidak normal setelah digunakan, harap matikan opsi ini.',
          checked: widget.settings.newWebNavigation,
          onChecked: (bool value) {
            widget.settings.newWebNavigation = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gulir halaman secara otomatis',
          subtitle: 'Gulir secara otomatis ke halaman berikutnya ketika '
              'Anda mencapai akhir halaman.',
          checked: widget.settings.autoScrollPage,
          onChecked: (bool value) {
            widget.settings.autoScrollPage = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Pengalihan jendela otomatis',
          subtitle: 'Saat jendela baru dibuka, fokus langsung ke elemen '
              'pertama jendela itu.',
          checked: widget.settings.autoWindowSwitch,
          onChecked: (bool value) {
            widget.settings.autoWindowSwitch = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gunakan mode penelusuran object',
          subtitle: 'Bacakan elemen menurut objeknya (teks, gambar, '
              'tombol), bukan hanya menurut urutan layar.',
          checked: widget.settings.objectExploreMode,
          onChecked: (bool value) {
            widget.settings.objectExploreMode = value;
            _save();
          },
        ),
      ],
    );
  }
}

/// Layar "Plugin dan peralatan": peralatan yang sudah tersedia dan
/// benar-benar berfungsi lewat layanan.
class ToolsScreen extends StatelessWidget {
  const ToolsScreen({
    super.key,
    required this.settings,
  });

  final ReaderSettings settings;

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String failMessage,
  ) async {
    try {
      await action();
    } on PlatformException {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failMessage)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Plugin dan peralatan',
      children: <Widget>[
        JieshuoRow(
          title: 'Tes suara',
          subtitle: 'Bacakan kalimat contoh dengan pengaturan saat ini.',
          onTap: () => _run(
            context,
            () => ReaderChannel.speak(
              'Ini suara PLA Pembaca Layar. Kecepatan '
              '${settings.rate.toStringAsFixed(1)}.',
            ),
            'Suara belum bisa dites karena layanan belum aktif.',
          ),
        ),
        JieshuoRow(
          title: 'Baca seluruh layar',
          subtitle: 'Membacakan seluruh teks di layar yang sedang aktif.',
          onTap: () => _run(
            context,
            ReaderChannel.readCurrentScreen,
            'Layar belum bisa dibaca karena layanan belum aktif.',
          ),
        ),
        JieshuoRow(
          title: 'Baca jam dan baterai',
          subtitle: 'Membacakan jam dan sisa baterai saat ini.',
          onTap: () => _run(
            context,
            ReaderChannel.readStatus,
            'Jam dan baterai belum bisa dibaca karena layanan belum aktif.',
          ),
        ),
        JieshuoRow(
          title: 'Panel Panah',
          subtitle: 'Tombol panah besar di layar: atas, bawah, kiri, '
              'kanan, dan OK — untuk HP tanpa keyboard fisik.',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const DpadPanelScreen(),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Kembali',
          subtitle: 'Perintah kembali lewat layanan.',
          onTap: () => _run(
            context,
            ReaderChannel.goBack,
            'Perintah kembali gagal karena layanan belum aktif.',
          ),
        ),
        JieshuoRow(
          title: 'Beranda',
          subtitle: 'Kembali ke Beranda lewat layanan.',
          onTap: () => _run(
            context,
            ReaderChannel.goHome,
            'Perintah Beranda gagal karena layanan belum aktif.',
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Terjemahan lokal sudah tersedia: lihat "Unduh fitur '
            'tambahan" di Beranda untuk mengunduh model bahasa. OCR '
            '(membaca teks dari gambar) belum tersedia di versi ini.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
      ],
    );
  }
}

/// Layar jujur untuk menu yang fiturnya belum tersedia: menjelaskan
/// apa yang direncanakan, tanpa mengklaim sudah ada.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: title,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            description,
            style: const TextStyle(fontSize: 18, height: 1.6),
          ),
        ),
      ],
    );
  }
}

/// Layar "Pengaturan lainnya": bahasa suara, izin, dan setel ulang.
class OtherSettingsScreen extends StatefulWidget {
  const OtherSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<OtherSettingsScreen> createState() => _OtherSettingsScreenState();
}

class _OtherSettingsScreenState extends State<OtherSettingsScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _reset() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Setel ulang pengaturan'),
          content: const Text(
            'Semua pengaturan kembali ke nilai bawaan. Lanjutkan?',
            style: TextStyle(fontSize: 17),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Setel ulang'),
            ),
          ],
        );
      },
    );
    if (confirm != true) {
      return;
    }
    settings.applyDefaults();
    await settings.save();
    try {
      await ReaderChannel.setTtsEngine(settings.ttsEngine);
    } on PlatformException {
      // Layanan belum berjalan; pilihan mesin tersimpan.
    }
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengaturan sudah dikembalikan ke bawaan.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Pengaturan lainnya',
      children: <Widget>[
        const JieshuoGroupTitle('Bahasa suara utama'),
        ...ReaderSettings.languages.map(
          (String code) => JieshuoRow(
            title: ReaderSettings.languageLabels[code] ?? code,
            selected: settings.language == code,
            onTap: () async {
              settings.language = code;
              await settings.save();
              try {
                await ReaderChannel.setLanguage(code);
              } on PlatformException {
                // Layanan belum berjalan; pengaturan tersimpan.
              }
              await widget.onSettingsChanged();
              if (mounted) {
                setState(() {});
              }
            },
          ),
        ),
        JieshuoRow(
          title: 'Izin & Kenapa Diperlukan',
          subtitle: 'Lihat lagi penjelasan semua izin yang dipakai.',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => PermissionsScreen(
                  settings: settings,
                  firstRun: false,
                  onAccepted: () {},
                ),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Tentang aplikasi',
          subtitle: 'Versi, catatan teknis, dan sumber riset CSR.',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => AboutScreen(
                  settings: settings,
                  onSettingsChanged: widget.onSettingsChanged,
                ),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Setel ulang pengaturan',
          subtitle: 'Kembalikan semua pengaturan ke nilai bawaan.',
          onTap: _reset,
        ),
      ],
    );
  }
}
