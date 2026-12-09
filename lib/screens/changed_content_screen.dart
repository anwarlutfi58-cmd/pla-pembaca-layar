import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class ChangedContentScreen extends StatefulWidget {
  const ChangedContentScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ChangedContentScreen> createState() => _ChangedContentScreenState();
}

class _ChangedContentScreenState extends State<ChangedContentScreen> {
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
      title: 'Pengaturan pengucapan konten yang berubah',
      children: <Widget>[
        JieshuoRow(
          title: 'Umumkan konten yang berubah',
          subtitle: 'Bacakan teks yang baru muncul atau berubah.',
          checked: settings.announceChangedContent,
          onChecked: (bool value) {
            settings.announceChangedContent = value;
            _save();
          },
        ),
      ],
    );
  }
}
