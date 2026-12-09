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
      });
    }
    // batteryExempt/foregroundActive hanya dibaca untuk menyamakan
    // keadaan membaca; tidak ditampilkan sebagai teks status.
    if (batteryExempt || foregroundActive) {
      // (disengaja kosong: tidak ada tampilan status di Beranda.)
    }
  }

  Future<void> _openAccessibilitySettings() async {
    try {
      await ReaderChannel.openAccessibilitySettings();
    } on PlatformException {
      // Abaikan: pengguna bisa membuka Pengaturan sendiri.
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
      ),
      body: ListView.separated(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: _menuCount,
        separatorBuilder: (BuildContext context, int index) =>
            const Divider(height: 1),
        itemBuilder: (BuildContext context, int index) {
          return _menuItem(index);
        },
      ),
    );
  }

  static const int _menuCount = 14; // 14 menu, tanpa kartu status.

  Widget _menuItem(int index) {
    final ReaderSettings settings = widget.settings;
    switch (index) {
      case 0:
        return _menuRow(
          'Cari',
          () => _open(
            MenuSearchScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 1:
        return _menuRow(
          'Pengaturan umum',
          () => _open(
            GeneralSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 2:
        return _menuRow(
          'Pengaturan teks ke ucapan',
          () => _open(
            TtsSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 3:
        return _menuRow(
          'Pengaturan umpan balik',
          () => _open(
            FeedbackSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 4:
        return _menuRow(
          'Pengaturan tindakan',
          () => _open(
            ActionsSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 5:
        return _menuRow(
          'Pengaturan pengucapan konten',
          () => _open(
            ContentSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 6:
        return _menuRow(
          'Pengaturan notifikasi',
          () => _open(
            NotificationSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 7:
        return _menuRow(
          'Pengaturan lanjutan',
          () => _open(
            AdvancedSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 8:
        return _menuRow(
          'Unduh fitur tambahan',
          () => _open(
            const TranslationScreen(),
          ),
        );
      case 9:
        return _menuRow(
          'Pengaturan lainnya',
          () => _open(
            OtherSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 10:
        return _menuRow(
          'Pengaturan aksesibilitas',
          _openAccessibilitySettings,
        );
      case 11:
        return _menuRow(
          'Pusat pengguna',
          () => _open(
            AboutScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        );
      case 12:
        return _menuRow(
          'Ekstra',
          () => _open(
            Menu200ListScreen(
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
