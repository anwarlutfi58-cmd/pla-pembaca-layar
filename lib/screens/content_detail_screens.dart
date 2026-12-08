import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Layar "Pengaturan petunjuk": bacakan petunjuk penggunaan elemen
/// dan keluasan bacaan.
class HintsScreen extends StatefulWidget {
  const HintsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<HintsScreen> createState() => _HintsScreenState();
}

class _HintsScreenState extends State<HintsScreen> {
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
      title: 'Pengaturan petunjuk',
      children: <Widget>[
        JieshuoRow(
          title: 'Baca petunjuk penggunaan',
          subtitle: 'Bacakan petunjuk yang diberikan aplikasi untuk '
              'elemen, misalnya "Ketuk dua kali untuk mengaktifkan".',
          checked: settings.readHints,
          onChecked: (bool value) {
            settings.readHints = value;
            _save();
          },
        ),
        const JieshuoGroupTitle('Keluasan bacaan'),
        ...List<Widget>.generate(
          ReaderSettings.verbosityLabels.length,
          (int index) => JieshuoRow(
            title: ReaderSettings.verbosityLabels[index],
            subtitle: index == 0
                ? 'Hanya informasi yang diperlukan yang dibacakan.'
                : index == 1
                    ? 'Informasi penting dibacakan.'
                    : 'Semua informasi dibacakan.',
            selected: settings.verbosity == index,
            onTap: () {
              settings.verbosity = index;
              _save();
            },
          ),
        ),
      ],
    );
  }
}

/// Layar "Pengaturan daftar": cara membacakan daftar dan berpindah
/// antar butir daftar.
class ListSettingsScreen extends StatefulWidget {
  const ListSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ListSettingsScreen> createState() => _ListSettingsScreenState();
}

class _ListSettingsScreenState extends State<ListSettingsScreen> {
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
      title: 'Pengaturan daftar',
      children: <Widget>[
        JieshuoRow(
          title: 'Baca daftar item',
          subtitle: 'Bacakan nama daftar dan jumlah butirnya saat '
              'memasuki daftar.',
          checked: settings.readListItems,
          onChecked: (bool value) {
            settings.readListItems = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gunakan item daftar untuk berpindah',
          subtitle: 'Saat berpindah elemen, hanya berpindah antar butir '
              'daftar. Bila daftar tidak ditemukan, berpindah seperti '
              'biasa.',
          checked: settings.listItemNavigation,
          onChecked: (bool value) {
            settings.listItemNavigation = value;
            _save();
          },
        ),
      ],
    );
  }
}

/// Layar "Pengaturan pengucapan label": pengaturan ini BENAR-BENAR
/// memengaruhi cara layanan membacakan elemen — jenis elemen, tebak
/// label dari ID, indeks kontrol, petunjuk kotak edit, dan status
/// item dibacakan dulu.
class LabelPronunciationScreen extends StatefulWidget {
  const LabelPronunciationScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<LabelPronunciationScreen> createState() =>
      _LabelPronunciationScreenState();
}

class _LabelPronunciationScreenState extends State<LabelPronunciationScreen> {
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
      title: 'Pengaturan pengucapan label',
      children: <Widget>[
        JieshuoRow(
          title: 'Bacakan fokus kontrol saat ini',
          subtitle: 'Menentukan apakah tipe elemen item di bawah fokus '
              'diumumkan.',
          checked: settings.announceFocusedControl,
          onChecked: (bool value) {
            settings.announceFocusedControl = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Baca jenis elemen halaman',
          subtitle: 'Jika diaktifkan, semua jenis elemen akan dibaca, '
              'jika tidak hanya informasi yang diperlukan yang akan '
              'diucapkan.',
          checked: settings.readPageElementTypes,
          onChecked: (bool value) {
            settings.readPageElementTypes = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Menebak label item yang tidak berlabel',
          subtitle: 'ID dari item terfokus akan tetap dibaca meskipun '
              'tidak memiliki nama.',
          checked: settings.guessUnlabeledLabel,
          onChecked: (bool value) {
            settings.guessUnlabeledLabel = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Membaca indeks kontrol yang tidak berlabel',
          subtitle: 'Membaca indeks nomor item terfokus, meski item '
              'tersebut tidak memiliki label atau ID.',
          checked: settings.readUnlabeledIndex,
          onChecked: (bool value) {
            settings.readUnlabeledIndex = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Baca teks prompt dari kotak edit',
          subtitle: 'Bacakan teks petunjuk di dalam kotak edit yang '
              'masih kosong.',
          checked: settings.readEditHint,
          onChecked: (bool value) {
            settings.readEditHint = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Bacakan status item terlebih dahulu',
          subtitle: 'Status item, misalnya "dicentang" atau "dipilih", '
              'dibacakan sebelum nama item.',
          checked: settings.readStatusFirst,
          onChecked: (bool value) {
            settings.readStatusFirst = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Baca label buatan',
          subtitle: 'Bacakan label buatan yang dibuat pengguna untuk '
              'elemen tanpa label.',
          checked: settings.readCustomLabels,
          onChecked: (bool value) {
            settings.readCustomLabels = value;
            _save();
          },
        ),
      ],
    );
  }
}

/// Layar "Pengaturan pengucapan konten yang berubah": umumkan teks
/// yang berubah di layar.
class ChangedContentScreen extends StatefulWidget {
  const ChangedContentScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ChangedContentScreen> createState() => _ChangedContentScreenState();
}

class _ChangedContentScreenState extends State<ChangedContentScreen> {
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
      title: 'Pengaturan pengucapan konten yang berubah',
      children: <Widget>[
        JieshuoRow(
          title: 'Umumkan konten yang berubah',
          subtitle: 'Bacakan teks yang baru muncul atau berubah di layar, '
              'misalnya pesan baru atau angka yang berubah.',
          checked: settings.announceChangedContent,
          onChecked: (bool value) {
            settings.announceChangedContent = value;
            _save();
          },
        ),
      ],
    );
  }
}

/// Layar "Pengaturan baca otomatis": bacakan notifikasi, pesan
/// obrolan, dan layar baru secara otomatis.
class AutoReadScreen extends StatefulWidget {
  const AutoReadScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<AutoReadScreen> createState() => _AutoReadScreenState();
}

class _AutoReadScreenState extends State<AutoReadScreen> {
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
      title: 'Pengaturan baca otomatis',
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
          subtitle: 'Pesan dari aplikasi obrolan dibacakan saat datang.',
          checked: settings.autoReadChat,
          onChecked: (bool value) {
            settings.autoReadChat = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Bacakan layar baru otomatis',
          subtitle: 'Bacakan seluruh layar saat jendela baru dibuka.',
          checked: settings.autoReadScreen,
          onChecked: (bool value) {
            settings.autoReadScreen = value;
            _save();
          },
        ),
      ],
    );
  }
}

/// Layar "Pengaturan pengucapan kondisi layar": judul jendela dan
/// jam saat ini.
class ScreenConditionScreen extends StatefulWidget {
  const ScreenConditionScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ScreenConditionScreen> createState() => _ScreenConditionScreenState();
}

class _ScreenConditionScreenState extends State<ScreenConditionScreen> {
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
      title: 'Pengaturan pengucapan kondisi layar',
      children: <Widget>[
        JieshuoRow(
          title: 'Umumkan judul jendela',
          subtitle: 'Bacakan nama layar saat berpindah jendela, misalnya '
              '"Layar Pengaturan".',
          checked: settings.announceWindowTitle,
          onChecked: (bool value) {
            settings.announceWindowTitle = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Baca jam dan baterai sekarang',
          subtitle: 'Membacakan jam dan sisa baterai saat ini.',
          onTap: () async {
            try {
              await ReaderChannel.readStatus();
            } on PlatformException {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Jam dan baterai belum bisa dibaca karena layanan '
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

/// Layar "Pengaturan Pengucapan Panggilan": umumkan panggilan masuk.
class CallPronunciationScreen extends StatefulWidget {
  const CallPronunciationScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<CallPronunciationScreen> createState() =>
      _CallPronunciationScreenState();
}

class _CallPronunciationScreenState extends State<CallPronunciationScreen> {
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
      title: 'Pengaturan Pengucapan Panggilan',
      children: <Widget>[
        JieshuoRow(
          title: 'Umumkan panggilan masuk',
          subtitle: 'Panggilan yang masuk dibacakan dengan awalan '
              '"Panggilan", walau bacaan notifikasi umum dimatikan.',
          checked: settings.announceCaller,
          onChecked: (bool value) {
            settings.announceCaller = value;
            _save();
          },
        ),
      ],
    );
  }
}

/// Layar "Pengaturan kamus": atur sendiri cara mengucapkan kata
/// tertentu. Pasangan kata dan pengucapannya tersimpan sebagai JSON
/// di pengaturan dan benar-benar dipakai layanan saat membacakan.
class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  ReaderSettings get settings => widget.settings;
  final TextEditingController _wordController = TextEditingController();
  final TextEditingController _pronunciationController =
      TextEditingController();

  @override
  void dispose() {
    _wordController.dispose();
    _pronunciationController.dispose();
    super.dispose();
  }

  Map<String, String> _entries() {
    try {
      final dynamic raw = jsonDecode(settings.dictionaryJson);
      if (raw is Map<String, dynamic>) {
        return raw.map(
          (String key, dynamic value) =>
              MapEntry(key, value.toString()),
        );
      }
    } catch (_) {}
    return <String, String>{};
  }

  Future<void> _saveEntries(Map<String, String> entries) async {
    settings.dictionaryJson = jsonEncode(entries);
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _add() async {
    final String word = _wordController.text.trim();
    final String pronunciation = _pronunciationController.text.trim();
    if (word.isEmpty || pronunciation.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi dulu kata dan cara mengucapkannya.'),
        ),
      );
      return;
    }
    final Map<String, String> entries = _entries();
    entries[word] = pronunciation;
    _wordController.clear();
    _pronunciationController.clear();
    await _saveEntries(entries);
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, String> entries = _entries();
    return JieshuoPage(
      title: 'Pengaturan kamus',
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: _wordController,
                decoration: const InputDecoration(
                  labelText: 'Kata',
                  hintText: 'Misalnya: PLA',
                ),
                style: const TextStyle(fontSize: 19),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pronunciationController,
                decoration: const InputDecoration(
                  labelText: 'Cara mengucapkan',
                  hintText: 'Misalnya: pe el a',
                ),
                style: const TextStyle(fontSize: 19),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _add,
                  child: const Text('Tambah ke kamus'),
                ),
              ),
            ],
          ),
        ),
        if (entries.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Kamus masih kosong. Kata yang ditambahkan di sini akan '
              'dibacakan dengan pengucapan yang Anda tulis.',
              style: TextStyle(fontSize: 17, height: 1.5),
            ),
          )
        else
          ...entries.entries.map(
            (MapEntry<String, String> entry) => JieshuoRow(
              title: entry.key,
              value: entry.value,
              subtitle: 'Ketuk untuk menghapus dari kamus.',
              onTap: () async {
                final Map<String, String> next = _entries();
                next.remove(entry.key);
                await _saveEntries(next);
              },
            ),
          ),
      ],
    );
  }
}

/// Layar "Pengaturan penyaringan konten": kata yang tidak dibacakan.
/// Daftar kata tersimpan sebagai JSON dan benar-benar dipakai
/// layanan saat membacakan.
class ContentFilterScreen extends StatefulWidget {
  const ContentFilterScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ContentFilterScreen> createState() => _ContentFilterScreenState();
}

class _ContentFilterScreenState extends State<ContentFilterScreen> {
  ReaderSettings get settings => widget.settings;
  final TextEditingController _wordController = TextEditingController();

  @override
  void dispose() {
    _wordController.dispose();
    super.dispose();
  }

  List<String> _words() {
    try {
      final dynamic raw = jsonDecode(settings.filterWordsJson);
      if (raw is List) {
        return raw.map((dynamic item) => item.toString()).toList();
      }
    } catch (_) {}
    return <String>[];
  }

  Future<void> _saveWords(List<String> words) async {
    settings.filterWordsJson = jsonEncode(words);
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _add() async {
    final String word = _wordController.text.trim();
    if (word.isEmpty) {
      return;
    }
    final List<String> words = _words();
    if (!words.contains(word)) {
      words.add(word);
      _wordController.clear();
      await _saveWords(words);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> words = _words();
    return JieshuoPage(
      title: 'Pengaturan penyaringan konten',
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: _wordController,
                decoration: const InputDecoration(
                  labelText: 'Kata yang tidak dibacakan',
                  hintText: 'Tulis satu kata',
                ),
                style: const TextStyle(fontSize: 19),
                onSubmitted: (_) => _add(),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _add,
                  child: const Text('Tambah ke penyaring'),
                ),
              ),
            ],
          ),
        ),
        if (words.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Belum ada kata yang disaring. Kata yang ditambahkan di '
              'sini tidak akan dibacakan.',
              style: TextStyle(fontSize: 17, height: 1.5),
            ),
          )
        else
          ...words.map(
            (String word) => JieshuoRow(
              title: word,
              subtitle: 'Ketuk untuk menghapus dari penyaring.',
              onTap: () async {
                final List<String> next = _words();
                next.remove(word);
                await _saveWords(next);
              },
            ),
          ),
      ],
    );
  }
}

/// Layar "Pengaturan kustom Konten fokus": apa yang dibacakan dari
/// elemen yang difokus.
class FocusContentScreen extends StatefulWidget {
  const FocusContentScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<FocusContentScreen> createState() => _FocusContentScreenState();
}

class _FocusContentScreenState extends State<FocusContentScreen> {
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
      title: 'Pengaturan kustom Konten fokus',
      children: <Widget>[
        ...List<Widget>.generate(
          ReaderSettings.focusContentModeLabels.length,
          (int index) => JieshuoRow(
            title: ReaderSettings.focusContentModeLabels[index],
            subtitle: index == 0
                ? 'Bacakan nama, jenis elemen, dan status seperti biasa.'
                : 'Bacakan hanya teks atau label elemen yang difokus.',
            selected: settings.focusContentMode == index,
            onTap: () {
              settings.focusContentMode = index;
              _save();
            },
          ),
        ),
      ],
    );
  }
}

/// Layar "Terjemahan": terjemahan lokal di HP memakai ML Kit
/// Translate on-device. Model bahasa diunduh sekali saat pengguna
/// memilih bahasa, sesudah itu terjemahan jalan offline tanpa
/// internet dan tanpa server pihak ketiga.
///
/// Jujur di layar: terjemahan butuh unduh model dulu, dan
/// kualitasnya terjemahan mesin lokal, bukan penerjemah manusia.
class TranslationScreen extends StatefulWidget {
  const TranslationScreen({super.key});

  @override
  State<TranslationScreen> createState() => _TranslationScreenState();
}

class _TranslationScreenState extends State<TranslationScreen> {
  List<Map<String, String>> _languages = <Map<String, String>>[];
  Map<String, String> _status = <String, String>{};
  final Set<String> _downloading = <String>{};
  String _fromCode = 'id';
  String _toCode = 'en';
  String _output = '';
  String _message = '';
  bool _loading = true;
  bool _translating = false;
  final TextEditingController _inputController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  String _nameOf(String code) {
    for (final Map<String, String> language in _languages) {
      if (language['code'] == code) {
        return language['name'] ?? code;
      }
    }
    return code;
  }

  Future<void> _load() async {
    List<Map<String, String>> languages = <Map<String, String>>[];
    Map<String, String> status = <String, String>{};
    try {
      languages = await ReaderChannel.getTranslationLanguages();
      final List<String> codes = languages
          .map((Map<String, String> item) => item['code'] ?? '')
          .where((String code) => code.isNotEmpty)
          .toList();
      status = await ReaderChannel.getTranslationModelStatus(codes);
    } on PlatformException {
      languages = <Map<String, String>>[];
    }
    if (mounted) {
      setState(() {
        _languages = languages;
        _status = status;
        _loading = false;
      });
    }
  }

  Future<void> _download(String code) async {
    setState(() {
      _downloading.add(code);
      _message = 'Mengunduh model ${_nameOf(code)}...';
    });
    bool ok = false;
    try {
      ok = await ReaderChannel.downloadTranslationModel(code);
    } on PlatformException {
      ok = false;
    }
    if (mounted) {
      setState(() {
        _downloading.remove(code);
        _message = ok
            ? 'Model ${_nameOf(code)} sudah diunduh.'
            : 'Gagal mengunduh model ${_nameOf(code)}. Periksa internet '
                'lalu coba lagi.';
      });
      await _load();
    }
  }

  Future<void> _delete(String code) async {
    bool ok = false;
    try {
      ok = await ReaderChannel.deleteTranslationModel(code);
    } on PlatformException {
      ok = false;
    }
    if (mounted) {
      setState(() {
        _message = ok
            ? 'Model ${_nameOf(code)} sudah dihapus.'
            : 'Gagal menghapus model ${_nameOf(code)}.';
      });
      await _load();
    }
  }

  Future<void> _pickLanguage({required bool isSource}) async {
    final List<Map<String, String>> languages = _languages;
    if (languages.isEmpty) {
      return;
    }
    final String current = isSource ? _fromCode : _toCode;
    final int currentIndex = languages.indexWhere(
      (Map<String, String> item) => item['code'] == current,
    );
    final int? next = await showDialog<int>(
      context: context,
      builder: (BuildContext dialogContext) {
        int temp = currentIndex < 0 ? 0 : currentIndex;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              title: Text(
                isSource ? 'Bahasa sumber' : 'Bahasa tujuan',
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: ListView.builder(
                  itemCount: languages.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Map<String, String> language = languages[index];
                    return RadioListTile<int>(
                      title: Text(
                        language['name'] ?? language['code'] ?? '',
                        style: const TextStyle(fontSize: 18),
                      ),
                      value: index,
                      groupValue: temp,
                      onChanged: (int? value) {
                        if (value != null) {
                          setState(() => temp = value);
                        }
                      },
                    );
                  },
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(temp),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
    if (next == null) {
      return;
    }
    setState(() {
      final String code = languages[next]['code'] ?? '';
      if (isSource) {
        _fromCode = code;
      } else {
        _toCode = code;
      }
    });
  }

  Future<void> _translate() async {
    final String text = _inputController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _message = 'Tulis dulu teks yang mau diterjemahkan.';
      });
      return;
    }
    setState(() {
      _translating = true;
      _message = 'Menerjemahkan... Bila model belum diunduh, model '
          'diunduh dulu.';
    });
    String? out;
    try {
      out = await ReaderChannel.translateText(text, _fromCode, _toCode);
    } on PlatformException {
      out = null;
    }
    if (mounted) {
      setState(() {
        _translating = false;
        if (out == null || out.isEmpty) {
          _output = '';
          _message = 'Terjemahan gagal. Periksa internet untuk mengunduh '
              'model, lalu coba lagi.';
        } else {
          _output = out;
          _message = '';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const JieshuoPage(
        title: 'Terjemahan',
        children: <Widget>[
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Memuat daftar bahasa...',
              style: TextStyle(fontSize: 18),
            ),
          ),
        ],
      );
    }
    return JieshuoPage(
      title: 'Terjemahan',
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Terjemahan lokal di HP memakai ML Kit Translate. Model '
            'bahasa diunduh sekali saat Anda memilih bahasa, sesudah itu '
            'terjemahan jalan offline tanpa internet. Kualitasnya '
            'terjemahan mesin lokal, bukan penerjemah manusia.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
        JieshuoRow(
          title: 'Bahasa sumber',
          value: _nameOf(_fromCode),
          onTap: () => _pickLanguage(isSource: true),
        ),
        JieshuoRow(
          title: 'Bahasa tujuan',
          value: _nameOf(_toCode),
          onTap: () => _pickLanguage(isSource: false),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: _inputController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Teks yang diterjemahkan',
                  hintText: 'Tulis teks di sini',
                ),
                style: const TextStyle(fontSize: 19),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _translating ? null : _translate,
                  child: Text(
                    _translating ? 'Menerjemahkan...' : 'Terjemahkan',
                  ),
                ),
              ),
              if (_output.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                Text(
                  _output,
                  style: const TextStyle(fontSize: 19, height: 1.5),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _output));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Terjemahan disalin ke papan klip.'),
                      ),
                    );
                  },
                  child: const Text('Salin terjemahan'),
                ),
              ],
              if (_message.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  _message,
                  style: const TextStyle(fontSize: 16, height: 1.4),
                ),
              ],
            ],
          ),
        ),
        const JieshuoGroupTitle('Model bahasa'),
        ..._languages.map(
          (Map<String, String> language) {
            final String code = language['code'] ?? '';
            final bool downloaded =
                _status[code] == 'downloaded';
            return JieshuoRow(
              title: language['name'] ?? code,
              subtitle: downloaded
                  ? 'Model sudah diunduh, terjemahan jalan offline. '
                      'Ketuk untuk menghapus model.'
                  : 'Ketuk untuk mengunduh model bahasa ini.',
              value: _downloading.contains(code)
                  ? 'sedang mengunduh...'
                  : downloaded
                      ? 'sudah diunduh'
                      : 'belum diunduh',
              onTap: downloaded
                  ? () => _delete(code)
                  : () => _download(code),
            );
          },
        ),
      ],
    );
  }
}
