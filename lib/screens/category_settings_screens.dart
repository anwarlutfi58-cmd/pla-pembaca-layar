import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/action_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/content_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/feedback_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/gestures_screen.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Layar "Pengaturan umpan balik": suara gamelan/standar saat
/// berpindah elemen, volume tema suara, kelola tema suara, dan
/// umpan balik getaran dengan pola yang bisa dipilih.
class FeedbackSettingsScreen extends StatefulWidget {
  const FeedbackSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<FeedbackSettingsScreen> createState() =>
      _FeedbackSettingsScreenState();
}

class _FeedbackSettingsScreenState extends State<FeedbackSettingsScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _save() async {
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => screen,
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _editVolume() async {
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
  }

  Future<void> _testSwipeSounds() async {
    bool enabled = false;
    try {
      enabled = await ReaderChannel.isServiceEnabled();
    } on PlatformException {
      enabled = false;
    }
    if (!mounted) {
      return;
    }
    if (!enabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Suara belum bisa diuji karena layanan belum aktif.',
          ),
        ),
      );
      return;
    }
    if (!settings.earcons) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Umpan balik suara sedang dimatikan. Nyalakan dulu di atas.',
          ),
        ),
      );
      return;
    }
    try {
      await ReaderChannel.testSound('next');
      await Future<void>.delayed(const Duration(milliseconds: 1400));
      if (!mounted) {
        return;
      }
      await ReaderChannel.testSound('prev');
      await Future<void>.delayed(const Duration(milliseconds: 1400));
      if (!mounted) {
        return;
      }
      await ReaderChannel.testSound('select');
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Suara belum bisa diuji. Coba lagi sebentar.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Pengaturan umpan balik',
      children: <Widget>[
        JieshuoRow(
          title: 'Gunakan umpan balik suara',
          subtitle: 'Bunyi pendek saat pindah atau mengaktifkan.',
          checked: settings.earcons,
          onChecked: (bool value) {
            settings.earcons = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Volume tema suara',
          value: settings.soundThemeVolume.toString(),
          onTap: _editVolume,
        ),
        JieshuoRow(
          title: 'Tema suara',
          value: settings.soundTheme,
          subtitle: 'Gamelan: gong dan bonang. Standar: bip sistem.',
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
          title: 'Pengaturan tema suara',
          subtitle: 'Dengarkan tiap suara: pindah, aktifkan, kembali, '
              'kesalahan, dan notifikasi.',
          onTap: () => _open(
            SoundThemeSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Tes suara geser',
          subtitle: 'Mainkan suara pindah, aktifkan, dan kembali '
              'satu-satu.',
          onTap: _testSwipeSounds,
        ),
        JieshuoRow(
          title: 'Kelola tema suara',
          subtitle: 'Pilih tema suara yang dipakai.',
          onTap: () => _open(
            ManageSoundThemesScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Unduh lebih banyak tema suara',
          subtitle: 'Segera hadir — tema suara tambahan belum tersedia '
              'untuk diunduh.',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Tema suara tambahan segera hadir. Saat ini tersedia '
                  'tema Gamelan dan Standar.',
                ),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Aplikasi yang tidak menggunakan efek suara tambahan',
          subtitle: 'Pengecualian per aplikasi segera hadir.',
          onTap: () => _open(const NoExtraSoundsScreen()),
        ),
        JieshuoRow(
          title: 'Umpan balik getaran',
          subtitle: 'HP bergetar saat pindah elemen, mengaktifkan, atau '
              'bila terjadi kesalahan.',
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
        JieshuoRow(
          title: 'Pola getaran',
          subtitle: 'Pilih pola getaran untuk tiap kejadian.',
          onTap: () => _open(
            VibrationPatternsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Uji suara penanda',
          subtitle: 'Bunyikan sekali suara penanda.',
          onTap: () async {
            try {
              await ReaderChannel.testEarcon();
            } on PlatformException {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Suara penanda belum bisa diuji karena layanan '
                      'belum aktif.',
                    ),
                  ),
                );
              }
            }
          },
        ),
      ],
    );
  }
}

/// Layar "Pengaturan tindakan": skema gerakan, editor tema gerakan,
/// pengguliran, tindakan ketuk, tombol pintasan, dan gerakan sidik jari.
class ActionsSettingsScreen extends StatefulWidget {
  const ActionsSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ActionsSettingsScreen> createState() => _ActionsSettingsScreenState();
}

class _ActionsSettingsScreenState extends State<ActionsSettingsScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _save() async {
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => screen,
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  void _soon(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Pengaturan tindakan',
      children: <Widget>[
        JieshuoRow(
          title: 'Pengaturan Gestur Default',
          subtitle: 'Kelola skema gerakan bawaan atau kustom.',
          onTap: () => _open(
            DefaultGesturesScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Tema gerakan',
          value: 'kustom',
          subtitle: 'Tema gerakan yang sedang dipakai.',
          onTap: () => _open(
            CustomGestureEditor(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan gerakan kustom',
          subtitle: 'Ubah fungsi tiap gerakan: usap, usap dua arah, '
              'dan ketuk dua kali.',
          onTap: () => _open(
            CustomGestureEditor(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Deskripsi gerakan',
          subtitle: 'Daftar lengkap gerakan dan fungsinya.',
          onTap: () => _open(const GesturesScreen()),
        ),
        JieshuoRow(
          title: 'Kelola gerakan',
          subtitle: 'Simpan, bagikan, atau pulihkan tema gerakan.',
          onTap: () => _open(
            CustomGestureEditor(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Tema gerakan per-aplikasi',
          subtitle: 'Segera hadir — tema gerakan yang berbeda untuk '
              'tiap aplikasi belum tersedia.',
          onTap: () => _soon(
            'Tema gerakan per-aplikasi segera hadir.',
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan mode permainan',
          subtitle: 'Segera hadir — mode permainan belum tersedia.',
          onTap: () => _soon('Mode permainan segera hadir.'),
        ),
        JieshuoRow(
          title: 'Pengaturan pengguliran',
          subtitle: 'Pengumuman saat menggulir dan gulir otomatis.',
          onTap: () => _open(
            ScrollSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan tindakan ketuk',
          subtitle: 'Ketuk sekali, angkat jari, dan sentuhan langsung.',
          onTap: () => _open(
            TapSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan tombol pintasan',
          subtitle: 'Tombol volume, tombol panah, dan tombol headset.',
          onTap: () => _open(
            ShortcutSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan tombol pintasan buatan',
          subtitle: 'Segera hadir — tombol pintasan buatan sendiri belum '
              'tersedia.',
          onTap: () => _soon('Tombol pintasan buatan segera hadir.'),
        ),
        JieshuoRow(
          title: 'Pengaturan gerakan sidik jari',
          subtitle: 'Segera hadir — gerakan sidik jari butuh sensor '
              'sidik jari dan belum tersedia.',
          onTap: () => _soon('Gerakan sidik jari segera hadir.'),
        ),
        JieshuoRow(
          title: 'Balik gerakan (ala TalkBack)',
          subtitle: 'Geser bawah = berikut, geser atas = sebelumnya.',
          checked: settings.invertGestures,
          onChecked: (bool value) {
            settings.invertGestures = value;
            _save();
          },
        ),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Menu global dibuka dengan geser bawah lalu kanan, menu aksi '
            'elemen dengan geser atas lalu kanan, dan menu tambahan '
            'dengan geser atas lalu kiri.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
      ],
    );
  }
}

/// Layar "Pengaturan pengucapan konten": hub ke layar-layar
/// pengucapan — petunjuk, daftar, label, konten berubah, baca
/// otomatis, kondisi layar, panggilan, kamus, penyaringan, fokus,
/// dan terjemahan.
class ContentSettingsScreen extends StatefulWidget {
  const ContentSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ContentSettingsScreen> createState() => _ContentSettingsScreenState();
}

class _ContentSettingsScreenState extends State<ContentSettingsScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _save() async {
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => screen,
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Pengaturan pengucapan konten',
      children: <Widget>[
        const JieshuoGroupTitle('Mode baca'),
        ...List<Widget>.generate(
          ReaderSettings.granularityLabels.length,
          (int index) => JieshuoRow(
            title: ReaderSettings.granularityLabels[index],
            subtitle: index == 0
                ? 'Membacakan satu huruf.'
                : index == 1
                    ? 'Membacakan satu kata.'
                    : 'Membacakan satu baris.',
            selected: settings.granularity == index,
            onTap: () {
              settings.granularity = index;
              _save();
            },
          ),
        ),
        const JieshuoGroupTitle('Keluasan bacaan'),
        ...List<Widget>.generate(
          ReaderSettings.verbosityLabels.length,
          (int index) => JieshuoRow(
            title: ReaderSettings.verbosityLabels[index],
            selected: settings.verbosity == index,
            onTap: () {
              settings.verbosity = index;
              _save();
            },
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan petunjuk',
          subtitle: 'Bacakan petunjuk penggunaan elemen atau tidak.',
          onTap: () => _open(
            HintsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan daftar',
          subtitle: 'Cara membacakan daftar dan berpindah antar butir.',
          onTap: () => _open(
            ListSettingsScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan pengucapan label',
          subtitle: 'Jenis elemen, tebak label, indeks, dan status item.',
          selected: true,
          onTap: () => _open(
            LabelPronunciationScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan pengucapan konten yang berubah',
          subtitle: 'Umumkan teks yang berubah di layar.',
          onTap: () => _open(
            ChangedContentScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan baca otomatis',
          subtitle: 'Bacakan notifikasi, pesan obrolan, dan layar baru.',
          onTap: () => _open(
            AutoReadScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan pengucapan kondisi layar',
          subtitle: 'Judul jendela dan jam saat ini.',
          onTap: () => _open(
            ScreenConditionScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan Pengucapan Panggilan',
          subtitle: 'Umumkan panggilan yang masuk.',
          onTap: () => _open(
            CallPronunciationScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan kamus',
          subtitle: 'Atur sendiri cara mengucapkan kata tertentu.',
          onTap: () => _open(
            DictionaryScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan penyaringan konten',
          subtitle: 'Kata yang tidak dibacakan.',
          onTap: () => _open(
            ContentFilterScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Pengaturan kustom Konten fokus',
          subtitle: 'Apa yang dibacakan dari elemen yang difokus.',
          onTap: () => _open(
            FocusContentScreen(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
        JieshuoRow(
          title: 'Terjemahan',
          subtitle: 'Model bahasa bisa diunduh, lalu jalan offline.',
          onTap: () => _open(const TranslationScreen()),
        ),
      ],
    );
  }
}

/// Layar "Pengaturan pemberitahuan": bacakan notifikasi dan pesan
/// obrolan yang masuk.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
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
      title: 'Pengaturan pemberitahuan',
      children: <Widget>[
        JieshuoRow(
          title: 'Bacakan notifikasi otomatis',
          subtitle: 'Notifikasi yang masuk dibacakan saat datang.',
          checked: settings.autoReadNotifications,
          onChecked: (bool value) {
            settings.autoReadNotifications = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Bacakan pesan obrolan otomatis',
          subtitle: 'Pesan obrolan dibacakan saat datang.',
          checked: settings.autoReadChat,
          onChecked: (bool value) {
            settings.autoReadChat = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Suara berbeda untuk notifikasi',
          subtitle: 'Notifikasi dibacakan dengan nada lebih tinggi.',
          checked: settings.notificationVoice,
          onChecked: (bool value) {
            settings.notificationVoice = value;
            _save();
          },
        ),
      ],
    );
  }
}
