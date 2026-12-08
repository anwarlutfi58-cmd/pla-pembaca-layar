import 'package:flutter/material.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/gestures_screen.dart';
import 'package:pla_pembaca_layar/screens/help_screen.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Layar "Pengaturan umum", meniru layar yang sama di Jieshuo:
/// baris judul + nilai di bawahnya, kotak centang di kanan.
class GeneralSettingsScreen extends StatefulWidget {
  const GeneralSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<GeneralSettingsScreen> createState() => _GeneralSettingsScreenState();
}

class _GeneralSettingsScreenState extends State<GeneralSettingsScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _save() async {
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _editRate() async {
    final double? next = await showNumberEditor(
      context,
      title: 'Kecepatan teks ke ucapan',
      current: settings.rate,
      min: 0.5,
      max: 2.0,
      divisions: 15,
      format: (double value) => '${(value * 100).round()}',
    );
    if (next != null) {
      settings.rate = next;
      await _save();
    }
  }

  Future<void> _editVolume() async {
    final double? next = await showNumberEditor(
      context,
      title: 'Volume teks ke ucapan',
      current: settings.volume,
      min: 0.1,
      max: 1.0,
      divisions: 9,
      format: (double value) => '${(value * 100).round()}',
    );
    if (next != null) {
      settings.volume = next;
      await _save();
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Pengaturan umum',
      children: <Widget>[
        JieshuoRow(
          title: 'Panduan',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const HelpScreen(),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Kecepatan teks ke ucapan:',
          value: '${settings.ratePercent}',
          onTap: _editRate,
        ),
        JieshuoRow(
          title: 'Volume teks ke ucapan:',
          value: '${settings.volumePercent}',
          onTap: _editVolume,
        ),
        JieshuoRow(
          title: 'Baca petunjuk penggunaan:',
          checked: settings.readHints,
          onChecked: (bool value) {
            settings.readHints = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Baca daftar item:',
          checked: settings.readListItems,
          onChecked: (bool value) {
            settings.readListItems = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Baca pemberitahuan dari panel pemberitahuan:',
          checked: settings.autoReadNotifications,
          onChecked: (bool value) {
            settings.autoReadNotifications = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gunakan gerakan ke kiri atau ke kanan:',
          subtitle: 'Ketika menggunakan tema gerakan standar, mengubah '
              'fokus dengan mengusap ke kiri-kanan, jalankan fungsi '
              'pintas dengan mengusap ke atas-bawah.',
          checked: settings.invertGestures,
          onChecked: (bool value) {
            settings.invertGestures = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Menggunakan gerakan yang dibuat:',
          subtitle: 'Gerakan bawaan CSR yang dipakai aplikasi ini. '
              'Lihat daftar lengkapnya di Pengaturan gerakan yang dibuat.',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const GesturesScreen(),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Pengaturan gerakan yang dibuat',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const GesturesScreen(),
              ),
            );
          },
        ),
      ],
    );
  }
}
