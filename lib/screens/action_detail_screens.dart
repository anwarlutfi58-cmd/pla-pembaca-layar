import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/gesture_theme.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/content_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

part 'default_gestures_screen.dart';
part 'custom_gesture_editor.dart';
part 'scroll_settings_screen.dart';
part 'tap_settings_screen.dart';
part 'shortcut_settings_screen.dart';
part 'dpad_panel_screen.dart';

/// Dialog pemilih BANYAK nilai sekaligus (daftar multi-pilih seperti
/// CSR untuk "Jenis halaman yang digunakan" dan "Jenis tampilan yang
/// digunakan"). Mengembalikan set jenis yang dicentang, atau null
/// bila dibatalkan. Jenis "Terjemahan" hanya bisa dicentang bila
/// modelnya sudah diunduh.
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

/// Editor tema gerakan "kustom": daftar gerakan lengkap dengan
/// fungsinya. Ketuk satu gerakan untuk mengganti fungsinya.
/// Tombol SIMPAN menyimpan tema, BAGIKAN menyalin tema sebagai teks.

/// Layar "Pengaturan pengguliran": pengumuman saat menggulir dan
/// gulir otomatis di akhir halaman.

/// Layar "Pengaturan tindakan ketuk": ketuk sekali, angkat jari,
/// sentuhan langsung, dan menu saat ditekan lama.

/// Layar "Pengaturan tombol pintasan": tombol volume, tombol panah,
/// dan tombol headset.

/// Panel panah (D-pad) di layar: tombol panah besar untuk HP tanpa
/// keyboard fisik, supaya tetap bisa berpindah elemen dengan tombol
/// panah.

