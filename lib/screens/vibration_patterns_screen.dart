import 'package:flutter/material.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class VibrationPatternsScreen extends StatefulWidget {
  const VibrationPatternsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<VibrationPatternsScreen> createState() =>
      _VibrationPatternsScreenState();
}

class _VibrationPatternsScreenState extends State<VibrationPatternsScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _save() async {
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Widget _patternRow(
    String title,
    String subtitle,
    int current,
    void Function(int value) setValue,
  ) {
    return JieshuoRow(
      title: title,
      value: ReaderSettings.vibrationPatternLabels[current],
      subtitle: subtitle,
      onTap: () {
        final int next = (current + 1) %
            ReaderSettings.vibrationPatternLabels.length;
        setValue(next);
        _save();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Pola getaran',
      children: <Widget>[
        JieshuoRow(
          title: 'Umpan balik getaran',
          subtitle: 'Bila dimatikan, tidak ada getaran sama sekali.',
          checked: settings.vibrationFeedback,
          onChecked: (bool value) {
            settings.vibrationFeedback = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Intensitas getaran',
          value: ReaderSettings.vibrationIntensityLabels[
              settings.vibrationIntensity],
          subtitle: 'Mempengaruhi kuatnya semua getaran.',
          onTap: () {
            final int next = (settings.vibrationIntensity + 1) %
                ReaderSettings.vibrationIntensityLabels.length;
            settings.vibrationIntensity = next;
            _save();
          },
        ),
        const JieshuoGroupTitle('Pola tiap kejadian'),
        _patternRow(
          'Pindah item',
          'Getaran saat berpindah ke elemen lain.',
          settings.vibrationPatternMove,
          (int value) => settings.vibrationPatternMove = value,
        ),
        _patternRow(
          'Aktifkan',
          'Getaran saat elemen diaktifkan.',
          settings.vibrationPatternActivate,
          (int value) => settings.vibrationPatternActivate = value,
        ),
        _patternRow(
          'Kembali',
          'Getaran saat kembali atau menutup menu.',
          settings.vibrationPatternBack,
          (int value) => settings.vibrationPatternBack = value,
        ),
        _patternRow(
          'Kesalahan',
          'Getaran saat perintah tidak bisa dijalankan.',
          settings.vibrationPatternError,
          (int value) => settings.vibrationPatternError = value,
        ),
        _patternRow(
          'Notifikasi',
          'Getaran saat notifikasi atau pesan obrolan masuk.',
          settings.vibrationPatternNotification,
          (int value) => settings.vibrationPatternNotification = value,
        ),
        const JieshuoGroupTitle('Arti tiap pola'),
        ...ReaderSettings.vibrationPatternLabels.map(
          (String label) => JieshuoRow(
            title: label,
            subtitle: label == 'Halus'
                ? 'Getar pendek dan lembut.'
                : label == 'Pendek'
                    ? 'Getar singkat dan tegas.'
                    : label == 'Panjang'
                        ? 'Getar lama, untuk kesalahan.'
                        : label == 'Ganda'
                            ? 'Dua kali getar berurutan.'
                            : 'Getar lama tapi lembut.',
          ),
        ),
      ],
    );
  }
}
