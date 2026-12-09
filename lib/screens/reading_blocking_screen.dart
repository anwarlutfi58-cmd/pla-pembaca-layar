import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class ReadingBlockingScreen extends StatefulWidget {
  const ReadingBlockingScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ReadingBlockingScreen> createState() =>
      _ReadingBlockingScreenState();
}

class _ReadingBlockingScreenState extends State<ReadingBlockingScreen> {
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
      title: 'Blokir',
      children: <Widget>[
        JieshuoRow(
          title: 'Baca pemberitahuan dari panel pemberitahuan:',
          checked: settings.autoReadNotifications,
          onChecked: (bool value) {
            settings.autoReadNotifications = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Baca daftar item:',
          checked: settings.readListItems,
          onChecked: (bool value) {
            settings.readListItems = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Baca petunjuk penggunaan:',
          checked: settings.readHints,
          onChecked: (bool value) {
            settings.readHints = value;
            _save();
          },
        ),
              ],
    );
  }
}
