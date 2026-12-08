import 'package:flutter/material.dart';

/// Widget daftar gaya Jieshuo (Commentary Screen Reader): satu baris
/// per menu, judul di atas, nilai atau keterangan kecil di bawah judul,
/// kotak centang di kanan untuk pengaturan hidup/mati, dan garis tepi
/// pada baris yang sedang terpilih. Tanpa emoji, teks besar.
class JieshuoRow extends StatelessWidget {
  const JieshuoRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.checked,
    this.selected = false,
    this.onTap,
    this.onChecked,
  });

  /// Judul baris.
  final String title;

  /// Keterangan kecil di bawah judul.
  final String? subtitle;

  /// Nilai yang ditampilkan di bawah judul (misalnya "50" atau nama
  /// mesin TTS). Bila [subtitle] juga ada, nilai ditampilkan sesudah
  /// keterangan.
  final String? value;

  /// Bila tidak null, tampilkan kotak centang di kanan dengan nilai ini.
  final bool? checked;

  /// Bila true, baris diberi garis tepi (baris terpilih).
  final bool selected;

  final VoidCallback? onTap;
  final ValueChanged<bool>? onChecked;

  @override
  Widget build(BuildContext context) {
    final String semanticLabel = <String>[
      title,
      if (value != null) value!,
      if (subtitle != null) subtitle!,
      if (checked != null) checked! ? 'hidup' : 'mati',
      if (selected) 'terpilih',
    ].join(', ');
    final Widget row = Semantics(
      label: semanticLabel,
      button: onTap != null,
      checked: checked,
      selected: selected,
      child: InkWell(
        onTap: onTap ??
            (onChecked == null
                ? null
                : () => onChecked!(!(checked ?? false))),
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: selected
              ? BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(4),
                )
              : null,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 16,
                          color: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.color
                              ?.withValues(alpha: 0.75),
                          height: 1.4,
                        ),
                      ),
                    ],
                    if (value != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        value!,
                        style: TextStyle(
                          fontSize: 16,
                          color: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.color
                              ?.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (checked != null)
                Checkbox(
                  value: checked,
                  onChanged: (bool? next) {
                    if (next != null) {
                      onChecked?.call(next);
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
    return row;
  }
}

/// Judul kelompok di dalam layar pengaturan (misalnya "Mulai").
class JieshuoGroupTitle extends StatelessWidget {
  const JieshuoGroupTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Layar daftar gaya Jieshuo: AppBar gelap dengan tombol kembali di
/// kiri atas, isi daftar dengan garis pemisah tipis antar baris.
class JieshuoPage extends StatelessWidget {
  const JieshuoPage({
    super.key,
    required this.title,
    required this.children,
    this.actions,
  });

  final String title;
  final List<Widget> children;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: actions,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: children.length,
        separatorBuilder: (BuildContext context, int index) =>
            const Divider(height: 1),
        itemBuilder: (BuildContext context, int index) => children[index],
      ),
    );
  }
}

/// Dialog pengubah angka (kecepatan, volume, nada): slider besar
/// dengan nilai yang sedang dipilih dan tombol Simpan / Batal.
Future<double?> showNumberEditor(
  BuildContext context, {
  required String title,
  required double current,
  required double min,
  required double max,
  required int divisions,
  required String Function(double value) format,
}) async {
  double temp = current;
  return showDialog<double>(
    context: context,
    builder: (BuildContext dialogContext) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return AlertDialog(
            title: Text(title),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  format(temp),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Semantics(
                  label: '$title ${format(temp)}',
                  child: Slider(
                    value: temp,
                    min: min,
                    max: max,
                    divisions: divisions,
                    onChanged: (double value) {
                      setState(() {
                        temp = value;
                      });
                    },
                  ),
                ),
              ],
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
