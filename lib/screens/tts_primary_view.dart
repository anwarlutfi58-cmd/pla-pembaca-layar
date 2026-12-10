import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/number_choices.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/number_choice_screen.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';
import 'tts_engine_picker_screen.dart';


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
    // Selaraskan centang dengan mesin AKTUAL dari layanan: bila
    // layanan berjalan dan mesin aktifnya beda dari pilihan
    // tersimpan (mis. mesin pilihan gagal dipakai dan layanan
    // jatuh ke bawaan), pilihan di UI dikoreksi ke mesin aktual
    // supaya centang tidak lagi berbohong.
    try {
      final Map<String, Object> status =
          await ReaderChannel.getTtsEngineStatus();
      final bool running = status['running'] == true;
      final String active = status['active'] as String? ?? '';
      final String requested = status['requested'] as String? ?? '';
      // Hanya selaraskan bila layanan sudah menetap: nilai yang
      // diminta layanan sama dengan yang aktif di layanan. Bila
      // masih beda, layanan sedang berganti mesin — jangan ganggu.
      if (running && requested == active && active != settings.ttsEngine) {
        settings.ttsEngine = active;
        await settings.save();
        activeEngine = active;
        if (mounted && showMessage) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Mesin yang aktif di layanan: '
                '${active.isEmpty ? 'Mesin bawaan sistem' : active}. '
                'Pilihan diselaraskan.',
              ),
            ),
          );
        }
      }
    } on PlatformException {
      // Layanan belum berjalan; tidak ada yang diselaraskan.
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


  Future<int?> _pickNumber({
    required String title,
    required List<int> numbers,
    required int selected,
    String? subtitle,
  }) async {
    return Navigator.of(context).push<int>(
      MaterialPageRoute<int>(
        builder: (BuildContext c) => NumberChoiceScreen(
          title: title,
          numbers: numbers,
          selected: selected,
          subtitle: subtitle,
        ),
      ),
    );
  }

  Future<void> _editRate() async {
    final int? n = await _pickNumber(
      title: 'Kecepatan teks ke ucapan',
      numbers: NumberChoices.hundred,
      selected: NumberChoices.rateToNumber(settings.rate),
    );
    if (n != null) {
      settings.rate = NumberChoices.rateToInternal(n);
      await _save();
    }
  }

  Future<void> _editVolume() async {
    final int? n = await _pickNumber(
      title: 'Volume teks ke ucapan',
      numbers: NumberChoices.hundred,
      selected: NumberChoices.volumeToNumber(settings.volume),
      subtitle: 'Volume suara bacaan layanan. '
          'Terpisah dari Volume musik.',
    );
    if (n != null) {
      settings.volume = NumberChoices.volumeToInternal(n);
      await _save();
    }
  }

  Future<void> _editPitch() async {
    final int? n = await _pickNumber(
      title: 'Nada teks ke ucapan',
      numbers: NumberChoices.pitchNumbers,
      selected: NumberChoices.pitchToNumber(settings.pitch),
    );
    if (n != null) {
      settings.pitch = NumberChoices.pitchToInternal(n);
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
          title: 'Pilih mesin teks ke ucapan',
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
          subtitle: 'Semua konten menggunakan mesin utama.',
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
