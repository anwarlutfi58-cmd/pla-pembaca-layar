import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/about_screen.dart';
import 'package:pla_pembaca_layar/screens/advanced_tools_screens.dart';
import 'package:pla_pembaca_layar/screens/category_settings_screens.dart';
import 'package:pla_pembaca_layar/screens/content_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/general_settings_screen.dart';
import 'package:pla_pembaca_layar/screens/help_screen.dart';
import 'package:pla_pembaca_layar/screens/menu200/menu200_screens.dart';
import 'dart:convert';
import 'package:pla_pembaca_layar/screens/ekstensi_screen.dart';
import 'package:pla_pembaca_layar/screens/menu_search_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pla_pembaca_layar/screens/tts_settings_screen.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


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
  List<String>? _visibleTitles;
  int _homeColumns = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshStatus();
    _loadHomeConfig();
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
      _loadHomeConfig();
    }
  }

  Future<void> _refreshStatus() async {
    bool enabled = false;
    bool nativeReading = false;
    try {
      enabled = await ReaderChannel.isServiceEnabled();
      final Map<String, dynamic> status = await ReaderChannel.getStatus();
      nativeReading = status['reading'] as bool? ?? false;
    } on PlatformException {
      enabled = false;
    }
    // Layanan yang baru dinyalakan langsung membaca (otomatis aktif
    // di native). Samakan keadaan aplikasi supaya tidak tertinggal.
    // Status tidak ditampilkan sebagai teks di Beranda.
    if (enabled && nativeReading && !widget.settings.readingEnabled) {
      widget.settings.readingEnabled = true;
      await widget.settings.save();
    }
  }

  /// Kastumisasi menu utama + multi-kolom dari Pengaturan menu.
  Future<void> _loadHomeConfig() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? visible;
    final String raw = prefs.getString('home_menu_config') ?? '';
    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is List && decoded.isNotEmpty) {
        visible = decoded.map((dynamic e) => e.toString()).toList();
      }
    } catch (_) {}
    if (mounted) {
      setState(() {
        _visibleTitles = visible;
        _homeColumns = prefs.getInt('home_columns') ?? 1;
      });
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

  /// Semua menu Beranda (urutan bawaan resmi).
  List<MapEntry<String, VoidCallback>> _allEntries() {
    final ReaderSettings settings = widget.settings;
    final Future<void> Function() changed = widget.onSettingsChanged;
    return <MapEntry<String, VoidCallback>>[
      MapEntry<String, VoidCallback>(
        'Cari',
        () => _open(
          MenuSearchScreen(
            settings: settings,
            onSettingsChanged: changed,
          ),
        ),
      ),
      MapEntry<String, VoidCallback>(
        'Pengaturan umum',
        () => _open(
          GeneralSettingsScreen(
            settings: settings,
            onSettingsChanged: changed,
          ),
        ),
      ),
      MapEntry<String, VoidCallback>(
        'Pengaturan teks ke ucapan',
        () => _open(
          TtsSettingsScreen(
            settings: settings,
            onSettingsChanged: changed,
          ),
        ),
      ),
      MapEntry<String, VoidCallback>(
        'Pengaturan umpan balik',
        () => _open(
          FeedbackSettingsScreen(
            settings: settings,
            onSettingsChanged: changed,
          ),
        ),
      ),
      MapEntry<String, VoidCallback>(
        'Pengaturan tindakan',
        () => _open(
          ActionsSettingsScreen(
            settings: settings,
            onSettingsChanged: changed,
          ),
        ),
      ),
      MapEntry<String, VoidCallback>(
        'Pengaturan pengucapan konten',
        () => _open(
          ContentSettingsScreen(
            settings: settings,
            onSettingsChanged: changed,
          ),
        ),
      ),
      MapEntry<String, VoidCallback>(
        'Pengaturan notifikasi',
        () => _open(
          NotificationSettingsScreen(
            settings: settings,
            onSettingsChanged: changed,
          ),
        ),
      ),
      MapEntry<String, VoidCallback>(
        'Pengaturan lanjutan',
        () => _open(
          AdvancedSettingsScreen(
            settings: settings,
            onSettingsChanged: changed,
          ),
        ),
      ),
      MapEntry<String, VoidCallback>(
        'Ekstensi',
        () => _open(const EkstensiScreen()),
      ),
      MapEntry<String, VoidCallback>(
        'Plugin dan peralatan',
        () => _open(ToolsScreen(settings: settings)),
      ),
      MapEntry<String, VoidCallback>(
        'Unduh fitur tambahan',
        () => _open(const TranslationScreen()),
      ),
      MapEntry<String, VoidCallback>(
        'Pengaturan lainnya',
        () => _open(
          OtherSettingsScreen(
            settings: settings,
            onSettingsChanged: changed,
          ),
        ),
      ),
      MapEntry<String, VoidCallback>(
        'Pengaturan aksesibilitas',
        _openAccessibilitySettings,
      ),
      MapEntry<String, VoidCallback>(
        'Pusat pengguna',
        () => _open(
          AboutScreen(
            settings: settings,
            onSettingsChanged: changed,
          ),
        ),
      ),
      MapEntry<String, VoidCallback>(
        'Ekstra',
        () => _open(
          Menu200ListScreen(
            settings: settings,
            onSettingsChanged: changed,
          ),
        ),
      ),
      MapEntry<String, VoidCallback>(
        'Bantuan dan umpan balik',
        () => _open(const HelpScreen()),
      ),
    ];
  }

  List<MapEntry<String, VoidCallback>> _entries() {
    final List<MapEntry<String, VoidCallback>> all = _allEntries();
    final List<String>? visible = _visibleTitles;
    if (visible == null) {
      return all;
    }
    final Map<String, MapEntry<String, VoidCallback>> byTitle =
        <String, MapEntry<String, VoidCallback>>{
      for (final MapEntry<String, VoidCallback> e in all) e.key: e,
    };
    return <MapEntry<String, VoidCallback>>[
      for (final String t in visible)
        if (byTitle.containsKey(t)) byTitle[t]!,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final List<MapEntry<String, VoidCallback>> entries = _entries();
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
      body: _homeColumns == 2
          ? GridView.count(
              crossAxisCount: 2,
              childAspectRatio: 2.4,
              children: <Widget>[
                for (final MapEntry<String, VoidCallback> e in entries)
                  _menuRow(e.key, e.value),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: entries.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const Divider(height: 1),
              itemBuilder: (BuildContext context, int index) {
                final MapEntry<String, VoidCallback> e = entries[index];
                return _menuRow(e.key, e.value);
              },
            ),
    );
  }
}
