part of 'general_settings_screen.dart';

class GeneralSettingsScreen extends StatefulWidget {
  const GeneralSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<GeneralSettingsScreen> createState() => _GeneralSettingsScreenState();
}

class _GeneralSettingsScreenState extends State<GeneralSettingsScreen> {
  ReaderSettings get settings => widget.settings;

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

  Future<void> _editPause() async {
    final double? next = await showNumberEditor(
      context,
      title: 'Jeda',
      current: settings.speechPauseMs.toDouble(),
      min: 0,
      max: 2000,
      divisions: 20,
      format: (double value) => '${value.round()}',
    );
    if (next != null) {
      settings.speechPauseMs = next.round();
      await _save();
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Umum',
      children: <Widget>[
        JieshuoRow(
          title: 'Panduan',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const HelpScreen(),
              ),
            );
          },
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
          title: 'Jeda:',
          value: '${settings.speechPauseMs}',
          onTap: _editPause,
        ),
        JieshuoRow(
          title: 'Baca petunjuk penggunaan:',
          checked: settings.readHints,
          onChecked: (bool value) {
            settings.readHints = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Baca daftar item:',
          checked: settings.readListItems,
          onChecked: (bool value) {
            settings.readListItems = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Baca pemberitahuan dari panel pemberitahuan:',
          checked: settings.autoReadNotifications,
          onChecked: (bool value) {
            settings.autoReadNotifications = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gunakan gerakan ke kiri atau ke kanan:',
          subtitle: 'Geser kiri-kanan pindah fokus, geser atas-bawah jalankan pintasan.',
          checked: settings.invertGestures,
          onChecked: (bool value) {
            settings.invertGestures = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Menggunakan gerakan yang dibuat:',
          subtitle: 'Gerakan bawaan CSR yang dipakai aplikasi ini.',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const GesturesScreen(),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Pengaturan gerakan yang dibuat',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const GesturesScreen(),
              ),
            );
          },
        ),
      ],
    );
  }
}
