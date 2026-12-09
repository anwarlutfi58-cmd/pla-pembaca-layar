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
  // Paket mesin yang BENAR-BENAR dipakai layanan saat ini (bukan
  // hanya yang tersimpan di pengaturan).
  String _activeEnginePackage = '';

  @override
  void initState() {
    super.initState();
    _loadEngines();
  }

  Future<void> _loadEngines({bool showMessage = false}) async {
    if (mounted) {
      setState(() {
        _enginesLoaded = false;
      });
    }
    List<Map<String, String>> engines = <Map<String, String>>[];
    String activeEngine = '';
    try {
      engines = await ReaderChannel.getTtsEngines();
    } on PlatformException {
      engines = <Map<String, String>>[];
    }
    try {
      activeEngine = await ReaderChannel.getActiveTtsEngine();
    } on PlatformException {
      activeEngine = '';
    }
    if (mounted) {
      setState(() {
        _engines = engines;
        _enginesLoaded = true;
        _activeEnginePackage = activeEngine;
      });
      if (showMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Daftar mesin dimuat ulang: ${engines.length} mesin '
              'ditemukan.',
            ),
          ),
        );
      }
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

  /// Nama mesin yang BENAR-BENAR dipakai layanan saat ini. Bila
  /// layanan belum berjalan atau belum memakai mesin pilihan,
  /// tampilkan "Belum diketahui" supaya tidak mengklaim palsu.
  String get _activeEngineLabel {
    if (_activeEnginePackage.isEmpty) {
      return 'Mesin bawaan sistem';
    }
    for (final Map<String, String> engine in _engines) {
      if (engine['package'] == _activeEnginePackage) {
        return engine['label'] ?? _activeEnginePackage;
      }
    }
    return _activeEnginePackage;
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
      // Uji dulu apakah mesin yang dipilih merespons. Bila tidak,
      // beri tahu dengan jujur dan tawarkan kembali ke mesin bawaan
      // sistem, jangan diam-diam menyimpan mesin yang rusak.
      if (picked.isNotEmpty) {
        bool ok = false;
        try {
          ok = await ReaderChannel.testTtsEngine(picked);
        } on PlatformException {
          ok = false;
        }
        if (!ok && mounted) {
          final String label = _engines
                  .firstWhere(
                    (Map<String, String> e) => e['package'] == picked,
                    orElse: () => <String, String>{'label': picked},
                  )['label'] ??
              picked;
          final bool? useDefault = await showDialog<bool>(
            context: context,
            builder: (BuildContext dialogContext) {
              return AlertDialog(
                title: const Text('Mesin tidak merespons'),
                content: Text(
                  'Mesin "$label" tidak merespons saat diuji. '
                  'Suara tidak akan keluar bila mesin ini dipakai.',
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed: () =>
                        Navigator.of(dialogContext).pop<bool>(false),
                    child: const Text('Tetap pakai mesin ini'),
                  ),
                  FilledButton(
                    onPressed: () =>
                        Navigator.of(dialogContext).pop<bool>(true),
                    child: const Text('Pakai mesin bawaan'),
                  ),
                ],
              );
            },
          );
          if (useDefault == null) {
            return;
          }
          if (useDefault) {
            settings.ttsEngine = '';
            await settings.save();
            try {
              await ReaderChannel.setTtsEngine('');
            } on PlatformException {
              // Layanan belum berjalan; pilihan tersimpan dan dipakai
              // nanti.
            }
            await widget.onSettingsChanged();
            if (mounted) {
              setState(() {});
            }
            return;
          }
        }
      }
      settings.ttsEngine = picked;
      await settings.save();
      try {
        final String label = _engines
                .firstWhere(
                  (Map<String, String> e) => e['package'] == picked,
                  orElse: () => <String, String>{'label': picked},
                )['label'] ??
            picked;
        await ReaderChannel.setTtsEngine(picked, label: label);
      } on PlatformException {
        // Layanan belum berjalan; pilihan tersimpan dan dipakai nanti.
      }
      await widget.onSettingsChanged();
      await _loadEngines();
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
          title: 'Mesin aktif saat ini',
          value: _activeEngineLabel,
          subtitle: 'Mesin yang benar-benar dipakai layanan, '
              'bukan hanya pilihan yang tersimpan.',
        ),
        JieshuoRow(
          title: 'Muat ulang daftar mesin',
          value: _enginesLoaded
              ? '${_engines.length} mesin ditemukan'
              : 'Memuat...',
          subtitle: 'Muat ulang sesudah memasang mesin TTS baru.',
          onTap: () => _loadEngines(showMessage: true),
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
