import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class LabelSettingsScreen extends StatefulWidget {
  const LabelSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<LabelSettingsScreen> createState() => _LabelSettingsScreenState();
}

class _LabelSettingsScreenState extends State<LabelSettingsScreen> {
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
      title: 'Label',
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Label buatan adalah nama yang diberikan aplikasi pada '
            'elemen yang tidak punya teks, misalnya tombol bergambar. '
            'Bila saklar di bawah hidup, label itu dibacakan lebih dulu '
            'daripada teks elemen.',
            style: TextStyle(fontSize: 17, height: 1.5),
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
              ],
    );
  }
}
