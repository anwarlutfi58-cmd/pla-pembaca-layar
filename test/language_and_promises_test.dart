import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Pindai bahasa Inggris umum pada string antarmuka + pindai
/// string janji terlarang di SELURUH aplikasi dan dokumen
/// pengguna. Hasil wajib nol (Ronde 4).
void main() {
  const List<String> englishWords = <String>[
    'the', 'and', 'with', 'for', 'from', 'please', 'loading',
    'enabled', 'disabled', 'previous', 'speech', 'voice', 'custom',
    'single', 'settings', 'window', 'toggle', 'switch', 'button',
    'click', 'scroll', 'gesture', 'focus', 'swipe', 'engine',
    'download', 'upload', 'record', 'password', 'account',
    'battery', 'language', 'double',
  ];
  const List<String> allowed = <String>[
    'TalkBack', 'Commentary Screen Reader', 'Groups.io',
    'Accessible Android', 'Switching', 'Comparing',
    'Scenario-Adaptive', 'TTS Configurations', 'WhatsApp',
  ];

  List<String> uiStrings(String text) {
    final List<String> out = <String>[];
    for (final RegExpMatch m
        in RegExp(r"'([^'\n]{5,200})'").allMatches(text)) {
      String s = m.group(1)!;
      if (!s.contains(' ')) {
        continue;
      }
      // Buang interpolasi kode sebelum memeriksa.
      s = s.replaceAll(RegExp(r'\$\{[^}]*\}'), ' ');
      s = s.replaceAll(RegExp(r'\$[a-zA-Z_][a-zA-Z0-9_.]*'), ' ');
      if (s.contains('[') || s.contains(']') || s.contains('=') ||
          s.contains('(') || s.contains(')') || s.contains('{') ||
          s.contains('}') || s.contains('<') || s.contains('>') ||
          s.contains('\\') || s.startsWith('package:')) {
        continue;
      }
      out.add(s);
    }
    return out;
  }

  test('tidak ada kata Inggris umum pada string antarmuka lib', () {
    for (final FileSystemEntity e
        in Directory('lib').listSync(recursive: true)) {
      if (e is! File || !e.path.endsWith('.dart')) {
        continue;
      }
      for (final String s in uiStrings(e.readAsStringSync())) {
        if (allowed.any((String a) => s.contains(a))) {
          continue;
        }
        for (final String w in englishWords) {
          expect(
            RegExp('\\b$w\\b').hasMatch(s.toLowerCase()),
            isFalse,
            reason: '${e.path}: "$s" mengandung "$w"',
          );
        }
      }
    }
  });

  test('tidak ada kata Inggris umum pada ucapan layanan Kotlin', () {
    final Directory dir =
        Directory('android/app/src/main/kotlin/id/pla/pembacalayar');
    for (final FileSystemEntity e in dir.listSync()) {
      if (e is! File || !e.path.endsWith('.kt')) {
        continue;
      }
      final String text = e.readAsStringSync();
      for (final RegExpMatch m
          in RegExp(r'speak\(\s*"([^"\n]{5,200})"').allMatches(text)) {
        String s = m.group(1)!;
        s = s.replaceAll(RegExp(r'\$[a-zA-Z_][a-zA-Z0-9_.]*'), ' ');
        if (allowed.any((String a) => s.contains(a))) {
          continue;
        }
        for (final String w in englishWords) {
          expect(
            RegExp('\\b$w\\b').hasMatch(s.toLowerCase()),
            isFalse,
            reason: '${e.path}: "$s" mengandung "$w"',
          );
        }
      }
    }
  });

  test('tidak ada string janji terlarang di mana pun', () {
    const List<String> promises = <String>[
      'segera hadir',
      'akan datang',
      'dalam pengembangan',
      'coming soon',
      'segera tersedia',
      'akan segera',
      'fitur mendatang',
      'stay tuned',
      'under development',
      'under construction',
    ];
    // Catatan: direktori test tidak dipindai karena berkas uji
    // pindai lain (menu200_test, features3_test) sendiri memuat
    // daftar frasa terlarang sebagai data ujinya.
    final List<Directory> roots = <Directory>[
      Directory('lib'),
      Directory('android/app/src/main/kotlin'),
    ];
    for (final Directory root in roots) {
      for (final FileSystemEntity e in root.listSync(recursive: true)) {
        if (e is! File) {
          continue;
        }
        // Berkas uji ini sendiri memuat daftar frasa yang dicari.
        if (e.path.endsWith('language_and_promises_test.dart')) {
          continue;
        }
        final String text = e.readAsStringSync().toLowerCase();
        for (final String p in promises) {
          expect(text.contains(p), isFalse,
              reason: '${e.path}: "$p"');
        }
      }
    }
    for (final String doc in <String>[
      'README.md',
      'MENUS.md',
      'FEATURES3.md',
      'ACCESSIBILITY_DECLARATION.md',
      'PRIVACY_POLICY.md',
    ]) {
      final String text = File(doc).readAsStringSync().toLowerCase();
      for (final String p in promises) {
        expect(text.contains(p), isFalse, reason: '$doc: "$p"');
      }
    }
  });
}
