import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/reader_channel.dart';

/// Kastumisasi menu utama: tampil/sembunyi + urutan menu Beranda.
/// Disimpan sebagai JSON di kunci home_menu_config; Beranda
/// membacanya setiap tampil. Bawaan = daftar Beranda resmi.
class MenuUtamaScreen extends StatefulWidget {
  const MenuUtamaScreen({super.key});

  @override
  State<MenuUtamaScreen> createState() => _MenuUtamaScreenState();
}

/// Daftar judul Beranda resmi (urutan bawaan).
const List<String> kHomeTitles = <String>[
  'Cari',
  'Pengaturan umum',
  'Pengaturan teks ke ucapan',
  'Pengaturan umpan balik',
  'Pengaturan tindakan',
  'Pengaturan pengucapan konten',
  'Pengaturan notifikasi',
  'Pengaturan lanjutan',
  'Ekstensi',
  'Plugin dan peralatan',
  'Unduh fitur tambahan',
  'Pengaturan lainnya',
  'Pengaturan aksesibilitas',
  'Pusat pengguna',
  'Ekstra',
  'Bantuan dan umpan balik',
];

class _MenuUtamaScreenState extends State<MenuUtamaScreen> {
  List<String> _order = <String>[];
  final Set<String> _hidden = <String>{};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String raw = prefs.getString('home_menu_config') ?? '';
    List<String> ids = <String>[];
    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is List) {
        ids = decoded.map((dynamic e) => e.toString()).toList();
      }
    } catch (_) {}
    ids = ids.where(kHomeTitles.contains).toList();
    if (ids.isEmpty) {
      ids = List<String>.from(kHomeTitles);
    }
    final List<String> rest =
        kHomeTitles.where((String t) => !ids.contains(t)).toList();
    if (mounted) {
      setState(() {
        _order = <String>[...ids, ...rest];
        _hidden
          ..clear()
          ..addAll(rest);
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    final List<String> visible =
        _order.where((String t) => !_hidden.contains(t)).toList();
    final String raw = jsonEncode(visible);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('home_menu_config', raw);
    await ReaderChannel.setPref('home_menu_config', raw);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kastumisasi menu utama')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Kastumisasi menu utama')),
      body: ListView(
        children: <Widget>[
          for (int i = 0; i < _order.length; i++)
            ListTile(
              title: Text(_order[i]),
              leading: Checkbox(
                value: !_hidden.contains(_order[i]),
                onChanged: (bool? v) {
                  setState(() {
                    if (v ?? false) {
                      _hidden.remove(_order[i]);
                    } else {
                      _hidden.add(_order[i]);
                    }
                  });
                  _save();
                },
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    icon: const Icon(Icons.arrow_upward),
                    tooltip: 'Naik',
                    onPressed: i == 0
                        ? null
                        : () {
                            setState(() {
                              final String t = _order[i - 1];
                              _order[i - 1] = _order[i];
                              _order[i] = t;
                            });
                            _save();
                          },
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_downward),
                    tooltip: 'Turun',
                    onPressed: i == _order.length - 1
                        ? null
                        : () {
                            setState(() {
                              final String t = _order[i + 1];
                              _order[i + 1] = _order[i];
                              _order[i] = t;
                            });
                            _save();
                          },
                  ),
                ],
              ),
            ),
          ListTile(
            title: const Text('Kembalikan ke bawaan'),
            onTap: () async {
              final SharedPreferences prefs =
                  await SharedPreferences.getInstance();
              await prefs.remove('home_menu_config');
              await ReaderChannel.setPref('home_menu_config', '');
              await _load();
            },
          ),
        ],
      ),
    );
  }
}
