import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class ContentFilterScreen extends StatefulWidget {
  const ContentFilterScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ContentFilterScreen> createState() => _ContentFilterScreenState();
}

class _ContentFilterScreenState extends State<ContentFilterScreen> {
  ReaderSettings get settings => widget.settings;
  final TextEditingController _wordController = TextEditingController();

  @override
  void dispose() {
    _wordController.dispose();
    super.dispose();
  }

  List<String> _words() {
    try {
      final dynamic raw = jsonDecode(settings.filterWordsJson);
      if (raw is List) {
        return raw.map((dynamic item) => item.toString()).toList();
      }
    } catch (_) {}
    return <String>[];
  }

  Future<void> _saveWords(List<String> words) async {
    settings.filterWordsJson = jsonEncode(words);
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _add() async {
    final String word = _wordController.text.trim();
    if (word.isEmpty) {
      return;
    }
    final List<String> words = _words();
    if (!words.contains(word)) {
      words.add(word);
      _wordController.clear();
      await _saveWords(words);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> words = _words();
    return JieshuoPage(
      title: 'Pengaturan penyaringan konten',
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: _wordController,
                decoration: const InputDecoration(
                  labelText: 'Kata yang tidak dibacakan',
                  hintText: 'Tulis satu kata',
                ),
                style: const TextStyle(fontSize: 19),
                onSubmitted: (_) => _add(),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _add,
                  child: const Text('Tambah ke penyaring'),
                ),
              ),
            ],
          ),
        ),
        if (words.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Belum ada kata yang disaring. Kata yang ditambahkan di '
              'sini tidak akan dibacakan.',
              style: TextStyle(fontSize: 17, height: 1.5),
            ),
          )
        else
          ...words.map(
            (String word) => JieshuoRow(
              title: word,
              subtitle: 'Ketuk untuk menghapus dari penyaring.',
              onTap: () async {
                final List<String> next = _words();
                next.remove(word);
                await _saveWords(next);
              },
            ),
          ),
      ],
    );
  }
}
