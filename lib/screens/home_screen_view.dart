part of 'home_screen.dart';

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

class _HomeScreenState extends State<HomeScreen>
    with WidgetsBindingObserver {
  bool _serviceEnabled = false;
  bool _batteryExempt = false;
  bool _foregroundActive = false;
  bool _checking = true;
  String _message = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Begitu aplikasi kembali ke depan — misalnya sesudah pengguna
  /// menyalakan layanan di Pengaturan Aksesibilitas sistem — periksa
  /// lagi statusnya supaya tombol langsung aktif tanpa harus
  /// membuka ulang aplikasi.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshStatus();
    }
  }

  Future<void> _refreshStatus() async {
    bool enabled = false;
    bool batteryExempt = false;
    bool foregroundActive = false;
    bool nativeReading = false;
    try {
      enabled = await ReaderChannel.isServiceEnabled();
      batteryExempt = await ReaderChannel.isBatteryExemptionGranted();
      final Map<String, dynamic> status = await ReaderChannel.getStatus();
      foregroundActive = status['foregroundActive'] as bool? ?? false;
      nativeReading = status['reading'] as bool? ?? false;
    } on PlatformException {
      enabled = false;
    }
    // Layanan yang baru dinyalakan langsung membaca (otomatis aktif
    // di native). Samakan tombol di aplikasi supaya tidak tertinggal:
    // bila layanan membaca tapi pengaturan aplikasi masih "mati",
    // perbarui pengaturan aplikasi.
    if (enabled && nativeReading && !widget.settings.readingEnabled) {
      widget.settings.readingEnabled = true;
      await widget.settings.save();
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
      // Tombol ini hanya jeda/lanjutkan, bukan syarat supaya gerakan
      // jalan: begitu layanan dinyalakan di sistem, membaca sudah
      // otomatis hidup.
      _message = turningOn
          ? 'Membaca dilanjutkan. Sentuh layar untuk mendengar elemen '
              'di bawah jari.'
          : 'Membaca dijeda. Layanan masih menyala, jadi mode jelajah '
              'sentuhan tetap aktif.';
    });
  }

  /// Bacakan satu kalimat tes lewat layanan, supaya pengguna bisa
  /// memastikan suara jalan tanpa harus menggeser dulu.
  Future<void> _testVoice() async {
    if (!_serviceEnabled) {
      setState(() {
        _message = 'Layanan belum aktif. Nyalakan dulu di Pengaturan '
            'Aksesibilitas.';
      });
      return;
    }
    try {
      await ReaderChannel.speak(
        'Tes suara. PLA Pembaca Layar sudah bisa membacakan.',
      );
    } on PlatformException {
      if (mounted) {
        setState(() {
          _message = 'Suara belum bisa diuji. Coba lagi sebentar lagi.';
        });
      }
    }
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
                    ?.withOpacity(0.7),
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

  static const int _menuCount = 14; // 1 kartu status + 13 menu.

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
              if (!_serviceEnabled)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _openAccessibilitySettings,
                    child: const Text('Nyalakan Layanan di Pengaturan'),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _toggleReading,
                    child: Text(
                      widget.settings.readingEnabled
                          ? 'Jeda Membaca'
                          : 'Lanjutkan Membaca',
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _testVoice,
                      child: const Text('Tes suara'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        setState(() {
                          _checking = true;
                        });
                        await _refreshStatus();
                      },
                      child: const Text('Periksa status'),
                    ),
                  ),
                ],
              ),
              // Peringatan bila membaca dijeda sementara layanannya
              // masih menyala: mode jelajah sentuhan tetap aktif dan
              // HP terasa berbeda. Pengguna bisa melanjutkan membaca
              // atau mematikan layanannya di Pengaturan Aksesibilitas.
              if (_serviceEnabled && !widget.settings.readingEnabled) ...<Widget>[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4A3600),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFFFC107),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Perhatian: membaca sedang dijeda, tetapi '
                        'layanan masih menyala sehingga mode jelajah '
                        'sentuhan tetap aktif dan layar terasa berbeda.',
                        style: TextStyle(fontSize: 16, height: 1.4),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _openAccessibilitySettings,
                          child: const Text(
                            'Buka Pengaturan Aksesibilitas',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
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
          'Umum',
          () => _open(
            GeneralSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 1:
        return _menuRow(
          'Suara',
          () => _open(
            TtsSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 2:
        return _menuRow(
          'Balik',
          () => _open(
            FeedbackSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 3:
        return _menuRow(
          'Tindakan',
          () => _open(
            ActionsSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 4:
        return _menuRow(
          'Konten',
          () => _open(
            ContentSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 5:
        return _menuRow(
          'Notifikasi',
          () => _open(
            NotificationSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 6:
        return _menuRow(
          'Lanjutan',
          () => _open(
            AdvancedSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 7:
        return _menuRow(
          'Alat',
          () => _open(
            ToolsScreen(settings: settings),
          ),
        );
      case 8:
        return _menuRow(
          'Unduh',
          () => _open(
            const TranslationScreen(),
          ),
        );
      case 9:
        return _menuRow(
          'Lainnya',
          () => _open(
            OtherSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 10:
        return _menuRow(
          'Aksesibilitas',
          _openAccessibilitySettings,
        );
      case 11:
        return _menuRow(
          'Pengguna',
          () => _open(
            AboutScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      default:
        return _menuRow(
          'Bantuan',
          () => _open(const HelpScreen()),
        );
    }
  }
}
