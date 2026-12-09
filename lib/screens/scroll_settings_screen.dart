import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/gesture_theme.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/content_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class ScrollSettingsScreen extends StatefulWidget {
  const ScrollSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ScrollSettingsScreen> createState() => _ScrollSettingsScreenState();
}

class _ScrollSettingsScreenState extends State<ScrollSettingsScreen> {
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
      title: 'Pengaturan pengguliran',
      children: <Widget>[
        JieshuoRow(
          title: 'Umumkan saat menggulir',
          subtitle: 'Bacakan arah guliran saat halaman digulir.',
          checked: settings.scrollAnnounce,
          onChecked: (bool value) {
            settings.scrollAnnounce = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gulir halaman secara otomatis',
          subtitle: 'Gulir otomatis ke halaman berikutnya.',
          checked: settings.autoScrollPage,
          onChecked: (bool value) {
            settings.autoScrollPage = value;
            _save();
          },
        ),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Gulir halaman memakai gerakan "Gulir ke bawah" dan "Gulir '
            'ke atas" dari tema gerakan, atau dari menu global.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
      ],
    );
  }
}
