import 'package:flutter/material.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/about_screen.dart';
import 'package:pla_pembaca_layar/screens/gestures_screen.dart';
import 'package:pla_pembaca_layar/screens/help_screen.dart';
import 'package:pla_pembaca_layar/screens/home_screen.dart';
import 'package:pla_pembaca_layar/screens/permissions_screen.dart';
import 'package:pla_pembaca_layar/screens/settings_screen.dart';

void main() {
  runApp(const PlaPembacaLayarApp());
}

/// Aplikasi PLA Pembaca Layar.
///
/// Seluruh teks antarmuka memakai bahasa Indonesia, tombol berukuran
/// besar (tinggi minimal 56), dan setiap kontrol diberi label semantik
/// supaya bisa dibaca oleh pembaca layar lain saat pengguna mengatur
/// aplikasi ini sebelum mengaktifkan layanannya.
class PlaPembacaLayarApp extends StatelessWidget {
  const PlaPembacaLayarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PLA Pembaca Layar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B6E4F),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          titleMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          bodyLarge: TextStyle(fontSize: 18),
          bodyMedium: TextStyle(fontSize: 17),
          labelLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 60),
            textStyle: const TextStyle(fontSize: 19),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 60),
            textStyle: const TextStyle(fontSize: 19),
          ),
        ),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  ReaderSettings? _settings;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final ReaderSettings settings = await ReaderSettings.load();
    if (mounted) {
      setState(() {
        _settings = settings;
      });
    }
  }

  Future<void> _refreshSettings() async {
    await _loadSettings();
  }

  @override
  Widget build(BuildContext context) {
    final ReaderSettings? settings = _settings;
    if (settings == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Memuat pengaturan',
          ),
        ),
      );
    }

    final List<Widget> pages = <Widget>[
      HomeScreen(settings: settings, onSettingsChanged: _refreshSettings),
      SettingsScreen(settings: settings, onSettingsChanged: _refreshSettings),
      const GesturesScreen(),
      const HelpScreen(),
      AboutScreen(
        settings: settings,
        onSettingsChanged: _refreshSettings,
      ),
    ];

    // Pengungkapan jelas (prominent disclosure): sebelum memakai
    // aplikasi, pengguna harus membaca dan menyetujui layar "Izin &
    // Kenapa Diperlukan". Tanpa persetujuan itu layanan tidak boleh
    // diaktifkan. Ini syarat kebijakan Play Store untuk aplikasi yang
    // memakai Accessibility API.
    if (!settings.disclosureAccepted) {
      return PermissionsScreen(
        settings: settings,
        firstRun: true,
        onAccepted: _refreshSettings,
      );
    }

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: Semantics(
        label: 'Menu utama',
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (int value) {
            setState(() {
              _index = value;
            });
          },
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.home),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings),
              label: 'Pengaturan',
            ),
            NavigationDestination(
              icon: Icon(Icons.gesture),
              label: 'Gerakan',
            ),
            NavigationDestination(
              icon: Icon(Icons.help_outline),
              label: 'Panduan',
            ),
            NavigationDestination(
              icon: Icon(Icons.info_outline),
              label: 'Tentang',
            ),
          ],
        ),
      ),
    );
  }
}
