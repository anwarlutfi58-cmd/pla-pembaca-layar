import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/reader_settings.dart';

import 'settings_apply.dart';

/// Profil: set pengaturan bernama yang disimpan dari seluruh
/// SharedPreferences aplikasi dan bisa dipakai kembali kapan pun.
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final TextEditingController _name = TextEditingController();
  List<String> _names = <String>[];
  String _status = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String raw = prefs.getString('profiles_index') ?? '[]';
    List<String> names = <String>[];
    try {
      final dynamic d = jsonDecode(raw);
      if (d is List) {
        names = d.map((dynamic e) => e.toString()).toList();
      }
    } catch (_) {}
    if (mounted) {
      setState(() => _names = names);
    }
  }

  Future<void> _saveIndex(SharedPreferences prefs) =>
      prefs.setString('profiles_index', jsonEncode(_names));

  Future<void> _saveProfile() async {
    final String name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _status = 'Isi nama profil dulu.');
      return;
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Map<String, Object> snapshot = <String, Object>{};
    for (final String k in prefs.getKeys()) {
      if (k.startsWith('profile_') || k == 'profiles_index') {
        continue;
      }
      final Object? v = prefs.get(k);
      if (v != null) {
        snapshot[k] = v;
      }
    }
    await prefs.setString('profile_$name', jsonEncode(snapshot));
    if (!_names.contains(name)) {
      _names.add(name);
      await _saveIndex(prefs);
    }
    setState(() => _status = 'Profil $name disimpan.');
    await _load();
  }

  Future<void> _applyProfile(String name) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String raw = prefs.getString('profile_$name') ?? '';
    try {
      final dynamic d = jsonDecode(raw);
      if (d is Map) {
        for (final MapEntry<dynamic, dynamic> e in d.entries) {
          final String k = e.key.toString();
          final dynamic v = e.value;
          if (v is bool) {
            await prefs.setBool(k, v);
          } else if (v is int) {
            await prefs.setInt(k, v);
          } else if (v is double) {
            await prefs.setDouble(k, v);
          } else if (v is String) {
            await prefs.setString(k, v);
          } else if (v is List) {
            await prefs.setStringList(
              k,
              v.map((dynamic x) => x.toString()).toList(),
            );
          }
        }
      }
    } catch (_) {}
    await applySettings(await ReaderSettings.load());
    setState(() => _status = 'Profil $name dipakai.');
  }

  Future<void> _deleteProfile(String name) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('profile_$name');
    _names.remove(name);
    await _saveIndex(prefs);
    setState(() => _status = 'Profil $name dihapus.');
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Nama profil'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _saveProfile,
            child: const Text('Simpan profil saat ini'),
          ),
          if (_status.isNotEmpty) ListTile(title: Text(_status)),
          for (final String n in _names)
            ListTile(
              title: Text(n),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                tooltip: 'Hapus profil',
                onPressed: () => _deleteProfile(n),
              ),
              onTap: () => _applyProfile(n),
            ),
        ],
      ),
    );
  }
}
