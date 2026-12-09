import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/about_screen.dart';
import 'package:pla_pembaca_layar/screens/ai_model_screen.dart';
import 'package:pla_pembaca_layar/screens/asisten_screen.dart';
import 'package:pla_pembaca_layar/screens/cadangan_screen.dart';
import 'package:pla_pembaca_layar/screens/clipboard_history_screen.dart';
import 'package:pla_pembaca_layar/screens/data_screen.dart';
import 'package:pla_pembaca_layar/screens/jadwal_screen.dart';
import 'package:pla_pembaca_layar/screens/kalkulator_screen.dart';
import 'package:pla_pembaca_layar/screens/menu_pengaturan_screen.dart';
import 'package:pla_pembaca_layar/screens/ocr_screen.dart';
import 'package:pla_pembaca_layar/screens/profil_screen.dart';
import 'package:pla_pembaca_layar/screens/timer_screen.dart';
import 'package:pla_pembaca_layar/screens/action_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/permissions_screen.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class OtherSettingsScreen extends StatefulWidget {
  const OtherSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<OtherSettingsScreen> createState() => _OtherSettingsScreenState();
}

class _OtherSettingsScreenState extends State<OtherSettingsScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _reset() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Setel ulang pengaturan'),
          content: const Text(
            'Semua pengaturan kembali ke nilai bawaan. Lanjutkan?',
            style: TextStyle(fontSize: 17),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Setel ulang'),
            ),
          ],
        );
      },
    );
    if (confirm != true) {
      return;
    }
    settings.applyDefaults();
    await settings.save();
    try {
      await ReaderChannel.setTtsEngine(settings.ttsEngine);
    } on PlatformException {
      // Layanan belum berjalan; pilihan mesin tersimpan.
    }
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengaturan sudah dikembalikan ke bawaan.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Lainnya',
      children: <Widget>[
        const JieshuoGroupTitle('Bahasa suara utama'),
        ...ReaderSettings.languages.map(
          (String code) => JieshuoRow(
            title: ReaderSettings.languageLabels[code] ?? code,
            selected: settings.language == code,
            onTap: () async {
              settings.language = code;
              await settings.save();
              try {
                await ReaderChannel.setLanguage(code);
              } on PlatformException {
                // Layanan belum berjalan; pengaturan tersimpan.
              }
              await widget.onSettingsChanged();
              if (mounted) {
                setState(() {});
              }
            },
          ),
        ),
        JieshuoRow(
          title: 'Izin & Kenapa Diperlukan',
          subtitle: 'Lihat lagi penjelasan semua izin yang dipakai.',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => PermissionsScreen(
                  settings: settings,
                  firstRun: false,
                  onAccepted: () {},
                ),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Tentang aplikasi',
          subtitle: 'Versi, catatan teknis, dan sumber riset CSR.',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => AboutScreen(
                  settings: settings,
                  onSettingsChanged: widget.onSettingsChanged,
                ),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Setel ulang pengaturan',
          subtitle: 'Kembalikan semua pengaturan ke nilai bawaan.',
          onTap: _reset,
        ),
      ],
    );
  }
}
