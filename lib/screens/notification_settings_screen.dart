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


class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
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
      title: 'Notifikasi',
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
          subtitle: 'Pesan obrolan dibacakan saat datang.',
          checked: settings.autoReadChat,
          onChecked: (bool value) {
            settings.autoReadChat = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Suara berbeda untuk notifikasi',
          subtitle: 'Notifikasi dibacakan dengan nada lebih tinggi.',
          checked: settings.notificationVoice,
          onChecked: (bool value) {
            settings.notificationVoice = value;
            _save();
          },
        ),
      ],
    );
  }
}
