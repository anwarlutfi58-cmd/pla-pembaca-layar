import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Layar "Teks ke ucapan sekunder": bahasa kedua untuk suara
/// notifikasi. Ketersediaan bahasa diperiksa ke mesin TTS di HP ini;
/// bahasa yang tidak didukung ditulis jujur "tidak tersedia di HP ini"
/// dan tidak bisa dipilih.
class TtsSecondaryScreen extends StatefulWidget {
  const TtsSecondaryScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<TtsSecondaryScreen> createState() => _TtsSecondaryScreenState();
}

class _TtsSecondaryScreenState extends State<TtsSecondaryScreen> {
  ReaderSettings get settings => widget.settings;
  Map<String, bool> _available = <String, bool>{};
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _checkAvailability();
  }

  Future<void> _checkAvailability() async {
    final Map<String, bool> result = <String, bool>{};
    for (final String code in ReaderSettings.languages) {
      bool ok = false;
      try {
        ok = await ReaderChannel.isLanguageAvailable(code);
      } on PlatformException {
        ok = false;
      }
      result[code] = ok;
    }
    if (mounted) {
      setState(() {
        _available = result;
        _checked = true;
      });
    }
  }

  Future<void> _select(String code) async {
    if (_checked && _available[code] == false) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${ReaderSettings.languageLabels[code]} tidak tersedia '
              'di HP ini.',
            ),
          ),
        );
      }
      return;
    }
    settings.secondaryLanguage = code;
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Teks ke ucapan sekunder',
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Bahasa kedua ini dipakai untuk suara notifikasi, bila '
            '"Gunakan mesin TTS tunggal" dimatikan dan "Suara berbeda '
            'untuk notifikasi" dihidupkan.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
        ...ReaderSettings.languages.map(
          (String code) {
            final bool unavailable =
                _checked && _available[code] == false;
            return JieshuoRow(
              title: ReaderSettings.languageLabels[code] ?? code,
              subtitle: unavailable ? 'Tidak tersedia di HP ini.' : null,
              selected: settings.secondaryLanguage == code,
              onTap: () => _select(code),
            );
          },
        ),
      ],
    );
  }
}

/// Layar "Setelan TTS lainnya": mode pembacaan emoji, label buatan,
/// dan pengaturan pembacaan dan pemblokiran.
class TtsOtherScreen extends StatefulWidget {
  const TtsOtherScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<TtsOtherScreen> createState() => _TtsOtherScreenState();
}

class _TtsOtherScreenState extends State<TtsOtherScreen> {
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
      title: 'Setelan TTS lainnya',
      children: <Widget>[
        const JieshuoGroupTitle('Mode pembacaan emoji'),
        ...List<Widget>.generate(
          ReaderSettings.emojiModeLabels.length,
          (int index) => JieshuoRow(
            title: ReaderSettings.emojiModeLabels[index],
            subtitle: index == 0
                ? 'Baca Emoji dengan Jieshuo.'
                : null,
            selected: settings.emojiMode == index,
            onTap: () {
              settings.emojiMode = index;
              _save();
            },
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
        JieshuoRow(
          title: 'Pengaturan label buatan',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => LabelSettingsScreen(
                  settings: settings,
                  onSettingsChanged: widget.onSettingsChanged,
                ),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Pengaturan pembacaan dan pemblokiran',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) =>
                    ReadingBlockingScreen(
                  settings: settings,
                  onSettingsChanged: widget.onSettingsChanged,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Layar "Pengaturan label buatan": penjelasan jujur tentang label
/// buatan dan saklarnya. Label buatan adalah label yang diberikan
/// aplikasi pada elemen tanpa teks; label buatan yang dibuat sendiri
/// oleh pengguna untuk tiap elemen belum tersedia di versi ini.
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
      title: 'Pengaturan label buatan',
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
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Membuat label sendiri untuk tiap elemen (misalnya memberi '
            'nama pada tombol yang tidak berlabel di aplikasi lain) '
            'belum tersedia di versi ini dan direncanakan untuk '
            'pembaruan berikutnya.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
      ],
    );
  }
}

/// Layar "Pengaturan pembacaan dan pemblokiran": apa saja yang
/// dibacakan. Pemblokiran kata tertentu belum tersedia di versi ini
/// dan ditulis jujur di layar ini.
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
      title: 'Pengaturan pembacaan dan pemblokiran',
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
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Pemblokiran kata atau elemen tertentu (misalnya jangan '
            'bacakan kata ini) belum tersedia di versi ini dan '
            'direncanakan untuk pembaruan berikutnya.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
      ],
    );
  }
}
