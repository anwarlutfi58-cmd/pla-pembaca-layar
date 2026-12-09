import 'package:flutter/material.dart';
import 'action_dialogs.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/gesture_theme.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/content_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class CustomGestureEditor extends StatefulWidget {
  const CustomGestureEditor({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<CustomGestureEditor> createState() => _CustomGestureEditorState();
}

class _CustomGestureEditorState extends State<CustomGestureEditor> {
  late Map<String, String> _mapping;
  String? _selectedKey;

  @override
  void initState() {
    super.initState();
    _mapping = GestureTheme.fromJson(widget.settings.gestureThemeJson);
  }

  Future<void> _save() async {
    widget.settings.gestureThemeJson = GestureTheme.toJson(_mapping);
    await applySettings(widget.settings);
    await widget.onSettingsChanged();
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tema gerakan disimpan.')),
      );
    }
  }

  Future<void> _share() async {
    final String text = GestureTheme.toShareText(_mapping);
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tema gerakan disalin ke papan klip.'),
        ),
      );
    }
  }

  Future<void> _pickFunction(String key) async {
    final String current = _mapping[key] ?? GestureTheme.none;
    final int currentIndex = GestureTheme.assignableFunctions.indexOf(
      current,
    );
    final int? next = await showChoiceDialog(
      context,
      title: GestureTheme.gestureLabels[key] ?? key,
      options: GestureTheme.assignableFunctions
          .map(
            (String id) => GestureTheme.functionLabels[id] ?? id,
          )
          .toList(),
      current: currentIndex < 0 ? 0 : currentIndex,
    );
    if (next == null) {
      return;
    }
    setState(() {
      _mapping[key] = GestureTheme.assignableFunctions[next];
      _selectedKey = key;
    });
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'kustom',
      actions: <Widget>[
        TextButton(
          onPressed: _share,
          child: const Text('BAGIKAN'),
        ),
        TextButton(
          onPressed: _save,
          child: const Text('SIMPAN'),
        ),
      ],
      children: <Widget>[
        ...GestureTheme.gestureKeys.map(
          (String key) => JieshuoRow(
            title: GestureTheme.gestureLabels[key] ?? key,
            value: GestureTheme.functionLabels[_mapping[key]] ??
                'Tidak ada perintah',
            selected: _selectedKey == key,
            onTap: () => _pickFunction(key),
          ),
        ),
        const JieshuoGroupTitle('Gerakan berhenti sejenak'),
        ...GestureTheme.holdGestures.entries.map(
          (MapEntry<String, String> entry) => JieshuoRow(
            title: GestureTheme.holdGestureLabels[entry.key] ?? entry.key,
            value: entry.value == 'standar'
                ? 'standar'
                : 'Tidak ada perintah',
            subtitle: 'Gerakan tahan tidak dideteksi Android.',
          ),
        ),
        JieshuoRow(
          title: 'Pulihkan bawaan',
          subtitle: 'Kembalikan semua gerakan ke pemetaan bawaan.',
          onTap: () {
            setState(() {
              _mapping = Map<String, String>.from(
                GestureTheme.defaultMapping,
              );
              _selectedKey = null;
            });
          },
        ),
      ],
    );
  }
}
