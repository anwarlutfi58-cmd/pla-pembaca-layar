import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class ListSettingsScreen extends StatefulWidget {
  const ListSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ListSettingsScreen> createState() => _ListSettingsScreenState();
}

class _ListSettingsScreenState extends State<ListSettingsScreen> {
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
      title: 'Pengaturan daftar',
      children: <Widget>[
        JieshuoRow(
          title: 'Baca daftar item',
          subtitle: 'Bacakan nama daftar dan jumlah butirnya saat '
              'memasuki daftar.',
          checked: settings.readListItems,
          onChecked: (bool value) {
            settings.readListItems = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gunakan item daftar untuk berpindah',
          subtitle: 'Hanya berpindah antar butir daftar.',
          checked: settings.listItemNavigation,
          onChecked: (bool value) {
            settings.listItemNavigation = value;
            _save();
          },
        ),
      ],
    );
  }
}
