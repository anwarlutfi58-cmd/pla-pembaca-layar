import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Panel panah sebagai DAFTAR VERTIKAL (aturan tampilan Ronde 4:
/// lebih dari satu pilihan selalu daftar vertikal satu pilihan
/// satu baris — tidak ada tombol berjajar menyamping).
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

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Panel Panah',
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Kiri dan kanan selalu pindah elemen. Atas dan bawah '
            'menerapkan kontrol baca yang aktif. OK mengaktifkan '
            'elemen yang difokus.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
        ),
        JieshuoRow(
          title: 'Panah Atas',
          onTap: () => _press(context, 'up'),
        ),
        JieshuoRow(
          title: 'Panah Bawah',
          onTap: () => _press(context, 'down'),
        ),
        JieshuoRow(
          title: 'Panah Kiri',
          onTap: () => _press(context, 'left'),
        ),
        JieshuoRow(
          title: 'Panah Kanan',
          onTap: () => _press(context, 'right'),
        ),
        JieshuoRow(
          title: 'OK',
          subtitle: 'Aktifkan elemen yang difokus.',
          onTap: () => _press(context, 'ok'),
        ),
      ],
    );
  }
}
