part of 'content_detail_screens.dart';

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
