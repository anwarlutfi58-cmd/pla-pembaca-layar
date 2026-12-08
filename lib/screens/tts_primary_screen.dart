import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Layar "Teks ke ucapan utama", meniru layar yang sama di Jieshuo:
/// pilih mesin TTS, kecepatan, volume, nada, pengecilan audio,
/// volume aksesibilitas, sensor kedekatan, sentuh untuk berhenti.
class TtsPrimaryScreen extends StatefulWidget {
  const TtsPrimaryScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<TtsPrimaryScreen> createState() => _TtsPrimaryScreenState();
}

class _TtsPrimaryScreenState extends State<TtsPrimaryScreen> {
  ReaderSettings get settings => widget.settings;
  List<Map<String, String>> _engines = <Map<String, String>>[];
  bool _enginesLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadEngines();
  }

  Future<void> _loadEngines() async {
    List<Map<String, String>> engines = <Map<String, String>>[];
    try {
      engines = await ReaderChannel.getTtsEngines();
    } on PlatformException {
      engines = <Map<String, String>>[];
    }
    if (mounted) {
      setState(() {
        _engines = engines;
        _enginesLoaded = true;
      });
    }
  }

  String get _engineLabel {
    if (settings.ttsEngine.isEmpty) {
      return 'Mesin bawaan sistem';
    }
    for (final Map<String, String> engine in _engines) {
      if (engine['package'] == settings.ttsEngine) {
        return engine['label'] ?? settings.ttsEngine;
      }
    }
    return settings.ttsEngine;
  }

  Future<void> _save() async {
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _editRate() async {
    final double? next = await showNumberEditor(
      context,
      title: 'Kecepatan teks ke ucapan',
      current: settings.rate,
      min: 0.5,
      max: 2.0,
      divisions: 15,
      format: (double value) => '${(value * 100).round()}',
    );
    if (next != null) {
      settings.rate = next;
      await _save();
    }
  }

  Future<void> _editVolume() async {
    final double? next = await showNumberEditor(
      context,
      title: 'Volume teks ke ucapan',
      current: settings.volume,
      min: 0.1,
      max: 1.0,
      divisions: 9,
      format: (double value) => '${(value * 100).round()}',
    );
    if (next != null) {
      settings.volume = next;
      await _save();
    }
  }

  Future<void> _editPitch() async {
    final double? next = await showNumberEditor(
      context,
      title: 'Nada teks ke ucapan',
      current: settings.pitch,
      min: 0.5,
      max: 1.5,
      divisions: 10,
      format: (double value) => '${(value * 100).round()}',
    );
    if (next != null) {
      settings.pitch = next;
      await _save();
    }
  }

  Future<void> _pickEngine() async {
    final String? picked = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (BuildContext context) => TtsEnginePickerScreen(
          engines: _engines,
          selectedPackage: settings.ttsEngine,
          loaded: _enginesLoaded,
        ),
      ),
    );
    if (picked != null && picked != settings.ttsEngine) {
      settings.ttsEngine = picked;
      await settings.save();
      try {
        await ReaderChannel.setTtsEngine(picked);
      } on PlatformException {
        // Layanan belum berjalan; pilihan tersimpan dan dipakai nanti.
      }
      await widget.onSettingsChanged();
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Teks ke ucapan utama',
      children: <Widget>[
        JieshuoRow(
          title: 'Pilih mesin tts',
          value: _engineLabel,
          selected: true,
          onTap: _pickEngine,
        ),
        JieshuoRow(
          title: 'Buka $_engineLabel',
          onTap: () async {
            try {
              await ReaderChannel.openTtsSettings();
            } on PlatformException {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Tidak bisa membuka Pengaturan TTS sistem. '
                      'Buka sendiri: Pengaturan, Teks ke ucapan.',
                    ),
                  ),
                );
              }
            }
          },
        ),
        JieshuoRow(
          title: 'Gunakan mesin TTS tunggal:',
          subtitle: 'Semua konten menggunakan tts utama.',
          checked: settings.singleTtsEngine,
          onChecked: (bool value) {
            settings.singleTtsEngine = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Kecepatan teks ke suara:',
          value: settings.rate
              .toStringAsFixed(1)
              .replaceFirst('.0', ''),
          onTap: _editRate,
        ),
        JieshuoRow(
          title: 'Kecepatan teks ke ucapan:',
          value: '${settings.ratePercent}',
          onTap: _editRate,
        ),
        JieshuoRow(
          title: 'Volume teks ke ucapan:',
          value: '${settings.volumePercent}',
          onTap: _editVolume,
        ),
        JieshuoRow(
          title: 'Nada teks ke ucapan:',
          value: '${settings.pitchPercent}',
          onTap: _editPitch,
        ),
        JieshuoRow(
          title: 'Pengecilan audio:',
          subtitle: 'Mengecilkan audio lain saat berbicara.',
          checked: settings.duckAudio,
          onChecked: (bool value) {
            settings.duckAudio = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gunakan volume aksesibilitas.',
          checked: settings.accessibilityVolume,
          onChecked: (bool value) {
            settings.accessibilityVolume = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gunakan sensor kedekatan:',
          subtitle: 'Berhenti membaca ketika sensor kedekatan disentuh.',
          checked: settings.proximitySensor,
          onChecked: (bool value) {
            settings.proximitySensor = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Sentuh layar untuk menghentikan ucapan.',
          checked: settings.touchToStop,
          onChecked: (bool value) {
            settings.touchToStop = value;
            _save();
          },
        ),
      ],
    );
  }
}

/// Pemilih mesin TTS: daftar mesin yang terpasang di HP ini plus
/// pilihan "Mesin bawaan sistem". Bila tidak ada mesin yang terdeteksi,
/// ditampilkan jujur.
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
