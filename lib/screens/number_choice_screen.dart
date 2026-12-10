import 'package:flutter/material.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Layar daftar angka ketuk (Ronde 4): satu angka satu baris,
/// angka aktif terpilih, mengetuk angka langsung memilihnya dan
/// kembali. Dipakai untuk Kecepatan, Nada, Volume teks ke ucapan,
/// dan Volume musik — menggantikan semua penggeser.
class NumberChoiceScreen extends StatelessWidget {
  const NumberChoiceScreen({
    super.key,
    required this.title,
    required this.numbers,
    required this.selected,
    this.subtitle,
  });

  final String title;
  final List<int> numbers;
  final int selected;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: title,
      children: <Widget>[
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              subtitle!,
              style: const TextStyle(fontSize: 17, height: 1.5),
            ),
          ),
        ...numbers.map(
          (int n) => JieshuoRow(
            title: '$n',
            selected: n == selected,
            onTap: () => Navigator.of(context).pop<int>(n),
          ),
        ),
      ],
    );
  }
}
