import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class LabelPronunciationScreen extends StatefulWidget {
  const LabelPronunciationScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<LabelPronunciationScreen> createState() =>
      _LabelPronunciationScreenState();
}

class _LabelPronunciationScreenState extends State<LabelPronunciationScreen> {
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
      title: 'Pengaturan pengucapan label',
      children: <Widget>[
        JieshuoRow(
          title: 'Bacakan fokus kontrol saat ini',
          subtitle: 'Menentukan apakah tipe elemen item di bawah fokus '
              'diumumkan.',
          checked: settings.announceFocusedControl,
          onChecked: (bool value) {
            settings.announceFocusedControl = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Baca jenis elemen halaman',
          subtitle: 'Semua jenis elemen dibaca bila dihidupkan.',
          checked: settings.readPageElementTypes,
          onChecked: (bool value) {
            settings.readPageElementTypes = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Menebak label item yang tidak berlabel',
          subtitle: 'ID dari item terfokus akan tetap dibaca meskipun '
              'tidak memiliki nama.',
          checked: settings.guessUnlabeledLabel,
          onChecked: (bool value) {
            settings.guessUnlabeledLabel = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Membaca indeks kontrol yang tidak berlabel',
          subtitle: 'Bacakan nomor indeks item tanpa label.',
          checked: settings.readUnlabeledIndex,
          onChecked: (bool value) {
            settings.readUnlabeledIndex = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Baca teks prompt dari kotak edit',
          subtitle: 'Bacakan teks petunjuk di dalam kotak edit yang '
              'masih kosong.',
          checked: settings.readEditHint,
          onChecked: (bool value) {
            settings.readEditHint = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Bacakan status item terlebih dahulu',
          subtitle: 'Status item dibacakan sebelum namanya.',
          checked: settings.readStatusFirst,
          onChecked: (bool value) {
            settings.readStatusFirst = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Baca label buatan',
          subtitle: 'Bacakan label buatan yang dibuat pengguna untuk '
              'elemen tanpa label.',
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
