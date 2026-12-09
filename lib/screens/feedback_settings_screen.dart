import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/action_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/content_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/feedback_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/gestures_screen.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/screens/suara_screen.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class FeedbackSettingsScreen extends StatefulWidget {
  const FeedbackSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<FeedbackSettingsScreen> createState() =>
      _FeedbackSettingsScreenState();
}

class _FeedbackSettingsScreenState extends State<FeedbackSettingsScreen> {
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

  Future<void> _editVolume() async {
    final double? next = await showNumberEditor(
      context,
      title: 'Volume tema suara',
      current: settings.soundThemeVolume.toDouble(),
      min: 0,
      max: 100,
      divisions: 100,
      format: (double value) => value.round().toString(),
    );
    if (next == null) {
      return;
    }
    settings.soundThemeVolume = next.round();
    await _save();
  }

  Future<void> _testSwipeSounds() async {
    bool enabled = false;
    try {
      enabled = await ReaderChannel.isServiceEnabled();
    } on PlatformException {
      enabled = false;
    }
    if (!mounted) {
      return;
    }
    if (!enabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Suara belum bisa diuji karena layanan belum aktif.',
          ),
        ),
      );
      return;
    }
    if (!settings.earcons) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Umpan balik suara sedang dimatikan. Nyalakan dulu di atas.',
          ),
        ),
      );
      return;
    }
    try {
      await ReaderChannel.testSound('next');
      await Future<void>.delayed(const Duration(milliseconds: 1400));
      if (!mounted) {
        return;
      }
      await ReaderChannel.testSound('prev');
      await Future<void>.delayed(const Duration(milliseconds: 1400));
      if (!mounted) {
        return;
      }
      await ReaderChannel.testSound('select');
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Suara belum bisa diuji. Coba lagi sebentar.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Balik',
      children: <Widget>[
        JieshuoRow(
          title: 'Gunakan umpan balik suara',
          subtitle: 'Bunyi pendek saat pindah atau mengaktifkan.',
          checked: settings.earcons,
          onChecked: (bool value) {
            settings.earcons = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Volume tema suara',
          value: settings.soundThemeVolume.toString(),
          onTap: _editVolume,
        ),
        JieshuoRow(
          title: 'Suara',
          onTap: () => _open(
            SuaraScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
                JieshuoRow(
          title: 'Dengar geser',
          subtitle: 'Mainkan suara pindah, aktifkan, dan kembali '
              'satu-satu.',
          onTap: _testSwipeSounds,
        ),
                                JieshuoRow(
          title: 'Umpan balik getaran',
          subtitle: 'HP bergetar saat pindah elemen, mengaktifkan, atau '
              'bila terjadi kesalahan.',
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
        JieshuoRow(
          title: 'Pola getaran',
          subtitle: 'Pilih pola getaran untuk tiap kejadian.',
          onTap: () => _open(
            VibrationPatternsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Uji suara penanda',
          subtitle: 'Bunyikan sekali suara penanda.',
          onTap: () async {
            try {
              await ReaderChannel.testEarcon();
            } on PlatformException {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Suara penanda belum bisa diuji karena layanan '
                      'belum aktif.',
                    ),
                  ),
                );
              }
            }
          },
        ),
      ],
    );
  }
}
