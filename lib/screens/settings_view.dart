import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/number_choices.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/number_choice_screen.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';


class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _apply() async {
    await widget.settings.save();
    try {
      await ReaderChannel.setRate(widget.settings.rate);
      await ReaderChannel.setPitch(widget.settings.pitch);
      await ReaderChannel.setVolume(widget.settings.volume);
      await ReaderChannel.setLanguage(widget.settings.language);
      await ReaderChannel.setGranularity(widget.settings.granularity);
      await ReaderChannel.setVerbosity(widget.settings.verbosity);
      await ReaderChannel.setEarcons(widget.settings.earcons);
      await ReaderChannel.setInvertGestures(widget.settings.invertGestures);
      await ReaderChannel.setAutoReadNotifications(
        widget.settings.autoReadNotifications,
      );
      await ReaderChannel.setNotificationVoice(
        widget.settings.notificationVoice,
      );
    } on PlatformException {
      // Layanan belum berjalan; pengaturan tetap tersimpan dan akan
      // dipakai saat layanan dinyalakan.
    }
    await widget.onSettingsChanged();
    if (mounted) {
      setState(() {});
    }
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ReaderSettings settings = widget.settings;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Suara dan Baca'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          _sectionTitle(context, 'Kecepatan bicara'),
          ListTile(
            title: const Text('Kecepatan bicara'),
            subtitle: Text(
              'Angka ${NumberChoices.rateToNumber(settings.rate)} '
              'dari 1 sampai 100. Ketuk untuk memilih angka.',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final int? n = await Navigator.of(context).push<int>(
                MaterialPageRoute<int>(
                  builder: (BuildContext c) => NumberChoiceScreen(
                    title: 'Kecepatan bicara',
                    numbers: NumberChoices.hundred,
                    selected: NumberChoices.rateToNumber(settings.rate),
                    subtitle: 'Volume ini untuk suara bacaan. '
                        'Ketuk satu angka untuk langsung memakai.',
                  ),
                ),
              );
              if (n != null) {
                settings.rate = NumberChoices.rateToInternal(n);
                await _apply();
              }
            },
          ),
          _sectionTitle(context, 'Nada suara'),
          ListTile(
            title: const Text('Nada suara'),
            subtitle: Text(
              'Angka ${NumberChoices.pitchToNumber(settings.pitch)} '
              'dari 50 sampai 150 (100 = normal). Ketuk untuk memilih.',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final int? n = await Navigator.of(context).push<int>(
                MaterialPageRoute<int>(
                  builder: (BuildContext c) => NumberChoiceScreen(
                    title: 'Nada suara',
                    numbers: NumberChoices.pitchNumbers,
                    selected:
                        NumberChoices.pitchToNumber(settings.pitch),
                  ),
                ),
              );
              if (n != null) {
                settings.pitch = NumberChoices.pitchToInternal(n);
                await _apply();
              }
            },
          ),
          _sectionTitle(context, 'Volume teks ke ucapan'),
          ListTile(
            title: const Text('Volume teks ke ucapan'),
            subtitle: Text(
              'Angka ${NumberChoices.volumeToNumber(settings.volume)} '
              'dari 1 sampai 100. Ini volume suara bacaan, '
              'bukan volume musik.',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final int? n = await Navigator.of(context).push<int>(
                MaterialPageRoute<int>(
                  builder: (BuildContext c) => NumberChoiceScreen(
                    title: 'Volume teks ke ucapan',
                    numbers: NumberChoices.hundred,
                    selected:
                        NumberChoices.volumeToNumber(settings.volume),
                    subtitle: 'Volume suara bacaan layanan. '
                        'Terpisah dari Volume musik.',
                  ),
                ),
              );
              if (n != null) {
                settings.volume = NumberChoices.volumeToInternal(n);
                await _apply();
              }
            },
          ),
          _sectionTitle(context, 'Bahasa suara'),
          ...ReaderSettings.languages.map(
            (String code) => RadioListTile<String>(
              title: Text(
                ReaderSettings.languageLabels[code] ?? code,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              value: code,
              groupValue: settings.language,
              onChanged: (String? value) {
                if (value == null) {
                  return;
                }
                setState(() {
                  settings.language = value;
                });
                _apply();
              },
            ),
          ),
          _sectionTitle(context, 'Mode baca'),
          Text(
            'Geser atas atau bawah saat membaca untuk ganti mode ini.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          ...List<Widget>.generate(
            ReaderSettings.granularityLabels.length,
            (int index) => RadioListTile<int>(
              title: Text(
                ReaderSettings.granularityLabels[index],
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              value: index,
              groupValue: settings.granularity,
              onChanged: (int? value) {
                if (value == null) {
                  return;
                }
                setState(() {
                  settings.granularity = value;
                  settings.activeNavType =
                      ReaderSettings.navTypeForGranularity(value);
                });
                _apply();
              },
            ),
          ),
          _sectionTitle(context, 'Keluasan bacaan'),
          ...List<Widget>.generate(
            ReaderSettings.verbosityLabels.length,
            (int index) => RadioListTile<int>(
              title: Text(
                ReaderSettings.verbosityLabels[index],
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              value: index,
              groupValue: settings.verbosity,
              onChanged: (int? value) {
                if (value == null) {
                  return;
                }
                setState(() {
                  settings.verbosity = value;
                });
                _apply();
              },
            ),
          ),
          _sectionTitle(context, 'Suara penanda (earcon)'),
          SwitchListTile(
            title: Text(
              settings.earcons ? 'Earcon hidup' : 'Earcon mati',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            subtitle: const Text(
              'Bunyi pendek saat pindah elemen atau saat mengetuk.',
            ),
            value: settings.earcons,
            onChanged: (bool value) {
              setState(() {
                settings.earcons = value;
              });
              _apply();
            },
          ),
          _sectionTitle(context, 'Skema gerakan'),
          SwitchListTile(
            title: Text(
              settings.invertGestures
                  ? 'Gerakan dibalik (ala TalkBack)'
                  : 'Gerakan ala CSR (bawaan)',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            subtitle: const Text(
              'Bawaan CSR: geser bawah = elemen berikut, geser atas = '
              'elemen sebelumnya. Bila dibalik: geser kanan = berikut, '
              'geser kiri = sebelumnya, geser atas/bawah = ganti mode baca.',
            ),
            value: settings.invertGestures,
            onChanged: (bool value) {
              setState(() {
                settings.invertGestures = value;
              });
              _apply();
            },
          ),
          _sectionTitle(context, 'Notifikasi'),
          SwitchListTile(
            title: Text(
              settings.autoReadNotifications
                  ? 'Bacakan notifikasi otomatis: hidup'
                  : 'Bacakan notifikasi otomatis: mati',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            subtitle: const Text(
              'Notifikasi yang masuk dibacakan saat datang.',
            ),
            value: settings.autoReadNotifications,
            onChanged: (bool value) {
              setState(() {
                settings.autoReadNotifications = value;
              });
              _apply();
            },
          ),
          SwitchListTile(
            title: Text(
              settings.notificationVoice
                  ? 'Suara berbeda untuk notifikasi: hidup'
                  : 'Suara berbeda untuk notifikasi: mati',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            subtitle: const Text(
              'Notifikasi dibacakan dengan nada lebih tinggi, seperti '
              'TTS per skenario di CSR, supaya tidak tercampur dengan '
              'bacaan layar utama.',
            ),
            value: settings.notificationVoice,
            onChanged: (bool value) {
              setState(() {
                settings.notificationVoice = value;
              });
              _apply();
            },
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              await _apply();
              try {
                await ReaderChannel.speak(
                  'Pengaturan tersimpan. Kecepatan '
                  '${settings.rate.toStringAsFixed(1)}.',
                );
              } on PlatformException {
                // Layanan belum berjalan; pengaturan tetap tersimpan.
              }
            },
            child: const Text('Simpan dan Dengar Suara'),
          ),
        ],
      ),
    );
  }
}
