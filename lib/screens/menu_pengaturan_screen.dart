import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/reader_channel.dart';
import 'lmenu_action_screen.dart';
import 'lmenu_clipboard_screen.dart';
import 'lmenu_extra_screen.dart';
import 'lmenu_global_screen.dart';
import 'menu_utama_screen.dart';

/// Pengaturan menu (acuan Jieshuo): kastumisasi menu utama,
/// menu multi-kolom, menu layang, aksi khusus fokus, fungsi
/// diperluas, dan pengatur isi keempat menu gestur L.
class MenuPengaturanScreen extends StatefulWidget {
  const MenuPengaturanScreen({super.key});

  @override
  State<MenuPengaturanScreen> createState() => _MenuPengaturanScreenState();
}

class _MenuPengaturanScreenState extends State<MenuPengaturanScreen> {
  bool _overlay = false;
  bool _columns = false;
  bool _focusActions = false;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _overlay = prefs.getBool('overlay_enabled') ?? false;
        _columns = (prefs.getInt('home_columns') ?? 1) == 2;
        _focusActions = prefs.getBool('focus_actions_show') ?? false;
        _expanded = prefs.getBool('expanded_functions') ?? false;
      });
    }
  }

  Future<void> _setBool(String key, bool value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
    await ReaderChannel.setPref(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan menu')),
      body: ListView(
        children: <Widget>[
          ListTile(
            title: const Text('Kastumisasi menu utama'),
            subtitle: const Text('Tampil/sembunyi dan urutan Beranda.'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const MenuUtamaScreen(),
              ),
            ),
          ),
          SwitchListTile(
            title: const Text('Menu multi-kolom'),
            subtitle: const Text('Beranda dua kolom.'),
            value: _columns,
            onChanged: (bool v) async {
              setState(() => _columns = v);
              final SharedPreferences prefs =
                  await SharedPreferences.getInstance();
              await prefs.setInt('home_columns', v ? 2 : 1);
              await ReaderChannel.setPref('home_columns', v ? 2 : 1);
            },
          ),
          SwitchListTile(
            title: const Text('Menu layang'),
            subtitle: const Text('Tombol Menu melayang dari layanan.'),
            value: _overlay,
            onChanged: (bool v) async {
              setState(() => _overlay = v);
              await _setBool('overlay_enabled', v);
              await ReaderChannel.setOverlay(v);
            },
          ),
          SwitchListTile(
            title: const Text('Tampilkan aksi khusus fokus'),
            subtitle: const Text('Label aksi elemen ikut diucapkan.'),
            value: _focusActions,
            onChanged: (bool v) async {
              setState(() => _focusActions = v);
              await _setBool('focus_actions_show', v);
            },
          ),
          SwitchListTile(
            title: const Text('Tampilkan fungsi diperluas'),
            subtitle: const Text('Item tambahan di menu aksi.'),
            value: _expanded,
            onChanged: (bool v) async {
              setState(() => _expanded = v);
              await _setBool('expanded_functions', v);
            },
          ),
          ListTile(
            title: const Text('Menu bawah kanan'),
            subtitle: const Text('Isi menu utama gestur L.'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const LMenuGlobalScreen(),
              ),
            ),
          ),
          ListTile(
            title: const Text('Menu atas kanan'),
            subtitle: const Text('Isi menu aksi gestur L.'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const LMenuActionScreen(),
              ),
            ),
          ),
          ListTile(
            title: const Text('Menu atas kiri'),
            subtitle: const Text('Isi menu tambahan gestur L.'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const LMenuExtraScreen(),
              ),
            ),
          ),
          ListTile(
            title: const Text('Menu bawah kiri'),
            subtitle: const Text('Tindakan di menu papan klip.'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) =>
                    const LMenuClipboardScreen(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
