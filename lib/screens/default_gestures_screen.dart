import 'package:flutter/material.dart';
import 'action_dialogs.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/content_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';
import 'custom_gesture_editor.dart';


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
    if (!mounted) {
      return;
    }
    final Set<int>? next = await showMultiChoiceDialog(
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

  /// Pilih SATU jenis navigasi aktif: pilihan ini langsung
  /// menjadi jenis yang dipakai usap kanan/kiri di layanan.
  Future<void> _pickActiveNavType() async {
    final int? picked = await showDialog<int>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Jenis navigasi aktif'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: ReaderSettings.pageNavTypeIds.length,
              itemBuilder: (BuildContext c, int i) {
                final int id = ReaderSettings.pageNavTypeIds[i];
                return ListTile(
                  title: Text(ReaderSettings.navTypeLabel(id)),
                  selected: settings.activeNavType == id,
                  onTap: () {
                    Navigator.of(dialogContext).pop(id);
                  },
                );
              },
            ),
          ),
        );
      },
    );
    if (picked == null) {
      return;
    }
    settings.activeNavType = picked;
    // Kontrol aktif harus tercentang di KEDUA set konteks supaya
    // benar-benar dipakai di aplikasi maupun di halaman web.
    if (!settings.pageNavTypes.contains(picked)) {
      settings.pageNavTypes = <int>{...settings.pageNavTypes, picked};
    }
    if (!settings.viewNavTypes.contains(picked)) {
      settings.viewNavTypes = <int>{...settings.viewNavTypes, picked};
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
          subtitle: 'Untuk halaman web. Centang kontrol baca yang '
              'ikut giliran; siklus hanya melewati yang tercentang.',
          onTap: () => _pickNavType(isPage: true),
        ),
        JieshuoRow(
          title: 'Jenis navigasi aktif',
          value: settings.activeNavType >= 0
              ? ReaderSettings.navTypeLabel(settings.activeNavType)
              : 'Ikut centang pertama',
          subtitle: 'Kontrol untuk usap atas/bawah. Usap kanan/kiri '
              'selalu pindah elemen.',
          onTap: _pickActiveNavType,
        ),
        JieshuoRow(
          title: 'Jenis tampilan yang digunakan',
          value: _navTypesLabel(settings.viewNavTypes),
          subtitle: 'Untuk aplikasi biasa. Centang kontrol baca yang '
              'ikut giliran; siklus hanya melewati yang tercentang.',
          onTap: () => _pickNavType(isPage: false),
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
