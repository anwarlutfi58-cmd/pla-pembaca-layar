import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/advanced_tools_screens.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/screens/tts_primary_screen.dart';
import 'package:pla_pembaca_layar/screens/tts_secondary_screen.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class TtsSettingsScreen extends StatefulWidget {
  const TtsSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<TtsSettingsScreen> createState() => _TtsSettingsScreenState();
}

class _TtsSettingsScreenState extends State<TtsSettingsScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _save() async {
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  void _open(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => screen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Suara',
      children: <Widget>[
        JieshuoRow(
          title: 'Teks ke ucapan utama',
          subtitle: 'Mesin untuk semua bacaan biasa.',
          onTap: () => _open(
            TtsPrimaryScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Teks ke ucapan notifikasi',
          subtitle: 'Mesin khusus untuk membacakan notifikasi.',
          onTap: () => _open(
            TtsSecondaryScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Setelan TTS lainnya',
          onTap: () => _open(
            TtsOtherScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Setelan sistem TTS',
          onTap: () async {
            try {
              await ReaderChannel.openTtsSettings();
            } on PlatformException {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Tidak bisa membuka Pengaturan TTS sistem. '
                      'Buka sendiri: Pengaturan, Teks ke ucapan.',
                    ),
                  ),
                );
              }
            }
          },
        ),
        JieshuoRow(
          title: 'Baca label buatan:',
          checked: settings.readCustomLabels,
          onChecked: (bool value) {
            settings.readCustomLabels = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Label',
          onTap: () => _open(
            LabelSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'mode pembacaan emoji',
          subtitle: 'Baca Emoji dengan jieshuo.',
          value: ReaderSettings.emojiModeLabels[settings.emojiMode],
          onTap: () => _open(
            TtsOtherScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'pengaturan pembacaan dan pemblokiran',
          onTap: () => _open(
            ReadingBlockingScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Lainnya',
          onTap: () => _open(
            OtherSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
      ],
    );
  }
}
