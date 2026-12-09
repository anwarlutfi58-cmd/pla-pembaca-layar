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


class ContentSettingsScreen extends StatefulWidget {
  const ContentSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ContentSettingsScreen> createState() => _ContentSettingsScreenState();
}

class _ContentSettingsScreenState extends State<ContentSettingsScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _save() async {
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => screen,
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Konten',
      children: <Widget>[
        const JieshuoGroupTitle('Mode baca'),
        ...List<Widget>.generate(
          ReaderSettings.granularityLabels.length,
          (int index) => JieshuoRow(
            title: ReaderSettings.granularityLabels[index],
            subtitle: index == 0
                ? 'Membacakan satu huruf.'
                : index == 1
                    ? 'Membacakan satu kata.'
                    : 'Membacakan satu baris.',
            selected: settings.granularity == index,
            onTap: () {
              settings.granularity = index;
              _save();
            },
          ),
        ),
        const JieshuoGroupTitle('Keluasan bacaan'),
        ...List<Widget>.generate(
          ReaderSettings.verbosityLabels.length,
          (int index) => JieshuoRow(
            title: ReaderSettings.verbosityLabels[index],
            selected: settings.verbosity == index,
            onTap: () {
              settings.verbosity = index;
              _save();
            },
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan petunjuk',
          subtitle: 'Bacakan petunjuk penggunaan elemen atau tidak.',
          onTap: () => _open(
            HintsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan daftar',
          subtitle: 'Cara membacakan daftar dan berpindah antar butir.',
          onTap: () => _open(
            ListSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan pengucapan label',
          subtitle: 'Jenis elemen, tebak label, indeks, dan status item.',
          selected: true,
          onTap: () => _open(
            LabelPronunciationScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan pengucapan konten yang berubah',
          subtitle: 'Umumkan teks yang berubah di layar.',
          onTap: () => _open(
            ChangedContentScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan baca otomatis',
          subtitle: 'Bacakan notifikasi, pesan obrolan, dan layar baru.',
          onTap: () => _open(
            AutoReadScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan pengucapan kondisi layar',
          subtitle: 'Judul jendela dan jam saat ini.',
          onTap: () => _open(
            ScreenConditionScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan Pengucapan Panggilan',
          subtitle: 'Umumkan panggilan yang masuk.',
          onTap: () => _open(
            CallPronunciationScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan kamus',
          subtitle: 'Atur sendiri cara mengucapkan kata tertentu.',
          onTap: () => _open(
            DictionaryScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan penyaringan konten',
          subtitle: 'Kata yang tidak dibacakan.',
          onTap: () => _open(
            ContentFilterScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan kustom Konten fokus',
          subtitle: 'Apa yang dibacakan dari elemen yang difokus.',
          onTap: () => _open(
            FocusContentScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Terjemahan',
          subtitle: 'Model bahasa bisa diunduh, lalu jalan offline.',
          onTap: () => _open(const TranslationScreen()),
        ),
      ],
    );
  }
}
