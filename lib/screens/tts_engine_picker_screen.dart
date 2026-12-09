import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class TtsEnginePickerScreen extends StatelessWidget {
  const TtsEnginePickerScreen({
    super.key,
    required this.engines,
    required this.selectedPackage,
    required this.loaded,
  });

  final List<Map<String, String>> engines;
  final String selectedPackage;
  final bool loaded;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[
      Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          loaded
              ? 'Ditemukan ${engines.length} mesin TTS di HP ini.'
              : 'Memuat daftar mesin...',
          style: const TextStyle(fontSize: 17, height: 1.5),
        ),
      ),
      JieshuoRow(
        title: 'Mesin bawaan sistem',
        subtitle: 'Mesin TTS yang dipilih di Pengaturan TTS sistem.',
        selected: selectedPackage.isEmpty,
        onTap: () => Navigator.of(context).pop<String>(''),
      ),
      ...engines.map(
        (Map<String, String> engine) => JieshuoRow(
          title: engine['label'] ?? engine['package'] ?? '',
          value: engine['package'],
          selected: engine['package'] == selectedPackage,
          onTap: () =>
              Navigator.of(context).pop<String>(engine['package'] ?? ''),
        ),
      ),
    ];
    if (loaded && engines.isEmpty) {
      rows.add(
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Tidak ada mesin TTS lain yang terdeteksi di HP ini. '
            'Pasang mesin TTS dari Play Store bila perlu, lalu kembali '
            'ke sini.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
      );
    }
    return JieshuoPage(
      title: 'Pilih mesin tts',
      children: rows,
    );
  }
}
