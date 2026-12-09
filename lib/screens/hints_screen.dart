import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class HintsScreen extends StatefulWidget {
  const HintsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<HintsScreen> createState() => _HintsScreenState();
}

class _HintsScreenState extends State<HintsScreen> {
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
      title: 'Pengaturan petunjuk',
      children: <Widget>[
        JieshuoRow(
          title: 'Baca petunjuk penggunaan',
          subtitle: 'Bacakan petunjuk untuk elemen.',
          checked: settings.readHints,
          onChecked: (bool value) {
            settings.readHints = value;
            _save();
          },
        ),
        const JieshuoGroupTitle('Keluasan bacaan'),
        ...List<Widget>.generate(
          ReaderSettings.verbosityLabels.length,
          (int index) => JieshuoRow(
            title: ReaderSettings.verbosityLabels[index],
            subtitle: index == 0
                ? 'Hanya informasi yang diperlukan yang dibacakan.'
                : index == 1
                    ? 'Informasi penting dibacakan.'
                    : 'Semua informasi dibacakan.',
            selected: settings.verbosity == index,
            onTap: () {
              settings.verbosity = index;
              _save();
            },
          ),
        ),
      ],
    );
  }
}
