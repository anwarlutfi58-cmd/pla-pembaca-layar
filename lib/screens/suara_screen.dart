import 'package:flutter/material.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/models/sound_registry.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Layar "Suara": pilih suara efek untuk Pindah / Pilih / Salah.
/// Ketuk nama suara untuk mendengar pratinjau dan memasangnya.
class SuaraScreen extends StatefulWidget {
  const SuaraScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<SuaraScreen> createState() => _SuaraScreenState();
}

class _SuaraScreenState extends State<SuaraScreen> {
  ReaderSettings get settings => widget.settings;
  int _target = 0; // 0 Pindah, 1 Pilih, 2 Salah

  String get _current => _target == 0
      ? settings.soundMove
      : _target == 1
          ? settings.soundSelect
          : settings.soundError;

  Future<void> _choose(String id) async {
    await ReaderChannel.previewSound(id);
    if (_target == 0) {
      settings.soundMove = id;
    } else if (_target == 1) {
      settings.soundSelect = id;
    } else {
      settings.soundError = id;
    }
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Suara',
      children: <Widget>[
        JieshuoRow(
          title: 'Pindah',
          checked: _target == 0,
          onChecked: (bool v) => setState(() => _target = 0),
          onTap: () => setState(() => _target = 0),
        ),
        JieshuoRow(
          title: 'Pilih',
          checked: _target == 1,
          onChecked: (bool v) => setState(() => _target = 1),
          onTap: () => setState(() => _target = 1),
        ),
        JieshuoRow(
          title: 'Salah',
          checked: _target == 2,
          onChecked: (bool v) => setState(() => _target = 2),
          onTap: () => setState(() => _target = 2),
        ),
        for (final SoundChoice s in SoundRegistry.sounds)
          JieshuoRow(
            title: s.label,
            checked: _current == s.id,
            onChecked: (bool v) => _choose(s.id),
            onTap: () => _choose(s.id),
          ),
      ],
    );
  }
}
