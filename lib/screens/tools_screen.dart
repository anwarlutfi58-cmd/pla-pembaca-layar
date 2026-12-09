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


class ToolsScreen extends StatelessWidget {
  const ToolsScreen({
    super.key,
    required this.settings,
  });

  final ReaderSettings settings;

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String failMessage,
  ) async {
    try {
      await action();
    } on PlatformException {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failMessage)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Alat',
      children: <Widget>[
        JieshuoRow(
          title: 'Dengar',
          subtitle: 'Bacakan kalimat contoh dengan pengaturan saat ini.',
          onTap: () => _run(
            context,
            () => ReaderChannel.speak(
              'Ini suara PLA Pembaca Layar. Kecepatan '
              '${settings.rate.toStringAsFixed(1)}.',
            ),
            'Suara belum bisa dites karena layanan belum aktif.',
          ),
        ),
        JieshuoRow(
          title: 'Baca seluruh layar',
          subtitle: 'Membacakan seluruh teks di layar yang sedang aktif.',
          onTap: () => _run(
            context,
            ReaderChannel.readCurrentScreen,
            'Layar belum bisa dibaca karena layanan belum aktif.',
          ),
        ),
        JieshuoRow(
          title: 'Baca jam dan baterai',
          subtitle: 'Membacakan jam dan sisa baterai saat ini.',
          onTap: () => _run(
            context,
            ReaderChannel.readStatus,
            'Jam dan baterai belum bisa dibaca karena layanan belum aktif.',
          ),
        ),
        JieshuoRow(
          title: 'Panel Panah',
          subtitle: 'Tombol panah besar di layar.',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const DpadPanelScreen(),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Kembali',
          subtitle: 'Perintah kembali lewat layanan.',
          onTap: () => _run(
            context,
            ReaderChannel.goBack,
            'Perintah kembali gagal karena layanan belum aktif.',
          ),
        ),
        JieshuoRow(
          title: 'Beranda',
          subtitle: 'Kembali ke Beranda lewat layanan.',
          onTap: () => _run(
            context,
            ReaderChannel.goHome,
            'Perintah Beranda gagal karena layanan belum aktif.',
          ),
        ),
        JieshuoRow(
          title: 'Riwayat papan klip',
          subtitle: 'Semua salinan yang terkumpul.',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) =>
                    const ClipboardHistoryScreen(),
              ),
            );
          },
        ),
        FutureBuilder<SharedPreferences>(
          future: SharedPreferences.getInstance(),
          builder: (BuildContext context,
              AsyncSnapshot<SharedPreferences> snap) {
            final SharedPreferences? prefs = snap.data;
            if (prefs == null) {
              return const SizedBox.shrink();
            }
            return Column(
              children: <Widget>[
                if (prefs.getBool('plugin_timer') ?? false)
                  JieshuoRow(
                    title: 'Pengatur waktu',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) =>
                              const TimerScreen(),
                        ),
                      );
                    },
                  ),
                if (prefs.getBool('plugin_kalkulator') ?? false)
                  JieshuoRow(
                    title: 'Kalkulator',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) =>
                              const KalkulatorScreen(),
                        ),
                      );
                    },
                  ),
              ],
            );
          },
        ),
              ],
    );
  }
}
