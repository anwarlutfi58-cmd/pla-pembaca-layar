import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/menu_l.dart';
import '../services/reader_channel.dart';

/// Pengatur isi satu menu gestur L: centang tampil/tidak,
/// naik/turun urutan, dan kembalikan ke bawaan. Perubahan langsung
/// disimpan dan dikirim ke layanan (setPref lmenu_<jenis>).
class LMenuEditor extends StatefulWidget {
  const LMenuEditor({super.key, required this.kind, required this.title});

  final String kind;
  final String title;

  @override
  State<LMenuEditor> createState() => _LMenuEditorState();
}

class _LMenuEditorState extends State<LMenuEditor> {
  List<String> _order = <String>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String raw = prefs.getString(MenuL.prefKey(widget.kind)) ?? '';
    List<String> ids = <String>[];
    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is List) {
        ids = decoded.map((dynamic e) => e.toString()).toList();
      }
    } catch (_) {}
    final List<String> allowed =
        MenuL.assignable[widget.kind] ?? <String>[];
    ids = ids.where(allowed.contains).toList();
    if (ids.isEmpty) {
      ids = List<String>.from(MenuL.defaults[widget.kind] ?? <String>[]);
    }
    // Urutan tampil: item terpilih dulu sesuai konfigurasi, lalu
    // sisa fungsi yang boleh ditetapkan (belum tampil).
    final List<String> rest =
        allowed.where((String id) => !ids.contains(id)).toList();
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

  List<String> get _selected =>
      _order.where((String id) => !_hidden.contains(id)).toList();

  final Set<String> _hidden = <String>{};

  Future<void> _save() async {
    final List<String> selected = _selected;
    final String raw = jsonEncode(selected);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(MenuL.prefKey(widget.kind), raw);
    await ReaderChannel.setPref(MenuL.prefKey(widget.kind), raw);
  }

  Future<void> _reset() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(MenuL.prefKey(widget.kind));
    await ReaderChannel.setPref(MenuL.prefKey(widget.kind), '');
    _hidden.clear();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        children: <Widget>[
          for (int i = 0; i < _order.length; i++)
            ListTile(
              title: Text(MenuL.functions[_order[i]] ?? _order[i]),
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
            onTap: _reset,
          ),
        ],
      ),
    );
  }
}
