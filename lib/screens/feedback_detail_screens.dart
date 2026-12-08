import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Layar "Pengaturan tema suara": dengarkan tiap suara tema yang
/// dipakai — pindah item, aktifkan, kembali, kesalahan, notifikasi.
/// Suara Gamelan dibuat sendiri oleh aplikasi (gong dan bonang
/// pendek, 1–2 detik), bukan rekaman berhak cipta.
class SoundThemeSettingsScreen extends StatefulWidget {
  const SoundThemeSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<SoundThemeSettingsScreen> createState() =>
      _SoundThemeSettingsScreenState();
}

class _SoundThemeSettingsScreenState extends State<SoundThemeSettingsScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _save() async {
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _test(String kind) async {
    try {
      await ReaderChannel.testSound(kind);
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Suara belum bisa diuji karena layanan belum aktif.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Pengaturan tema suara',
      children: <Widget>[
        JieshuoRow(
          title: 'Tema suara',
          value: settings.soundTheme,
          subtitle: 'Gamelan: nada gong dan bonang pendek buatan '
              'aplikasi ini. Standar: bip sistem.',
          onTap: () {
            final int current = ReaderSettings.soundThemes.indexOf(
              settings.soundTheme,
            );
            final int next = (current + 1) %
                ReaderSettings.soundThemes.length;
            settings.soundTheme = ReaderSettings.soundThemes[next];
            _save();
          },
        ),
        JieshuoRow(
          title: 'Volume tema suara',
          value: settings.soundThemeVolume.toString(),
          onTap: () async {
            final double? next = await showNumberEditor(
              context,
              title: 'Volume tema suara',
              current: settings.soundThemeVolume.toDouble(),
              min: 0,
              max: 100,
              divisions: 100,
              format: (double value) => value.round().toString(),
            );
            if (next == null) {
              return;
            }
            settings.soundThemeVolume = next.round();
            await _save();
          },
        ),
        const JieshuoGroupTitle('Dengarkan tiap suara'),
        JieshuoRow(
          title: 'Suara pindah ke item berikutnya',
          subtitle: 'Nada naik, dipakai saat geser ke bawah.',
          onTap: () => _test('next'),
        ),
        JieshuoRow(
          title: 'Suara pindah ke item sebelumnya',
          subtitle: 'Nada turun, dipakai saat geser ke atas.',
          onTap: () => _test('prev'),
        ),
        JieshuoRow(
          title: 'Suara aktifkan atau pilih',
          subtitle: 'Gong, dipakai saat elemen diaktifkan.',
          onTap: () => _test('select'),
        ),
        JieshuoRow(
          title: 'Suara kembali',
          subtitle: 'Nada pendek, dipakai saat kembali atau menutup menu.',
          onTap: () => _test('back'),
        ),
        JieshuoRow(
          title: 'Suara kesalahan',
          subtitle: 'Nada rendah, dipakai saat perintah tidak bisa '
              'dijalankan.',
          onTap: () => _test('error'),
        ),
        JieshuoRow(
          title: 'Suara notifikasi',
          subtitle: 'Dua nada lonceng, dipakai saat notifikasi masuk.',
          onTap: () => _test('notify'),
        ),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Semua suara gamelan dibuat sendiri oleh aplikasi ini '
            'dengan sintesis gelombang (gong dan bonang), masing-masing '
            'hanya 1 sampai 2 detik, supaya ringan dan tidak mengganggu '
            'bacaan.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
      ],
    );
  }
}

/// Layar "Kelola tema suara": pilih tema suara yang dipakai.
class ManageSoundThemesScreen extends StatefulWidget {
  const ManageSoundThemesScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ManageSoundThemesScreen> createState() =>
      _ManageSoundThemesScreenState();
}

class _ManageSoundThemesScreenState extends State<ManageSoundThemesScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _save() async {
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Kelola tema suara',
      children: <Widget>[
        ...ReaderSettings.soundThemes.map(
          (String theme) => JieshuoRow(
            title: theme,
            subtitle: theme == 'Gamelan'
                ? 'Nada gong dan bonang pendek buatan aplikasi ini.'
                : 'Bip sistem bawaan Android.',
            selected: settings.soundTheme == theme,
            onTap: () {
              settings.soundTheme = theme;
              _save();
            },
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Tema suara tambahan segera hadir dan akan muncul di sini '
            'bila sudah bisa diunduh.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
      ],
    );
  }
}

/// Layar "Aplikasi yang tidak menggunakan efek suara tambahan":
/// belum ada aplikasi yang dikecualikan.
class NoExtraSoundsScreen extends StatelessWidget {
  const NoExtraSoundsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const JieshuoPage(
      title: 'Aplikasi yang tidak menggunakan efek suara tambahan',
      children: <Widget>[
        Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Saat ini semua aplikasi memakai efek suara yang sama. '
            'Pengecualian per aplikasi segera hadir — nanti aplikasi '
            'yang dipilih di sini tidak akan memainkan suara tambahan.',
            style: TextStyle(fontSize: 18, height: 1.6),
          ),
        ),
      ],
    );
  }
}

/// Layar "Pola getaran": pilih pola getaran untuk tiap kejadian.
/// Pola yang berbeda untuk tiap kejadian supaya bisa dibedakan
/// hanya dari getarannya.
class VibrationPatternsScreen extends StatefulWidget {
  const VibrationPatternsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<VibrationPatternsScreen> createState() =>
      _VibrationPatternsScreenState();
}

class _VibrationPatternsScreenState extends State<VibrationPatternsScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _save() async {
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Widget _patternRow(
    String title,
    String subtitle,
    int current,
    void Function(int value) setValue,
  ) {
    return JieshuoRow(
      title: title,
      value: ReaderSettings.vibrationPatternLabels[current],
      subtitle: subtitle,
      onTap: () {
        final int next = (current + 1) %
            ReaderSettings.vibrationPatternLabels.length;
        setValue(next);
        _save();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Pola getaran',
      children: <Widget>[
        JieshuoRow(
          title: 'Umpan balik getaran',
          subtitle: 'Bila dimatikan, tidak ada getaran sama sekali.',
          checked: settings.vibrationFeedback,
          onChecked: (bool value) {
            settings.vibrationFeedback = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Intensitas getaran',
          value: ReaderSettings.vibrationIntensityLabels[
              settings.vibrationIntensity],
          subtitle: 'Mempengaruhi kuatnya semua getaran.',
          onTap: () {
            final int next = (settings.vibrationIntensity + 1) %
                ReaderSettings.vibrationIntensityLabels.length;
            settings.vibrationIntensity = next;
            _save();
          },
        ),
        const JieshuoGroupTitle('Pola tiap kejadian'),
        _patternRow(
          'Pindah item',
          'Getaran saat berpindah ke elemen lain.',
          settings.vibrationPatternMove,
          (int value) => settings.vibrationPatternMove = value,
        ),
        _patternRow(
          'Aktifkan',
          'Getaran saat elemen diaktifkan.',
          settings.vibrationPatternActivate,
          (int value) => settings.vibrationPatternActivate = value,
        ),
        _patternRow(
          'Kembali',
          'Getaran saat kembali atau menutup menu.',
          settings.vibrationPatternBack,
          (int value) => settings.vibrationPatternBack = value,
        ),
        _patternRow(
          'Kesalahan',
          'Getaran saat perintah tidak bisa dijalankan.',
          settings.vibrationPatternError,
          (int value) => settings.vibrationPatternError = value,
        ),
        _patternRow(
          'Notifikasi',
          'Getaran saat notifikasi atau pesan obrolan masuk.',
          settings.vibrationPatternNotification,
          (int value) => settings.vibrationPatternNotification = value,
        ),
        const JieshuoGroupTitle('Arti tiap pola'),
        ...ReaderSettings.vibrationPatternLabels.map(
          (String label) => JieshuoRow(
            title: label,
            subtitle: label == 'Halus'
                ? 'Getar pendek dan lembut.'
                : label == 'Pendek'
                    ? 'Getar singkat dan tegas.'
                    : label == 'Panjang'
                        ? 'Getar lama, untuk kesalahan.'
                        : label == 'Ganda'
                            ? 'Dua kali getar berurutan.'
                            : 'Getar lama tapi lembut.',
          ),
        ),
      ],
    );
  }
}
