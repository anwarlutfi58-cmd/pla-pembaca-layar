import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class FocusContentScreen extends StatefulWidget {
  const FocusContentScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<FocusContentScreen> createState() => _FocusContentScreenState();
}

class _FocusContentScreenState extends State<FocusContentScreen> {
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
      title: 'Pengaturan kustom Konten fokus',
      children: <Widget>[
        ...List<Widget>.generate(
          ReaderSettings.focusContentModeLabels.length,
          (int index) => JieshuoRow(
            title: ReaderSettings.focusContentModeLabels[index],
            subtitle: index == 0
                ? 'Bacakan nama, jenis elemen, dan status seperti biasa.'
                : 'Bacakan hanya teks atau label elemen yang difokus.',
            selected: settings.focusContentMode == index,
            onTap: () {
              settings.focusContentMode = index;
              _save();
            },
          ),
        ),
      ],
    );
  }
}
