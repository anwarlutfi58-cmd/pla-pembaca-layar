import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/gesture_theme.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/content_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Dialog pemilih BANYAK nilai sekaligus (daftar multi-pilih seperti
/// CSR untuk "Jenis halaman yang digunakan" dan "Jenis tampilan yang
/// digunakan"). Mengembalikan set jenis yang dicentang, atau null
/// bila dibatalkan. Jenis "Terjemahan" hanya bisa dicentang bila
/// modelnya sudah diunduh; OCR selalu "segera hadir" dan tidak bisa
/// dicentang.
Future<Set<int>?> _showMultiChoiceDialog(
  BuildContext context, {
  required String title,
  required List<int> ids,
  required Set<int> current,
  required bool Function(int id) isEnabled,
  required String Function(int id) unavailableReason,
}) async {
  final Set<int> temp = Set<int>.from(current);
  return showDialog<Set<int>>(
    context: context,
    builder: (BuildContext dialogContext) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return AlertDialog(
            title: Text(title),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: ids.length,
                itemBuilder: (BuildContext context, int index) {
                  final int id = ids[index];
                  final bool enabled = isEnabled(id);
                  final bool checked = temp.contains(id);
                  return Semantics(
                    button: true,
                    checked: checked,
                    enabled: enabled,
                    label: ReaderSettings.navTypeLabel(id) +
                        (enabled
                            ? ''
                            : '. ${unavailableReason(id)}'),
                    child: ListTile(
                      title: Text(ReaderSettings.navTypeLabel(id)),
                      subtitle: enabled
                          ? null
                          : Text(unavailableReason(id)),
                      leading: Icon(
                        checked
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: enabled
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).disabledColor,
                      ),
                      onTap: enabled
                          ? () {
                              setState(() {
                                if (checked) {
                                  temp.remove(id);
                                } else {
                                  temp.add(id);
                                }
                              });
                            }
                          : null,
                    ),
                  );
                },
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () =>
                    Navigator.of(dialogContext).pop<Set<int>>(null),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext)
                    .pop<Set<int>>(temp),
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      );
    },
  );
}
/// Dialog pemilih satu nilai dari daftar (untuk penundaan dan aksi
/// tombol).
Future<int?> _showChoiceDialog(
  BuildContext context, {
  required String title,
  required List<String> options,
  required int current,
}) async {
  int temp = current;
  return showDialog<int>(
    context: context,
    builder: (BuildContext dialogContext) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return AlertDialog(
            title: Text(title),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (BuildContext context, int index) {
                  return RadioListTile<int>(
                    title: Text(
                      options[index],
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
}

/// Layar "Pengaturan Gestur Default": jenis navigasi halaman dan
/// tampilan, tetap pada jenis navigasi, gerakan alternatif,
/// multi jari, sisi gerakan, gerakan pinggir layar, dan multipart.
class DefaultGesturesScreen extends StatefulWidget {
  const DefaultGesturesScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<DefaultGesturesScreen> createState() => _DefaultGesturesScreenState();
}

class _DefaultGesturesScreenState extends State<DefaultGesturesScreen> {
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

  /// Buka dialog multi-pilih jenis navigasi (seperti CSR: semua
  /// jenis bisa dicentang sekaligus). Jenis "Terjemahan" hanya bisa
  /// dicentang bila model bahasa utama dan kedua sudah diunduh.
  Future<void> _pickNavType({required bool isPage}) async {
    final List<int> ids = isPage
        ? ReaderSettings.pageNavTypeIds
        : ReaderSettings.viewNavTypeIds;
    final Set<int> current =
        isPage ? settings.pageNavTypes : settings.viewNavTypes;
    // Jenis Terjemahan butuh model bahasa utama dan kedua.
    final String fromCode = settings.language.split('-').first;
    final String toCode = settings.secondaryLanguage.split('-').first;
    bool translateReady = false;
    try {
      final Map<String, String> status =
          await ReaderChannel.getTranslationModelStatus(
        <String>[fromCode, toCode],
      );
      translateReady = status[fromCode] == 'downloaded' &&
          status[toCode] == 'downloaded';
    } on PlatformException {
      translateReady = false;
    }
    if (!context.mounted) {
      return;
    }
    final Set<int>? next = await _showMultiChoiceDialog(
      context,
      title: isPage
          ? 'Jenis halaman yang digunakan'
          : 'Jenis tampilan yang digunakan',
      ids: ids,
      current: current,
      isEnabled: (int id) => id != 5 || translateReady,
      unavailableReason: (int id) => id == 5
          ? 'Model terjemahan belum diunduh. Buka Terjemahan '
              'untuk mengunduh model.'
          : '',
    );
    if (next == null) {
      return;
    }
    // Set tidak boleh kosong: bila pengguna menghapus semua centang,
    // kembali ke Default saja.
    final Set<int> fixed = next.isEmpty ? <int>{0} : next;
    if (isPage) {
      settings.pageNavTypes = fixed;
    } else {
      settings.viewNavTypes = fixed;
    }
    await _save();
  }

  /// Ringkasan jenis yang dicentang, misalnya "Default, Kata".
  String _navTypesLabel(Set<int> types) {
    final List<int> sorted = types.toList()..sort();
    return sorted.map(ReaderSettings.navTypeLabel).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Pengaturan Gestur Default',
      children: <Widget>[
        JieshuoRow(
          title: 'Tipe gestur default',
          subtitle: 'Pindah item mengikuti jenis navigasi yang dipilih.',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Tipe gestur default mengikuti jenis navigasi di '
                  'bawah ini.',
                ),
              ),
            );
          },
        ),
        JieshuoRow(
          title: 'Jenis halaman yang digunakan',
          value: _navTypesLabel(settings.pageNavTypes),
          subtitle: 'Centang semua yang dipakai; usap atas/bawah '
              'berganti jenis saat membaca.',
          onTap: () => _pickNavType(isPage: true),
        ),
        JieshuoRow(
          title: 'Jenis tampilan yang digunakan',
          value: _navTypesLabel(settings.viewNavTypes),
          subtitle: 'Centang semua yang dipakai; usap atas/bawah '
              'berganti jenis saat membaca.',
          onTap: () => _pickNavType(isPage: false),
        ),
        JieshuoRow(
          title: 'OCR',
          subtitle: 'Segera hadir — membaca teks dari gambar belum '
              'tersedia.',
          onTap: () => _soon(
            'OCR (membaca teks dari gambar) segera hadir.',
          ),
        ),
        JieshuoRow(
          title: 'Terjemahan',
          subtitle: 'Model bahasa bisa diunduh, lalu jalan offline.',
          onTap: () => _open(const TranslationScreen()),
        ),
        JieshuoRow(
          title: 'Tetap pada jenis navigasi saat jendela berubah',
          checked: settings.keepNavTypeOnWindowChange,
          onChecked: (bool value) {
            settings.keepNavTypeOnWindowChange = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Pengaturan gerakan alternatif',
          subtitle: 'Geser kanan/kiri pindah item, geser atas/bawah ganti mode baca.',
          checked: settings.invertGestures,
          onChecked: (bool value) {
            settings.invertGestures = value;
            _save();
          },
        ),
        const JieshuoRow(
          title: 'Gunakan gerakan multi jari',
          subtitle: 'Gerakan dua jari belum didukung.',
        ),
        const JieshuoRow(
          title: 'Gunakan sisi gerakan',
          subtitle: 'Segera hadir — gerakan tambahan pada ujung layar '
              'belum tersedia.',
        ),
        JieshuoRow(
          title: 'Pengaturan gerakan pinggir layar',
          subtitle: 'Segera hadir — gerakan pinggir layar belum tersedia.',
          onTap: () => _soon('Gerakan pinggir layar segera hadir.'),
        ),
        JieshuoRow(
          title: 'Gunakan multipart gestur',
          subtitle: 'Usap dua arah, misalnya ke kiri lalu ke kanan.',
          checked: settings.multipartGestures,
          onChecked: (bool value) {
            settings.multipartGestures = value;
            _save();
          },
        ),
        const JieshuoRow(
          title: 'Waktu tunggu untuk Gestur kedua',
          value: '500',
          subtitle: 'Ditentukan sistem Android, tidak bisa diubah.',
        ),
        JieshuoRow(
          title: 'Pengaturan Multi-part gestur',
          subtitle: 'Ubah fungsi tiap gerakan dua arah.',
          onTap: () => _open(
            CustomGestureEditor(
              settings: settings,
              onSettingsChanged: widget.onSettingsChanged,
            ),
          ),
        ),
      ],
    );
  }
}

/// Editor tema gerakan "kustom": daftar gerakan lengkap dengan
/// fungsinya. Ketuk satu gerakan untuk mengganti fungsinya.
/// Tombol SIMPAN menyimpan tema, BAGIKAN menyalin tema sebagai teks.
class CustomGestureEditor extends StatefulWidget {
  const CustomGestureEditor({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<CustomGestureEditor> createState() => _CustomGestureEditorState();
}

class _CustomGestureEditorState extends State<CustomGestureEditor> {
  late Map<String, String> _mapping;
  String? _selectedKey;

  @override
  void initState() {
    super.initState();
    _mapping = GestureTheme.fromJson(widget.settings.gestureThemeJson);
  }

  Future<void> _save() async {
    widget.settings.gestureThemeJson = GestureTheme.toJson(_mapping);
    await applySettings(widget.settings);
    await widget.onSettingsChanged();
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tema gerakan disimpan.')),
      );
    }
  }

  Future<void> _share() async {
    final String text = GestureTheme.toShareText(_mapping);
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tema gerakan disalin ke papan klip.'),
        ),
      );
    }
  }

  Future<void> _pickFunction(String key) async {
    final String current = _mapping[key] ?? GestureTheme.none;
    final int currentIndex = GestureTheme.assignableFunctions.indexOf(
      current,
    );
    final int? next = await _showChoiceDialog(
      context,
      title: GestureTheme.gestureLabels[key] ?? key,
      options: GestureTheme.assignableFunctions
          .map(
            (String id) => GestureTheme.functionLabels[id] ?? id,
          )
          .toList(),
      current: currentIndex < 0 ? 0 : currentIndex,
    );
    if (next == null) {
      return;
    }
    setState(() {
      _mapping[key] = GestureTheme.assignableFunctions[next];
      _selectedKey = key;
    });
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'kustom',
      actions: <Widget>[
        TextButton(
          onPressed: _share,
          child: const Text('BAGIKAN'),
        ),
        TextButton(
          onPressed: _save,
          child: const Text('SIMPAN'),
        ),
      ],
      children: <Widget>[
        ...GestureTheme.gestureKeys.map(
          (String key) => JieshuoRow(
            title: GestureTheme.gestureLabels[key] ?? key,
            value: GestureTheme.functionLabels[_mapping[key]] ??
                'Tidak ada perintah',
            selected: _selectedKey == key,
            onTap: () => _pickFunction(key),
          ),
        ),
        const JieshuoGroupTitle('Gerakan berhenti sejenak'),
        ...GestureTheme.holdGestures.entries.map(
          (MapEntry<String, String> entry) => JieshuoRow(
            title: GestureTheme.holdGestureLabels[entry.key] ?? entry.key,
            value: entry.value == 'standar'
                ? 'standar'
                : 'Tidak ada perintah',
            subtitle: 'Gerakan tahan tidak dideteksi Android.',
          ),
        ),
        JieshuoRow(
          title: 'Pulihkan bawaan',
          subtitle: 'Kembalikan semua gerakan ke pemetaan bawaan.',
          onTap: () {
            setState(() {
              _mapping = Map<String, String>.from(
                GestureTheme.defaultMapping,
              );
              _selectedKey = null;
            });
          },
        ),
      ],
    );
  }
}

/// Layar "Pengaturan pengguliran": pengumuman saat menggulir dan
/// gulir otomatis di akhir halaman.
class ScrollSettingsScreen extends StatefulWidget {
  const ScrollSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ScrollSettingsScreen> createState() => _ScrollSettingsScreenState();
}

class _ScrollSettingsScreenState extends State<ScrollSettingsScreen> {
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
      title: 'Pengaturan pengguliran',
      children: <Widget>[
        JieshuoRow(
          title: 'Umumkan saat menggulir',
          subtitle: 'Bacakan arah guliran saat halaman digulir.',
          checked: settings.scrollAnnounce,
          onChecked: (bool value) {
            settings.scrollAnnounce = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gulir halaman secara otomatis',
          subtitle: 'Gulir otomatis ke halaman berikutnya.',
          checked: settings.autoScrollPage,
          onChecked: (bool value) {
            settings.autoScrollPage = value;
            _save();
          },
        ),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Gulir halaman memakai gerakan "Gulir ke bawah" dan "Gulir '
            'ke atas" dari tema gerakan, atau dari menu global.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
      ],
    );
  }
}

/// Layar "Pengaturan tindakan ketuk": ketuk sekali, angkat jari,
/// sentuhan langsung, dan menu saat ditekan lama.
class TapSettingsScreen extends StatefulWidget {
  const TapSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<TapSettingsScreen> createState() => _TapSettingsScreenState();
}

class _TapSettingsScreenState extends State<TapSettingsScreen> {
  ReaderSettings get settings => widget.settings;

  Future<void> _save() async {
    await applySettings(settings);
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _pickDelay() async {
    final int? next = await _showChoiceDialog(
      context,
      title: 'Penundaan sentuh dan tahan',
      options: ReaderSettings.longPressDelayLabels,
      current: settings.longPressDelay,
    );
    if (next == null) {
      return;
    }
    settings.longPressDelay = next;
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Pengaturan tindakan ketuk',
      children: <Widget>[
        JieshuoRow(
          title: 'Ketuk sekali untuk mengaktifkan',
          subtitle: 'Ketuk sekali untuk mengaktifkan item yang difokuskan.',
          checked: settings.singleTapActivate,
          onChecked: (bool value) {
            settings.singleTapActivate = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Angkat jari dari suatu elemen untuk mengaktifkan',
          subtitle: 'Angkat jari untuk mengaktifkan elemen.',
          checked: settings.liftToActivate,
          onChecked: (bool value) {
            settings.liftToActivate = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Putar suara saat waktu tunggu fitur angkat',
          subtitle: settings.liftToActivate
              ? 'Bunyi pendek saat menunggu sebelum elemen diaktifkan.'
              : 'Hidupkan dulu "Angkat jari dari suatu elemen untuk '
                  'mengaktifkan" supaya suara ini berbunyi.',
          checked: settings.liftWaitSound,
          onChecked: settings.liftToActivate
              ? (bool value) {
                  settings.liftWaitSound = value;
                  _save();
                }
              : null,
        ),
        JieshuoRow(
          title: 'Gunakan sentuhan langsung dari perangkat',
          subtitle: 'Sentuhan langsung dari perangkat.',
          checked: settings.directTouch,
          onChecked: (bool value) {
            settings.directTouch = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Telusuri dan angkat jari untuk mengaktifkan',
          subtitle: 'Simulasikan klik lama dengan cara lepas dan sentuh '
              'tahan.',
          checked: settings.exploreLiftActivate,
          onChecked: (bool value) {
            settings.exploreLiftActivate = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Tampilkan menu tindakan saat ditekan lama',
          subtitle: 'Menampilkan pintasan menu ketika menekan lama pada '
              'item terfokus.',
          checked: settings.longPressActionMenu,
          onChecked: (bool value) {
            settings.longPressActionMenu = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Tampilkan tindakan yang tidak tersedia di menu',
          checked: settings.showUnavailableActions,
          onChecked: (bool value) {
            settings.showUnavailableActions = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Penundaan sentuh dan tahan',
          value: ReaderSettings.longPressDelayLabels[
              settings.longPressDelay],
          onTap: _pickDelay,
        ),
        JieshuoRow(
          title: 'Angkat jari untuk mengaktifkan opsi menu',
          subtitle: 'Angkat jari untuk memilih item di menu yang sedang '
              'terbuka.',
          checked: settings.liftToActivateMenuOption,
          onChecked: (bool value) {
            settings.liftToActivateMenuOption = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Angkat jari untuk mengaktifkan tombol navigasi',
          checked: settings.liftToActivateNavButton,
          onChecked: (bool value) {
            settings.liftToActivateNavButton = value;
            _save();
          },
        ),
      ],
    );
  }
}

/// Layar "Pengaturan tombol pintasan": tombol volume, tombol panah,
/// dan tombol headset.
class ShortcutSettingsScreen extends StatefulWidget {
  const ShortcutSettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<ShortcutSettingsScreen> createState() =>
      _ShortcutSettingsScreenState();
}

class _ShortcutSettingsScreenState extends State<ShortcutSettingsScreen> {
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

  Future<void> _pick({
    required String title,
    required List<String> options,
    required int current,
    required void Function(int value) setValue,
  }) async {
    final int? next = await _showChoiceDialog(
      context,
      title: title,
      options: options,
      current: current,
    );
    if (next == null) {
      return;
    }
    setValue(next);
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Pengaturan tombol pintasan',
      children: <Widget>[
        JieshuoRow(
          title: 'Gunakan tombol volume sebagai tombol pintasan',
          subtitle: 'Tekan lama tombol volume untuk menjalankan berbagai '
              'operasi.',
          checked: settings.volumeShortcut,
          onChecked: (bool value) {
            settings.volumeShortcut = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Tampilkan panel volume ketika menyesuaikan',
          checked: settings.showVolumePanel,
          onChecked: (bool value) {
            settings.showVolumePanel = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Saat membaca teks panjang, tekan tombol volume',
          value: ReaderSettings.volumeDuringLongTextLabels[
              settings.volumeDuringLongText],
          onTap: () => _pick(
            title: 'Saat membaca teks panjang, tekan tombol volume',
            options: ReaderSettings.volumeDuringLongTextLabels,
            current: settings.volumeDuringLongText,
            setValue: (int value) => settings.volumeDuringLongText = value,
          ),
        ),
        JieshuoRow(
          title: 'Gunakan tombol volume untuk menggerakkan',
          subtitle: 'Tekan singkat tombol volume atas/bawah untuk '
              'pindah ke item sebelumnya/berikutnya.',
          checked: settings.volumeUpShort == 1 &&
              settings.volumeDownShort == 1,
          onChecked: (bool value) {
            settings.volumeUpShort = value ? 1 : 0;
            settings.volumeDownShort = value ? 1 : 0;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Gunakan tombol panah untuk menggerakkan',
          subtitle: 'Tombol panah keyboard atau panel panah di layar.',
          checked: settings.arrowKeysToMove,
          onChecked: (bool value) {
            settings.arrowKeysToMove = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Buka panel panah',
          subtitle: 'Tombol panah besar di layar: atas, bawah, kiri, '
              'kanan, dan OK.',
          onTap: () => _open(const DpadPanelScreen()),
        ),
        JieshuoRow(
          title: 'Gunakan tombol headset untuk mengontrol',
          subtitle: 'Tekan headset untuk item berikutnya.',
          checked: settings.headsetButton,
          onChecked: (bool value) {
            settings.headsetButton = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Tekan tombol volume disaat yang bersamaan',
          subtitle: 'Tangguhkan penelusuran dengan sentuhan.',
          checked: settings.volumeBothPause,
          onChecked: (bool value) {
            settings.volumeBothPause = value;
            _save();
          },
        ),
        JieshuoRow(
          title: 'Tekan singkat tombol volume atas',
          value: ReaderSettings.volumeUpShortLabels[settings.volumeUpShort],
          onTap: () => _pick(
            title: 'Tekan singkat tombol volume atas',
            options: ReaderSettings.volumeUpShortLabels,
            current: settings.volumeUpShort,
            setValue: (int value) => settings.volumeUpShort = value,
          ),
        ),
        const JieshuoRow(
          title: 'Tekan lama tombol volume atas',
          value: 'Beralih lepas untuk mengaktifkan',
          subtitle: 'Tekan lama volume atas saat layar terkunci membacakan jam.',
        ),
        const JieshuoRow(
          title: 'Long press volume naik saat layar terkunci',
          value: 'Timer',
          subtitle: 'Membacakan jam dan baterai saat ini.',
        ),
        JieshuoRow(
          title: 'Tekan singkat tombol volume bawah',
          value: ReaderSettings.volumeDownShortLabels[
              settings.volumeDownShort],
          onTap: () => _pick(
            title: 'Tekan singkat tombol volume bawah',
            options: ReaderSettings.volumeDownShortLabels,
            current: settings.volumeDownShort,
            setValue: (int value) => settings.volumeDownShort = value,
          ),
        ),
        const JieshuoRow(
          title: 'Tekan lama tombol volume bawah',
          value: 'Mulai/berhenti membaca',
          subtitle: 'Menghidupkan atau mematikan pembacaan layar.',
        ),
      ],
    );
  }
}

/// Panel panah (D-pad) di layar: tombol panah besar untuk HP tanpa
/// keyboard fisik, supaya tetap bisa berpindah elemen dengan tombol
/// panah.
class DpadPanelScreen extends StatelessWidget {
  const DpadPanelScreen({super.key});

  Future<void> _press(BuildContext context, String direction) async {
    try {
      await ReaderChannel.dpad(direction);
    } on PlatformException {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Panel panah belum bisa dipakai karena layanan belum aktif.',
            ),
          ),
        );
      }
    }
  }

  Widget _dpadButton(
    BuildContext context,
    String label,
    String direction,
  ) {
    return Semantics(
      label: 'Panah $label',
      button: true,
      child: SizedBox(
        width: 96,
        height: 96,
        child: FilledButton(
          onPressed: () => _press(context, direction),
          child: Text(
            label,
            style: const TextStyle(fontSize: 28),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Panah'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            _dpadButton(context, 'Atas', 'up'),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                _dpadButton(context, 'Kiri', 'left'),
                const SizedBox(width: 12),
                _dpadButton(context, 'OK', 'ok'),
                const SizedBox(width: 12),
                _dpadButton(context, 'Kanan', 'right'),
              ],
            ),
            const SizedBox(height: 12),
            _dpadButton(context, 'Bawah', 'down'),
            const SizedBox(height: 24),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Atas dan bawah memindahkan ke item sebelumnya atau '
                'berikutnya. Kiri dan kanan memindahkan menurut jenis '
                'navigasi. OK mengaktifkan elemen yang difokus.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
