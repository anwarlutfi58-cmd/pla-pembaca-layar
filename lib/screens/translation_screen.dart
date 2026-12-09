import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class TranslationScreen extends StatefulWidget {
  const TranslationScreen({super.key});

  @override
  State<TranslationScreen> createState() => _TranslationScreenState();
}

class _TranslationScreenState extends State<TranslationScreen> {
  List<Map<String, String>> _languages = <Map<String, String>>[];
  Map<String, String> _status = <String, String>{};
  final Set<String> _downloading = <String>{};
  String _fromCode = 'id';
  String _toCode = 'en';
  String _output = '';
  String _message = '';
  bool _loading = true;
  bool _translating = false;
  final TextEditingController _inputController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  String _nameOf(String code) {
    for (final Map<String, String> language in _languages) {
      if (language['code'] == code) {
        return language['name'] ?? code;
      }
    }
    return code;
  }

  Future<void> _load() async {
    List<Map<String, String>> languages = <Map<String, String>>[];
    Map<String, String> status = <String, String>{};
    try {
      languages = await ReaderChannel.getTranslationLanguages();
      final List<String> codes = languages
          .map((Map<String, String> item) => item['code'] ?? '')
          .where((String code) => code.isNotEmpty)
          .toList();
      status = await ReaderChannel.getTranslationModelStatus(codes);
    } on PlatformException {
      languages = <Map<String, String>>[];
    }
    if (mounted) {
      setState(() {
        _languages = languages;
        _status = status;
        _loading = false;
      });
    }
  }

  Future<void> _download(String code) async {
    setState(() {
      _downloading.add(code);
      _message = 'Mengunduh model ${_nameOf(code)}...';
    });
    bool ok = false;
    try {
      ok = await ReaderChannel.downloadTranslationModel(code);
    } on PlatformException {
      ok = false;
    }
    if (mounted) {
      setState(() {
        _downloading.remove(code);
        _message = ok
            ? 'Model ${_nameOf(code)} sudah diunduh.'
            : 'Gagal mengunduh model ${_nameOf(code)}. Periksa internet '
                'lalu coba lagi.';
      });
      await _load();
    }
  }

  Future<void> _delete(String code) async {
    bool ok = false;
    try {
      ok = await ReaderChannel.deleteTranslationModel(code);
    } on PlatformException {
      ok = false;
    }
    if (mounted) {
      setState(() {
        _message = ok
            ? 'Model ${_nameOf(code)} sudah dihapus.'
            : 'Gagal menghapus model ${_nameOf(code)}.';
      });
      await _load();
    }
  }

  Future<void> _pickLanguage({required bool isSource}) async {
    final List<Map<String, String>> languages = _languages;
    if (languages.isEmpty) {
      return;
    }
    final String current = isSource ? _fromCode : _toCode;
    final int currentIndex = languages.indexWhere(
      (Map<String, String> item) => item['code'] == current,
    );
    final int? next = await showDialog<int>(
      context: context,
      builder: (BuildContext dialogContext) {
        int temp = currentIndex < 0 ? 0 : currentIndex;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              title: Text(
                isSource ? 'Bahasa sumber' : 'Bahasa tujuan',
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: ListView.builder(
                  itemCount: languages.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Map<String, String> language = languages[index];
                    return RadioListTile<int>(
                      title: Text(
                        language['name'] ?? language['code'] ?? '',
                        style: const TextStyle(fontSize: 18),
                      ),
                      value: index,
                      groupValue: temp,
                      onChanged: (int? value) {
                        if (value != null) {
                          setState(() => temp = value);
                        }
                      },
                    );
                  },
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(temp),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
    if (next == null) {
      return;
    }
    setState(() {
      final String code = languages[next]['code'] ?? '';
      if (isSource) {
        _fromCode = code;
      } else {
        _toCode = code;
      }
    });
  }

  Future<void> _translate() async {
    final String text = _inputController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _message = 'Tulis dulu teks yang mau diterjemahkan.';
      });
      return;
    }
    setState(() {
      _translating = true;
      _message = 'Menerjemahkan... Bila model belum diunduh, model '
          'diunduh dulu.';
    });
    String? out;
    try {
      out = await ReaderChannel.translateText(text, _fromCode, _toCode);
    } on PlatformException {
      out = null;
    }
    if (mounted) {
      setState(() {
        _translating = false;
        if (out == null || out.isEmpty) {
          _output = '';
          _message = 'Terjemahan gagal. Periksa internet untuk mengunduh '
              'model, lalu coba lagi.';
        } else {
          _output = out;
          _message = '';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const JieshuoPage(
        title: 'Terjemahan',
        children: <Widget>[
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Memuat daftar bahasa...',
              style: TextStyle(fontSize: 18),
            ),
          ),
        ],
      );
    }
    return JieshuoPage(
      title: 'Terjemahan',
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Terjemahan lokal di HP memakai ML Kit Translate. Model '
            'bahasa diunduh sekali saat Anda memilih bahasa, sesudah itu '
            'terjemahan jalan offline tanpa internet. Kualitasnya '
            'terjemahan mesin lokal, bukan penerjemah manusia.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
        JieshuoRow(
          title: 'Bahasa sumber',
          value: _nameOf(_fromCode),
          onTap: () => _pickLanguage(isSource: true),
        ),
        JieshuoRow(
          title: 'Bahasa tujuan',
          value: _nameOf(_toCode),
          onTap: () => _pickLanguage(isSource: false),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: _inputController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Teks yang diterjemahkan',
                  hintText: 'Tulis teks di sini',
                ),
                style: const TextStyle(fontSize: 19),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _translating ? null : _translate,
                  child: Text(
                    _translating ? 'Menerjemahkan...' : 'Terjemahkan',
                  ),
                ),
              ),
              if (_output.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                Text(
                  _output,
                  style: const TextStyle(fontSize: 19, height: 1.5),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _output));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Terjemahan disalin ke papan klip.'),
                      ),
                    );
                  },
                  child: const Text('Salin terjemahan'),
                ),
              ],
              if (_message.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  _message,
                  style: const TextStyle(fontSize: 16, height: 1.4),
                ),
              ],
            ],
          ),
        ),
        const JieshuoGroupTitle('Model bahasa'),
        ..._languages.map(
          (Map<String, String> language) {
            final String code = language['code'] ?? '';
            final bool downloaded =
                _status[code] == 'downloaded';
            return JieshuoRow(
              title: language['name'] ?? code,
              subtitle: downloaded
                  ? 'Model sudah diunduh, terjemahan jalan offline. '
                      'Ketuk untuk menghapus model.'
                  : 'Ketuk untuk mengunduh model bahasa ini.',
              value: _downloading.contains(code)
                  ? 'sedang mengunduh...'
                  : downloaded
                      ? 'sudah diunduh'
                      : 'belum diunduh',
              onTap: downloaded
                  ? () => _delete(code)
                  : () => _download(code),
            );
          },
        ),
      ],
    );
  }
}
