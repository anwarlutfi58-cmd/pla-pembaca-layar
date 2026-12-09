import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/gesture_theme.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/content_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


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
