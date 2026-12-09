import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/gesture_theme.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/content_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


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
