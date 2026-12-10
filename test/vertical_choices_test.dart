import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pla_pembaca_layar/screens/dpad_panel_screen.dart';
import 'package:pla_pembaca_layar/screens/number_choice_screen.dart';

void main() {
  testWidgets('daftar angka tampil vertikal satu angka satu baris',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: NumberChoiceScreen(
          title: 'Kecepatan bicara',
          numbers: <int>[1, 2, 3, 4, 5],
          selected: 3,
        ),
      ),
    );
    final List<double> ys = <double>[];
    for (final int n in <int>[1, 2, 3, 4, 5]) {
      final Finder f = find.text('$n');
      expect(f, findsOneWidget);
      ys.add(tester.getCenter(f).dy);
    }
    // Semua baris berbeda tinggi (vertikal), tidak ada yang sejajar.
    expect(ys.toSet().length, 5);
    for (int i = 1; i < ys.length; i++) {
      expect(ys[i] > ys[i - 1], isTrue);
    }
  });

  testWidgets('panel panah tampil sebagai daftar vertikal',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: DpadPanelScreen()),
    );
    final List<String> labels = <String>[
      'Panah Atas',
      'Panah Bawah',
      'Panah Kiri',
      'Panah Kanan',
      'OK',
    ];
    final List<double> ys = <double>[];
    for (final String label in labels) {
      final Finder f = find.text(label);
      expect(f, findsOneWidget, reason: label);
      ys.add(tester.getCenter(f).dy);
    }
    expect(ys.toSet().length, labels.length);
    // Tidak ada tombol berjajar: semua tombol panel adalah baris
    // daftar, bukan FilledButton menyamping.
    expect(find.byType(FilledButton), findsNothing);
  });
}
