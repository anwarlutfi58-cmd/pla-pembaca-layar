import 'package:flutter/material.dart';
import 'package:pla_pembaca_layar/models/number_choices.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/number_choice_screen.dart';
import 'package:pla_pembaca_layar/screens/gestures_screen.dart';
import 'package:pla_pembaca_layar/screens/help_screen.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class GeneralSettingsScreen extends StatefulWidget {
  const GeneralSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<GeneralSettingsScreen> createState() => _GeneralSettingsScreenState();
}

class _GeneralSettingsScreenState extends State<GeneralSettingsScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _save() async {
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }


  Future<int?> _pickNumber({
    required String title,
    required List<int> numbers,
    required int selected,
    String? subtitle,
  }) async {
    return Navigator.of(context).push<int>(
      MaterialPageRoute<int>(
        builder: (BuildContext c) => NumberChoiceScreen(
          title: title,
          numbers: numbers,
          selected: selected,
          subtitle: subtitle,
        ),
      ),
    );
  }

  Future<void> _editRate() async {
    final int? n = await _pickNumber(
      title: 'Kecepatan teks ke ucapan',
      numbers: NumberChoices.hundred,
      selected: NumberChoices.rateToNumber(settings.rate),
    );
    if (n != null) {
      settings.rate = NumberChoices.rateToInternal(n);
      await _save();
    }
  }

  Future<void> _editVolume() async {
    final int? n = await _pickNumber(
      title: 'Volume teks ke ucapan',
      numbers: NumberChoices.hundred,
      selected: NumberChoices.volumeToNumber(settings.volume),
      subtitle: 'Volume suara bacaan layanan. '
          'Terpisah dari Volume musik.',
    );
    if (n != null) {
      settings.volume = NumberChoices.volumeToInternal(n);
      await _save();
    }
  }

  Future<void> _editPause() async {
    final double? next = await showNumberEditor(
      context,
      title: 'Jeda',
      current: settings.speechPauseMs.toDouble(),
      min: 0,
      max: 2000,
      divisions: 20,
      format: (double value) => '${value.round()}',
    );
    if (next != null) {
      settings.speechPauseMs = next.round();
      await _save();
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Umum',
      children: <Widget>[
        JieshuoRow(
          title: 'Panduan',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const HelpScreen(),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Kecepatan teks ke ucapan:',
          value: '${settings.ratePercent}',
          onTap: _editRate,
        ),
        JieshuoRow(
          title: 'Volume teks ke ucapan:',
          value: '${settings.volumePercent}',
          onTap: _editVolume,
        ),
        JieshuoRow(
          title: 'Jeda:',
          value: '${settings.speechPauseMs}',
          onTap: _editPause,
        ),
        JieshuoRow(
          title: 'Baca petunjuk penggunaan:',
          checked: settings.readHints,
          onChecked: (bool value) {
            settings.readHints = value;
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
          title: 'Baca pemberitahuan dari panel pemberitahuan:',
          checked: settings.autoReadNotifications,
          onChecked: (bool value) {
            settings.autoReadNotifications = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gunakan gerakan ke kiri atau ke kanan:',
          subtitle: 'Geser kiri-kanan pindah fokus, geser atas-bawah jalankan pintasan.',
          checked: settings.invertGestures,
          onChecked: (bool value) {
            settings.invertGestures = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Pengaturan gerakan yang dibuat',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const GesturesScreen(),
              ),
            );
          },
        ),
      ],
    );
  }
}
