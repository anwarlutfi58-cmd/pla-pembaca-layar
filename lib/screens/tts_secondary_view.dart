import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Layar "Teks ke ucapan notifikasi": memilih MESIN teks ke
/// ucapan khusus untuk membacakan notifikasi, terpisah dari mesin
/// utama. Bila tidak dipilih (ikut utama) atau mesinnya tidak bisa
/// dipakai, notifikasi dibacakan mesin utama dan layanan
/// mengumumkannya dengan jujur.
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
  List<Map<String, String>> _engines = <Map<String, String>>[];
  bool _enginesLoaded = false;
  String _activeNotifEngine = '';
  Map<String, bool> _available = <String, bool>{};
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _loadEngines();
    _checkAvailability();
  }

  Future<void> _loadEngines() async {
    List<Map<String, String>> engines = <Map<String, String>>[];
    try {
      engines = await ReaderChannel.getTtsEngines();
    } on PlatformException {
      engines = <Map<String, String>>[];
    }
    String active = '';
    try {
      active = await ReaderChannel.getActiveNotificationEngine();
    } on PlatformException {
      active = '';
    }
    if (mounted) {
      setState(() {
        _engines = engines;
        _enginesLoaded = true;
        _activeNotifEngine = active;
      });
    }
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

  String _labelFor(String package) {
    if (package.isEmpty) {
      return 'Ikut mesin utama';
    }
    for (final Map<String, String> e in _engines) {
      if (e['package'] == package) {
        return e['label'] ?? package;
      }
    }
    return package;
  }

  Future<void> _pickEngine(String package) async {
    settings.notificationTtsEngine = package;
    await settings.save();
    try {
      await ReaderChannel.setNotificationTtsEngine(
        package,
        label: _labelFor(package),
      );
    } on PlatformException {
      // Layanan belum berjalan; pilihan tersimpan dan dipakai
      // saat layanan dinyalakan.
    }
    await widget.onSettingsChanged();
    await _loadEngines();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _selectLanguage(String code) async {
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
      title: 'Teks ke ucapan notifikasi',
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Mesin ini khusus membacakan notifikasi. Bacaan biasa '
            'tetap memakai mesin teks ke ucapan utama. Bila mesin '
            'notifikasi belum dipilih, notifikasi dibacakan mesin '
            'utama. Bila mesin yang dipilih tidak bisa dipakai, '
            'layanan mengumumkannya dan kembali ke mesin utama.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
        JieshuoRow(
          title: 'Ikut mesin utama',
          subtitle: 'Notifikasi dibacakan mesin utama.',
          selected: settings.notificationTtsEngine.isEmpty,
          onTap: () => _pickEngine(''),
        ),
        ..._engines.map(
          (Map<String, String> e) => JieshuoRow(
            title: e['label'] ?? e['package'] ?? '',
            subtitle: e['package'],
            selected:
                settings.notificationTtsEngine == e['package'],
            onTap: () => _pickEngine(e['package'] ?? ''),
          ),
        ),
        if (!_enginesLoaded)
          const JieshuoRow(
            title: 'Memuat daftar mesin',
          ),
        JieshuoRow(
          title: 'Mesin notifikasi aktif saat ini',
          value: _activeNotifEngine.isEmpty
              ? 'Ikut mesin utama'
              : _labelFor(_activeNotifEngine),
          subtitle: 'Mesin yang benar-benar dipakai layanan untuk '
              'notifikasi, bukan hanya pilihan tersimpan.',
        ),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Bahasa notifikasi',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Bahasa yang dipakai suara notifikasi bila "Gunakan '
            'mesin TTS tunggal" dimatikan dan "Suara berbeda untuk '
            'notifikasi" dihidupkan.',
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
              onTap: () => _selectLanguage(code),
            );
          },
        ),
      ],
    );
  }
}
