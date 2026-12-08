import 'package:flutter/material.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/home_screen.dart';
import 'package:pla_pembaca_layar/screens/permissions_screen.dart';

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
        // Tema gelap seperti Jieshuo: daftar gelap rapi, teks terang,
        // kotak centang hijau. Beranda adalah daftar menu itu sendiri.
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4DB6AC),
          brightness: Brightness.dark,
        ),
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF212121),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF212121),
          foregroundColor: Colors.white,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: Color(0xFF424242),
          thickness: 1,
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          titleMedium: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          bodyLarge: TextStyle(fontSize: 18, color: Colors.white),
          bodyMedium: TextStyle(fontSize: 17, color: Colors.white70),
          labelLarge: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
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
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 60),
            textStyle: const TextStyle(fontSize: 19),
          ),
        ),
        checkboxTheme: CheckboxThemeData(
          side: const BorderSide(color: Colors.white, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2),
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

    // Beranda adalah daftar menu itu sendiri, seperti aplikasi
    // YouTube dan seperti Beranda Jieshuo: TIDAK ADA tab bawah dan
    // TIDAK ADA tombol "Beranda" terpisah. Dari layar mana pun,
    // tombol kembali membawa ke daftar Beranda ini.
    return HomeScreen(
      settings: settings,
      onSettingsChanged: _refreshSettings,
    );
  }
}
