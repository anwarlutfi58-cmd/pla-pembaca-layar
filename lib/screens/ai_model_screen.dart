import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/reader_channel.dart';

/// Model AI: endpoint OpenAI-compatible yang diatur pengguna
/// (URL, kunci, model disimpan hanya di HP ini) + uji kirim
/// pesan nyata ke endpoint itu.
class AiModelScreen extends StatefulWidget {
  const AiModelScreen({super.key});

  @override
  State<AiModelScreen> createState() => _AiModelScreenState();
}

class _AiModelScreenState extends State<AiModelScreen> {
  final TextEditingController _endpoint = TextEditingController();
  final TextEditingController _key = TextEditingController();
  final TextEditingController _model = TextEditingController();
  String _reply = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _endpoint.dispose();
    _key.dispose();
    _model.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _endpoint.text = prefs.getString('ai_endpoint') ?? '';
        _key.text = prefs.getString('ai_api_key') ?? '';
        _model.text = prefs.getString('ai_model') ?? '';
      });
    }
  }

  Future<void> _save() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('ai_endpoint', _endpoint.text.trim());
    await prefs.setString('ai_api_key', _key.text.trim());
    await prefs.setString('ai_model', _model.text.trim());
  }

  Future<void> _test() async {
    await _save();
    setState(() => _reply = 'Mengirim...');
    final String reply = await ReaderChannel.aiTest(
      endpoint: _endpoint.text.trim(),
      apiKey: _key.text.trim(),
      model: _model.text.trim(),
      prompt: 'Balas singkat: halo dari PLA',
    );
    if (mounted) {
      setState(() => _reply = reply);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Model AI')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _endpoint,
            decoration: const InputDecoration(
              labelText: 'URL endpoint (…/v1/chat/completions)',
            ),
          ),
          TextField(
            controller: _key,
            decoration: const InputDecoration(labelText: 'Kunci API'),
          ),
          TextField(
            controller: _model,
            decoration: const InputDecoration(labelText: 'Nama model'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _save, child: const Text('Simpan')),
          ElevatedButton(onPressed: _test, child: const Text('Uji kirim')),
          const SizedBox(height: 12),
          Text(_reply),
        ],
      ),
    );
  }
}
