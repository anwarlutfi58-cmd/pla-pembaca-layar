import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';

/// Beranda: status layanan, status perlindungan latar belakang, tombol
/// mulai/berhenti membaca, dan jalan pintas ke Pengaturan Aksesibilitas.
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
        _message =
            'Layar Aksesibilitas dibuka. Cari "PLA Pembaca Layar" lalu nyalakan.';
      });
    } on PlatformException {
      setState(() {
        _message =
            'Tidak bisa membuka Pengaturan. Buka sendiri: Pengaturan, Aksesibilitas, PLA Pembaca Layar.';
      });
    }
  }

  Future<void> _requestBatteryExemption() async {
    try {
      await ReaderChannel.requestBatteryExemption();
      setState(() {
        _message =
            'Pilih "Izinkan" pada dialog pengecualian baterai, supaya sistem tidak mematikan layanan.';
      });
    } on PlatformException {
      setState(() {
        _message =
            'Tidak bisa membuka dialog baterai. Buka sendiri: Pengaturan, Baterai, PLA Pembaca Layar, lalu pilih "Tidak dioptimalkan".';
      });
    }
    await _refreshStatus();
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

  Future<void> _testVoice() async {
    try {
      await ReaderChannel.speak(
        'Ini suara PLA Pembaca Layar. Kecepatan ${widget.settings.rate.toStringAsFixed(1)}.',
      );
    } on PlatformException {
      setState(() {
        _message = 'Suara belum bisa dites karena layanan belum aktif.';
      });
    }
  }

  Widget _statusRow(String label, bool good, String goodText, String badText) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            good ? Icons.check_circle : Icons.warning,
            color: good
                ? const Color(0xFF0B6E4F)
                : const Color(0xFFB3261E),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$label: ${good ? goodText : badText}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool reading = widget.settings.readingEnabled && _serviceEnabled;
    final bool protected =
        _serviceEnabled && _foregroundActive && _batteryExempt;
    return Scaffold(
      appBar: AppBar(
        title: const Text('PLA Pembaca Layar'),
      ),
      body: Semantics(
        label: 'Beranda PLA Pembaca Layar',
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            Semantics(
              label: _serviceEnabled
                  ? 'Status layanan: aktif'
                  : 'Status layanan: mati',
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _serviceEnabled
                      ? const Color(0xFFE6F4EA)
                      : const Color(0xFFFDECEA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _serviceEnabled
                        ? const Color(0xFF0B6E4F)
                        : const Color(0xFFB3261E),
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
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _serviceEnabled
                          ? 'PLA Pembaca Layar sedang membaca layar untukmu.'
                          : 'Layanan belum diaktifkan. Aktifkan dulu di Pengaturan Aksesibilitas.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      reading ? 'Membaca: HIDUP' : 'Membaca: MATI',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              label: protected
                  ? 'Perlindungan latar belakang: lengkap'
                  : 'Perlindungan latar belakang: belum lengkap',
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2F8),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF1565C0),
                    width: 2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Perlindungan Latar Belakang',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Supaya layanan tidak sering mati sendiri.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    _statusRow(
                      'Layanan hidup',
                      _serviceEnabled,
                      'ya',
                      'tidak',
                    ),
                    _statusRow(
                      'Notifikasi tetap aktif',
                      _foregroundActive,
                      'ya',
                      'tidak',
                    ),
                    _statusRow(
                      'Pengecualian baterai',
                      _batteryExempt,
                      'sudah diberikan',
                      'belum diberikan',
                    ),
                    if (!protected) ...<Widget>[
                      const SizedBox(height: 12),
                      const Text(
                        'Kalau pengecualian baterai belum diberikan, sistem '
                        'bisa mematikan layanan saat HP menghemat baterai.',
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _serviceEnabled ? _toggleReading : null,
              child: Text(
                widget.settings.readingEnabled
                    ? 'Berhenti Membaca'
                    : 'Mulai Membaca',
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _openAccessibilitySettings,
              child: const Text('Buka Pengaturan Aksesibilitas'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _requestBatteryExemption,
              child: const Text('Minta Pengecualian Baterai'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _testVoice,
              child: const Text('Tes Suara'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _refreshStatus,
              child: const Text('Periksa Status Lagi'),
            ),
            if (_message.isNotEmpty) ...<Widget>[
              const SizedBox(height: 20),
              Semantics(
                liveRegion: true,
                label: _message,
                child: Text(
                  _message,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              'Cara cepat memakai:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              '1. Nyalakan layanan di Pengaturan Aksesibilitas.\n'
              '2. Beri pengecualian baterai supaya layanan tidak mati.\n'
              '3. Tekan Mulai Membaca.\n'
              '4. Sentuh layar untuk mendengar elemen di bawah jari.\n'
              '5. Geser bawah untuk elemen berikut, geser atas untuk '
              'elemen sebelumnya.\n'
              '6. Ketuk dua kali untuk mengaktifkan elemen.',
              style: TextStyle(fontSize: 17, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}
