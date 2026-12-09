import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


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
      title: 'Sekunder',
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
