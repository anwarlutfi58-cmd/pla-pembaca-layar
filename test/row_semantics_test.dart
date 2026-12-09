import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Uji bug label dobel: satu baris = satu simpul semantik dengan
/// label tunggal. Sebelumnya JieshuoRow membungkus baris dengan
/// Semantics(label: gabungan) sementara teks anak tetap bersemantik
/// sendiri, sehingga "Cari" terdengar "Cari-Cari" dan baris jadi
/// dua pemberhentian fokus.
void main() {
  List<String> allLabels(WidgetTester tester) {
    final List<String> out = <String>[];
    bool walk(SemanticsNode node) {
      final String label = node.getSemanticsData().label;
      if (label.isNotEmpty) {
        out.add(label);
      }
      node.visitChildren(walk);
      return true;
    }

    final SemanticsNode? root =
        tester.binding.rootPipelineOwner.semanticsOwner?.rootSemanticsNode;
    if (root != null) {
      walk(root);
    }
    return out;
  }

  testWidgets('satu baris satu simpul satu label', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: JieshuoPage(
          title: 'Beranda',
          children: <Widget>[
            JieshuoRow(title: 'Cari', onTap: () {}),
            JieshuoRow(
              title: 'Mode saku',
              checked: true,
              onChecked: (_) {},
            ),
            JieshuoRow(
              title: 'Kecepatan',
              value: '50',
              subtitle: 'persen',
              onTap: () {},
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final List<String> labels = allLabels(tester);
    // Judul "Cari" muncul di tepat satu simpul, satu kali.
    final List<String> cari =
        labels.where((String l) => l.contains('Cari')).toList();
    expect(cari.length, 1, reason: 'label Cari: $labels');
    expect('Cari'.allMatches(cari.single).length, 1);
    // Baris saklar: label + keadaan masing-masing satu kali.
    final List<String> saku =
        labels.where((String l) => l.contains('Mode saku')).toList();
    expect(saku.length, 1, reason: 'label Mode saku: $labels');
    expect('Mode saku'.allMatches(saku.single).length, 1);
    expect('hidup'.allMatches(saku.single).length, 1);
    // Baris nilai: judul, nilai, keterangan masing-masing satu kali.
    final List<String> cepat =
        labels.where((String l) => l.contains('Kecepatan')).toList();
    expect(cepat.length, 1, reason: 'label Kecepatan: $labels');
    expect('Kecepatan'.allMatches(cepat.single).length, 1);
    expect('50'.allMatches(cepat.single).length, 1);
    expect('persen'.allMatches(cepat.single).length, 1);
    // Tidak ada label yang mengulang kata yang sama dua kali
    // berturutan (pola "Cari, Cari" / "Cari-Cari").
    for (final String l in labels) {
      expect(
        RegExp(r'\b(\w+)[, ]+\1\b', caseSensitive: false).hasMatch(l),
        isFalse,
        reason: 'label dobel: $l',
      );
    }
    handle.dispose();
  });

  test('pindai statis: Semantics berlabel selalu berpasangan '
      'ExcludeSemantics', () {
    final List<File> files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((File f) => f.path.endsWith('.dart'))
        .toList();
    for (final File f in files) {
      final String text = f.readAsStringSync();
      if (text.contains('Semantics(') && text.contains('label:')) {
        expect(
          text.contains('ExcludeSemantics') ||
              text.contains('semanticsLabel'),
          isTrue,
          reason: '${f.path}: Semantics berlabel tanpa ExcludeSemantics '
              'akan menduplikasi teks anak',
        );
      }
    }
    // Widget baris bersama wajib memakai pola satu simpul.
    final String row =
        File('lib/widgets/jieshuo_list.dart').readAsStringSync();
    expect(row.contains('ExcludeSemantics'), isTrue);
    expect(row.contains('onTap: tapHandler'), isTrue);
  });
}
