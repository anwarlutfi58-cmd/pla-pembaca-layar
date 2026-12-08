import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/about_screen.dart';
import 'package:pla_pembaca_layar/screens/advanced_tools_screens.dart';
import 'package:pla_pembaca_layar/screens/category_settings_screens.dart';
import 'package:pla_pembaca_layar/screens/content_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/general_settings_screen.dart';
import 'package:pla_pembaca_layar/screens/help_screen.dart';
import 'package:pla_pembaca_layar/screens/tts_settings_screen.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Beranda PLA Pembaca Layar — meniru Beranda Jieshuo itu sendiri
/// (bukan layar Pengaturan): judul aplikasi di atas, lalu daftar menu
/// yang rapi. TIDAK ADA tombol "Beranda" di navigasi: Beranda ini
/// adalah daftar menunya, dan tombol kembali dari layar mana pun
/// membawa ke daftar ini.
///
/// Di atas daftar hanya ada satu kartu status layanan yang SINGKAT
/// (layanan hidup/mati + perlindungan latar belakang), tanpa teks
/// panjang yang menumpuk.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _serviceEnabled = false;
  bool _batteryExempt = false;
  bool _foregroundActive = false;
  bool _checking = true;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _refreshStatus();
  }

  Future<void> _refreshStatus() async {
    bool enabled = false;
    bool batteryExempt = false;
    bool foregroundActive = false;
    try {
      enabled = await ReaderChannel.isServiceEnabled();
      batteryExempt = await ReaderChannel.isBatteryExemptionGranted();
      final Map<String, dynamic> status = await ReaderChannel.getStatus();
      foregroundActive = status['foregroundActive'] as bool? ?? false;
    } on PlatformException {
      enabled = false;
    }
    if (mounted) {
      setState(() {
        _serviceEnabled = enabled;
        _batteryExempt = batteryExempt;
        _foregroundActive = foregroundActive;
        _checking = false;
      });
    }
  }

  Future<void> _openAccessibilitySettings() async {
    try {
      await ReaderChannel.openAccessibilitySettings();
      setState(() {
        _message = 'Layar Aksesibilitas dibuka. Cari "PLA Pembaca Layar" '
            'lalu nyalakan.';
      });
    } on PlatformException {
      setState(() {
        _message = 'Tidak bisa membuka Pengaturan. Buka sendiri: '
            'Pengaturan, Aksesibilitas, PLA Pembaca Layar.';
      });
    }
  }

  Future<void> _toggleReading() async {
    final bool turningOn = !widget.settings.readingEnabled;
    bool ok = false;
    try {
      if (turningOn) {
        ok = await ReaderChannel.startReading();
      } else {
        await ReaderChannel.stopReading();
        ok = true;
      }
    } on PlatformException {
      ok = false;
    }
    if (!mounted) {
      return;
    }
    if (turningOn && !ok) {
      setState(() {
        _message =
            'Layanan belum aktif. Nyalakan dulu di Pengaturan Aksesibilitas.';
      });
      return;
    }
    widget.settings.readingEnabled = turningOn;
    await widget.settings.save();
    await widget.onSettingsChanged();
    setState(() {
      _message = turningOn
          ? 'Membaca dimulai. Sentuh layar untuk mendengar elemen di bawah jari.'
          : 'Membaca dihentikan.';
    });
  }

  void _open(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => screen,
      ),
    );
  }

  Widget _menuRow(String title, VoidCallback onTap) {
    return JieshuoRow(
      title: title,
      onTap: () async {
        await _refreshStatus();
        onTap();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool reading = widget.settings.readingEnabled && _serviceEnabled;
    final bool protected =
        _serviceEnabled && _foregroundActive && _batteryExempt;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('PLA Pembaca Layar'),
            Text(
              'Versi 1.0.0',
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color
                    ?.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          Semantics(
            label: 'Kirim masukan ke pengembang',
            button: true,
            child: TextButton(
              onPressed: () => _open(
                AboutScreen(
                  settings: widget.settings,
                  onSettingsChanged: widget.onSettingsChanged,
                ),
              ),
              child: const Text('KIRIM MASUKAN'),
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: _menuCount,
        separatorBuilder: (BuildContext context, int index) =>
            const Divider(height: 1),
        itemBuilder: (BuildContext context, int index) {
          if (index == 0) {
            return _statusCard(reading, protected);
          }
          return _menuItem(index - 1);
        },
      ),
    );
  }

  static const int _menuCount = 15; // 1 kartu status + 14 menu.

  Widget _statusCard(bool reading, bool protected) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Semantics(
        label: _serviceEnabled
            ? 'Status layanan: aktif'
            : 'Status layanan: mati',
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _serviceEnabled
                ? const Color(0xFF1B3A2E)
                : const Color(0xFF3A1F1F),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _serviceEnabled
                  ? const Color(0xFF4CAF50)
                  : const Color(0xFFE57373),
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                _checking
                    ? 'Memeriksa status layanan...'
                    : _serviceEnabled
                        ? 'Layanan AKTIF'
                        : 'Layanan MATI',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                reading ? 'Membaca: HIDUP' : 'Membaca: MATI',
                style: const TextStyle(fontSize: 17),
              ),
              Text(
                protected
                    ? 'Perlindungan latar belakang: lengkap'
                    : 'Perlindungan latar belakang: belum lengkap',
                style: const TextStyle(fontSize: 17),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _serviceEnabled ? _toggleReading : null,
                  child: Text(
                    widget.settings.readingEnabled
                        ? 'Berhenti Membaca'
                        : 'Mulai Membaca',
                  ),
                ),
              ),
              if (_message.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  label: _message,
                  child: Text(
                    _message,
                    style: const TextStyle(fontSize: 16, height: 1.4),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuItem(int index) {
    final ReaderSettings settings = widget.settings;
    switch (index) {
      case 0:
        return _menuRow(
          'Pengaturan umum',
          () => _open(
            GeneralSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 1:
        return _menuRow(
          'Pengaturan teks ke ucapan',
          () => _open(
            TtsSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 2:
        return _menuRow(
          'Pengaturan umpan balik',
          () => _open(
            FeedbackSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 3:
        return _menuRow(
          'Pengaturan tindakan',
          () => _open(
            ActionsSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 4:
        return _menuRow(
          'Pengaturan pengucapan konten',
          () => _open(
            ContentSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 5:
        return _menuRow(
          'Pengaturan pemberitahuan',
          () => _open(
            NotificationSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 6:
        return _menuRow(
          'Pengaturan lanjutan',
          () => _open(
            AdvancedSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 7:
        return _menuRow(
          'Ekstensi',
          () => _open(
            const ComingSoonScreen(
              title: 'Ekstensi',
              description: 'Ekstensi belum tersedia di versi ini. '
                  'Ekstensi yang direncanakan antara lain OCR (membaca '
                  'teks dari gambar). Terjemahan sudah tersedia: lihat '
                  '"Unduh fitur tambahan" di Beranda untuk mengunduh '
                  'model bahasa.',
            ),
          ),
        );
      case 8:
        return _menuRow(
          'Plugin dan peralatan',
          () => _open(
            ToolsScreen(settings: settings),
          ),
        );
      case 9:
        return _menuRow(
          'Unduh fitur tambahan',
          () => _open(
            const TranslationScreen(),
          ),
        );
      case 10:
        return _menuRow(
          'Pengaturan lainnya',
          () => _open(
            OtherSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 11:
        return _menuRow(
          'Pengaturan aksesibilitas',
          _openAccessibilitySettings,
        );
      case 12:
        return _menuRow(
          'Pusat pengguna',
          () => _open(
            AboutScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      default:
        return _menuRow(
          'Bantuan dan umpan balik',
          () => _open(const HelpScreen()),
        );
    }
  }
}
