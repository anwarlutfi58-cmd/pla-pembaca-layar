import 'package:flutter/material.dart';

/// Widget daftar gaya Jieshuo (Commentary Screen Reader): satu baris
/// per menu, judul di atas, nilai atau keterangan kecil di bawah judul,
/// dan garis tepi pada baris yang sedang terpilih. Tanpa emoji, teks
/// besar.
///
/// Baris hidup/mati TIDAK memakai kotak centang terpisah di kanan:
/// barisnya cukup teks saja, seluruh baris bisa diketuk untuk mengubah
/// hidup/mati, dan statusnya diumumkan pembaca layar lewat semantik
/// baris itu sendiri (Semantics checked + kata "hidup"/"mati" di
/// label). Satu kotak centang terpisah di sebelah teks membuat
/// pembaca layar mengumumkan "dicentang" dua kali.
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

  /// Bila tidak null, baris ini adalah pengaturan hidup/mati dengan
  /// nilai ini. Statusnya diumumkan lewat semantik baris (bukan
  /// lewat kotak centang terpisah) dan diubah dengan mengetuk
  /// seluruh baris.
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
    // SATU baris = SATU simpul semantik: label gabungan hanya ada di
    // simpul Semantics ini, dan seluruh anak (teks judul/nilai/
    // keterangan + InkWell) dikeluarkan dari pohon semantik dengan
    // ExcludeSemantics. Tanpa itu, pembaca layar membaca label ini
    // LALU teks anaknya lagi — judul terdengar dobel ("Cari-Cari")
    // dan baris jadi dua pemberhentian fokus. Ketukan aksesibilitas
    // dijalankan lewat onTap simpul ini; ketukan sentuh langsung
    // tetap lewat InkWell di bawah.
    final VoidCallback? tapHandler = onTap ??
        (onChecked == null
            ? null
            : () => onChecked!(!(checked ?? false)));
    final Widget row = Semantics(
      label: semanticLabel,
      button: tapHandler != null,
      checked: checked,
      selected: selected,
      onTap: tapHandler,
      child: ExcludeSemantics(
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
                              ?.withOpacity(0.75),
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
                              ?.withOpacity(0.75),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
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

/// Pengubah angka TANPA penggeser (Ronde 4): daftar angka ketuk
/// satu angka satu baris di dalam dialog; mengetuk angka langsung
/// mengembalikannya. Langkah angka diturunkan dari [divisions]
/// seperti sebelumnya, tetapi tampilannya daftar, bukan slider.
Future<double?> showNumberEditor(
  BuildContext context, {
  required String title,
  required double current,
  required double min,
  required double max,
  required int divisions,
  required String Function(double value) format,
}) async {
  final List<double> values = <double>[
    for (int i = 0; i <= divisions; i++) min + (max - min) * i / divisions,
  ];
  return showDialog<double>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: values.length,
            itemBuilder: (BuildContext c, int i) {
              final double v = values[i];
              final bool selected = (v - current).abs() <
                  (max - min) / divisions / 2;
              return ListTile(
                title: Text(
                  format(v),
                  style: const TextStyle(fontSize: 20),
                ),
                selected: selected,
                trailing: selected
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.of(dialogContext).pop<double>(v),
              );
            },
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
        ],
      );
    },
  );
}
