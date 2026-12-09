import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class CallPronunciationScreen extends StatefulWidget {
  const CallPronunciationScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<CallPronunciationScreen> createState() =>
      _CallPronunciationScreenState();
}

class _CallPronunciationScreenState extends State<CallPronunciationScreen> {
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
      title: 'Pengaturan Pengucapan Panggilan',
      children: <Widget>[
        JieshuoRow(
          title: 'Umumkan panggilan masuk',
          subtitle: 'Panggilan masuk dibacakan dengan awalan "Panggilan".',
          checked: settings.announceCaller,
          onChecked: (bool value) {
            settings.announceCaller = value;
            _save();
          },
        ),
      ],
    );
  }
}
