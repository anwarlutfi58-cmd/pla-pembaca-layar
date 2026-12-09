import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  ReaderSettings get settings => widget.settings;
  final TextEditingController _wordController = TextEditingController();
  final TextEditingController _pronunciationController =
      TextEditingController();

  @override
  void dispose() {
    _wordController.dispose();
    _pronunciationController.dispose();
    super.dispose();
  }

  Map<String, String> _entries() {
    try {
      final dynamic raw = jsonDecode(settings.dictionaryJson);
      if (raw is Map<String, dynamic>) {
        return raw.map(
          (String key, dynamic value) =>
              MapEntry(key, value.toString()),
        );
      }
    } catch (_) {}
    return <String, String>{};
  }

  Future<void> _saveEntries(Map<String, String> entries) async {
    settings.dictionaryJson = jsonEncode(entries);
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _add() async {
    final String word = _wordController.text.trim();
    final String pronunciation = _pronunciationController.text.trim();
    if (word.isEmpty || pronunciation.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi dulu kata dan cara mengucapkannya.'),
        ),
      );
      return;
    }
    final Map<String, String> entries = _entries();
    entries[word] = pronunciation;
    _wordController.clear();
    _pronunciationController.clear();
    await _saveEntries(entries);
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, String> entries = _entries();
    return JieshuoPage(
      title: 'Pengaturan kamus',
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: _wordController,
                decoration: const InputDecoration(
                  labelText: 'Kata',
                  hintText: 'Misalnya: PLA',
                ),
                style: const TextStyle(fontSize: 19),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pronunciationController,
                decoration: const InputDecoration(
                  labelText: 'Cara mengucapkan',
                  hintText: 'Misalnya: pe el a',
                ),
                style: const TextStyle(fontSize: 19),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _add,
                  child: const Text('Tambah ke kamus'),
                ),
              ),
            ],
          ),
        ),
        if (entries.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Kamus masih kosong. Kata yang ditambahkan di sini akan '
              'dibacakan dengan pengucapan yang Anda tulis.',
              style: TextStyle(fontSize: 17, height: 1.5),
            ),
          )
        else
          ...entries.entries.map(
            (MapEntry<String, String> entry) => JieshuoRow(
              title: entry.key,
              value: entry.value,
              subtitle: 'Ketuk untuk menghapus dari kamus.',
              onTap: () async {
                final Map<String, String> next = _entries();
                next.remove(entry.key);
                await _saveEntries(next);
              },
            ),
          ),
      ],
    );
  }
}
