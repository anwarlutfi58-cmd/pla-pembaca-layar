import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'kalkulator_screen.dart';
import 'timer_screen.dart';

/// Ekstensi: alat tambahan yang benar-benar bisa diaktifkan.
/// Alat yang aktif juga muncul di Plugin dan peralatan.
class EkstensiScreen extends StatefulWidget {
  const EkstensiScreen({super.key});

  @override
  State<EkstensiScreen> createState() => _EkstensiScreenState();
}

class _EkstensiScreenState extends State<EkstensiScreen> {
  bool _timer = false;
  bool _kalkulator = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _timer = prefs.getBool('plugin_timer') ?? false;
        _kalkulator = prefs.getBool('plugin_kalkulator') ?? false;
      });
    }
  }

  Future<void> _set(String key, bool value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ekstensi')),
      body: ListView(
        children: <Widget>[
          SwitchListTile(
            title: const Text('Pengatur waktu'),
            subtitle: const Text('Timer dengan ucapan selesai.'),
            value: _timer,
            onChanged: (bool v) {
              setState(() => _timer = v);
              _set('plugin_timer', v);
            },
          ),
          if (_timer)
            ListTile(
              title: const Text('Buka pengatur waktu'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) => const TimerScreen(),
                ),
              ),
            ),
          SwitchListTile(
            title: const Text('Kalkulator bicara'),
            subtitle: const Text('Hitung ekspresi, hasil diucapkan.'),
            value: _kalkulator,
            onChanged: (bool v) {
              setState(() => _kalkulator = v);
              _set('plugin_kalkulator', v);
            },
          ),
          if (_kalkulator)
            ListTile(
              title: const Text('Buka kalkulator'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) =>
                      const KalkulatorScreen(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
