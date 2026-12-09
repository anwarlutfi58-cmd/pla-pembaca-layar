import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/about_screen.dart';
import 'package:pla_pembaca_layar/screens/ai_model_screen.dart';
import 'package:pla_pembaca_layar/screens/asisten_screen.dart';
import 'package:pla_pembaca_layar/screens/cadangan_screen.dart';
import 'package:pla_pembaca_layar/screens/clipboard_history_screen.dart';
import 'package:pla_pembaca_layar/screens/data_screen.dart';
import 'package:pla_pembaca_layar/screens/jadwal_screen.dart';
import 'package:pla_pembaca_layar/screens/kalkulator_screen.dart';
import 'package:pla_pembaca_layar/screens/menu_pengaturan_screen.dart';
import 'package:pla_pembaca_layar/screens/ocr_screen.dart';
import 'package:pla_pembaca_layar/screens/profil_screen.dart';
import 'package:pla_pembaca_layar/screens/timer_screen.dart';
import 'package:pla_pembaca_layar/screens/action_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/permissions_screen.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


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
      title: 'Lanjutan',
      children: <Widget>[
        const JieshuoGroupTitle('Latar'),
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
          title: 'Segarkan',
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
        const JieshuoGroupTitle('Lanjutan'),
        JieshuoRow(
          title: 'Gunakan item daftar untuk berpindah',
          subtitle: 'Hanya berpindah antar butir daftar.',
          checked: widget.settings.listItemNavigation,
          onChecked: (bool value) {
            widget.settings.listItemNavigation = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Jelajahi lebih banyak fokus',
          subtitle: 'Nyalakan atau matikan sesuai kebutuhan.',
          checked: widget.settings.exploreMoreFocus,
          onChecked: (bool value) {
            widget.settings.exploreMoreFocus = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Mode kecepatan',
          subtitle: 'Perangkat yang didukung merespons lebih cepat.',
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
          subtitle: 'Jeda hening sebelum membacakan elemen pertama sesudah loop.',
          checked: widget.settings.emptyPromptBeforeLoop,
          onChecked: (bool value) {
            widget.settings.emptyPromptBeforeLoop = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gunakan penjelajahan web default baru',
          subtitle: 'Penelusuran halaman web yang lebih cepat.',
          checked: widget.settings.newWebNavigation,
          onChecked: (bool value) {
            widget.settings.newWebNavigation = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gulir halaman secara otomatis',
          subtitle: 'Gulir otomatis ke halaman berikutnya.',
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
          subtitle: 'Bacakan elemen menurut objeknya, bukan urutan layar.',
          checked: widget.settings.objectExploreMode,
          onChecked: (bool value) {
            widget.settings.objectExploreMode = value;
            _save();
          },
        ),
        const JieshuoGroupTitle('Alat lanjutan'),
        JieshuoRow(
          title: 'Pengaturan menu',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const MenuPengaturanScreen(),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'OCR',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const OcrScreen(),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Asisten suara',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const AsistenScreen(),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Model AI',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const AiModelScreen(),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Jadwal tugas',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const JadwalScreen(),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Profil',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const ProfilScreen(),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Kelola data',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const DataScreen(),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Pencadangan dan pemulihan',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const CadanganScreen(),
              ),
            );
          },
        ),
      ],
    );
  }
}
