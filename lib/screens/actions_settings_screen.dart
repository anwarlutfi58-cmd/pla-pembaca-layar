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


class ActionsSettingsScreen extends StatefulWidget {
  const ActionsSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ActionsSettingsScreen> createState() => _ActionsSettingsScreenState();
}

class _ActionsSettingsScreenState extends State<ActionsSettingsScreen> {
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
      title: 'Tindakan',
      children: <Widget>[
        JieshuoRow(
          title: 'Pengaturan Gestur Default',
          subtitle: 'Kelola skema gerakan bawaan atau kustom.',
          onTap: () => _open(
            DefaultGesturesScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Tema gerakan',
          value: 'kustom',
          subtitle: 'Tema gerakan yang sedang dipakai.',
          onTap: () => _open(
            CustomGestureEditor(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan gerakan kustom',
          subtitle: 'Ubah fungsi tiap gerakan: usap, usap dua arah, '
              'dan ketuk dua kali.',
          onTap: () => _open(
            CustomGestureEditor(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Deskripsi gerakan',
          subtitle: 'Daftar lengkap gerakan dan fungsinya.',
          onTap: () => _open(const GesturesScreen()),
        ),
        JieshuoRow(
          title: 'Kelola gerakan',
          subtitle: 'Simpan, bagikan, atau pulihkan tema gerakan.',
          onTap: () => _open(
            CustomGestureEditor(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
                        JieshuoRow(
          title: 'Pengaturan pengguliran',
          subtitle: 'Pengumuman saat menggulir dan gulir otomatis.',
          onTap: () => _open(
            ScrollSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan tindakan ketuk',
          subtitle: 'Ketuk sekali, angkat jari, dan sentuhan langsung.',
          onTap: () => _open(
            TapSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan tombol pintasan',
          subtitle: 'Tombol volume, tombol panah, dan tombol headset.',
          onTap: () => _open(
            ShortcutSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
                        JieshuoRow(
          title: 'Balik gerakan (ala TalkBack)',
          subtitle: 'Geser bawah = berikut, geser atas = sebelumnya.',
          checked: settings.invertGestures,
          onChecked: (bool value) {
            settings.invertGestures = value;
            _save();
          },
        ),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Menu global dibuka dengan geser bawah lalu kanan, menu aksi '
            'elemen dengan geser atas lalu kanan, dan menu tambahan '
            'dengan geser atas lalu kiri.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
      ],
    );
  }
}
