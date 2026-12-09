import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';
import 'label_settings_screen.dart';
import 'reading_blocking_screen.dart';


class TtsOtherScreen extends StatefulWidget {
  const TtsOtherScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<TtsOtherScreen> createState() => _TtsOtherScreenState();
}

class _TtsOtherScreenState extends State<TtsOtherScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _save() async {
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Setelan TTS lainnya',
      children: <Widget>[
        const JieshuoGroupTitle('Mode pembacaan emoji'),
        ...List<Widget>.generate(
          ReaderSettings.emojiModeLabels.length,
          (int index) => JieshuoRow(
            title: ReaderSettings.emojiModeLabels[index],
            subtitle: index == 0
                ? 'Baca Emoji dengan Jieshuo.'
                : null,
            selected: settings.emojiMode == index,
            onTap: () {
              settings.emojiMode = index;
              _save();
            },
          ),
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
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => LabelSettingsScreen(
                  settings: settings,
                  onSettingsChanged: widget.onSettingsChanged,
                ),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Blokir',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) =>
                    ReadingBlockingScreen(
                  settings: settings,
                  onSettingsChanged: widget.onSettingsChanged,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
