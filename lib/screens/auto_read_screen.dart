import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class AutoReadScreen extends StatefulWidget {
  const AutoReadScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<AutoReadScreen> createState() => _AutoReadScreenState();
}

class _AutoReadScreenState extends State<AutoReadScreen> {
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
      title: 'Pengaturan baca otomatis',
      children: <Widget>[
        JieshuoRow(
          title: 'Bacakan notifikasi otomatis',
          subtitle: 'Notifikasi yang masuk dibacakan saat datang.',
          checked: settings.autoReadNotifications,
          onChecked: (bool value) {
            settings.autoReadNotifications = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Bacakan pesan obrolan otomatis',
          subtitle: 'Pesan dari aplikasi obrolan dibacakan saat datang.',
          checked: settings.autoReadChat,
          onChecked: (bool value) {
            settings.autoReadChat = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Bacakan layar baru otomatis',
          subtitle: 'Bacakan seluruh layar saat jendela baru dibuka.',
          checked: settings.autoReadScreen,
          onChecked: (bool value) {
            settings.autoReadScreen = value;
            _save();
          },
        ),
      ],
    );
  }
}
