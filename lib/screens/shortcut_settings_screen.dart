import 'package:flutter/material.dart';
import 'action_dialogs.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/gesture_theme.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/content_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';
import 'dpad_panel_screen.dart';


class ShortcutSettingsScreen extends StatefulWidget {
  const ShortcutSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ShortcutSettingsScreen> createState() =>
      _ShortcutSettingsScreenState();
}

class _ShortcutSettingsScreenState extends State<ShortcutSettingsScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _save() async {
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => screen,
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _pick({
    required String title,
    required List<String> options,
    required int current,
    required void Function(int value) setValue,
  }) async {
    final int? next = await showChoiceDialog(
      context,
      title: title,
      options: options,
      current: current,
    );
    if (next == null) {
      return;
    }
    setValue(next);
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Pengaturan tombol pintasan',
      children: <Widget>[
        JieshuoRow(
          title: 'Gunakan tombol volume sebagai tombol pintasan',
          subtitle: 'Tekan lama tombol volume untuk menjalankan berbagai '
              'operasi.',
          checked: settings.volumeShortcut,
          onChecked: (bool value) {
            settings.volumeShortcut = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Tampilkan panel volume ketika menyesuaikan',
          checked: settings.showVolumePanel,
          onChecked: (bool value) {
            settings.showVolumePanel = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Saat membaca teks panjang, tekan tombol volume',
          value: ReaderSettings.volumeDuringLongTextLabels[
              settings.volumeDuringLongText],
          onTap: () => _pick(
            title: 'Saat membaca teks panjang, tekan tombol volume',
            options: ReaderSettings.volumeDuringLongTextLabels,
            current: settings.volumeDuringLongText,
            setValue: (int value) => settings.volumeDuringLongText = value,
          ),
        ),
        JieshuoRow(
          title: 'Gunakan tombol volume untuk menggerakkan',
          subtitle: 'Tekan singkat tombol volume atas/bawah untuk '
              'pindah ke item sebelumnya/berikutnya.',
          checked: settings.volumeUpShort == 1 &&
              settings.volumeDownShort == 1,
          onChecked: (bool value) {
            settings.volumeUpShort = value ? 1 : 0;
            settings.volumeDownShort = value ? 1 : 0;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gunakan tombol panah untuk menggerakkan',
          subtitle: 'Tombol panah keyboard atau panel panah di layar.',
          checked: settings.arrowKeysToMove,
          onChecked: (bool value) {
            settings.arrowKeysToMove = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Buka panel panah',
          subtitle: 'Tombol panah besar di layar: atas, bawah, kiri, '
              'kanan, dan OK.',
          onTap: () => _open(const DpadPanelScreen()),
        ),
        JieshuoRow(
          title: 'Gunakan tombol headset untuk mengontrol',
          subtitle: 'Tekan headset untuk item berikutnya.',
          checked: settings.headsetButton,
          onChecked: (bool value) {
            settings.headsetButton = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Tekan tombol volume disaat yang bersamaan',
          subtitle: 'Tangguhkan penelusuran dengan sentuhan.',
          checked: settings.volumeBothPause,
          onChecked: (bool value) {
            settings.volumeBothPause = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Tekan singkat tombol volume atas',
          value: ReaderSettings.volumeUpShortLabels[settings.volumeUpShort],
          onTap: () => _pick(
            title: 'Tekan singkat tombol volume atas',
            options: ReaderSettings.volumeUpShortLabels,
            current: settings.volumeUpShort,
            setValue: (int value) => settings.volumeUpShort = value,
          ),
        ),
        const JieshuoRow(
          title: 'Tekan lama tombol volume atas',
          value: 'Beralih lepas untuk mengaktifkan',
          subtitle: 'Tekan lama volume atas saat layar terkunci membacakan jam.',
        ),
        const JieshuoRow(
          title: 'Long press volume naik saat layar terkunci',
          value: 'Timer',
          subtitle: 'Membacakan jam dan baterai saat ini.',
        ),
        JieshuoRow(
          title: 'Tekan singkat tombol volume bawah',
          value: ReaderSettings.volumeDownShortLabels[
              settings.volumeDownShort],
          onTap: () => _pick(
            title: 'Tekan singkat tombol volume bawah',
            options: ReaderSettings.volumeDownShortLabels,
            current: settings.volumeDownShort,
            setValue: (int value) => settings.volumeDownShort = value,
          ),
        ),
        const JieshuoRow(
          title: 'Tekan lama tombol volume bawah',
          value: 'Mulai/berhenti membaca',
          subtitle: 'Menghidupkan atau mematikan pembacaan layar.',
        ),
      ],
    );
  }
}
