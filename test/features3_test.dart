import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pla_pembaca_layar/models/features3_registry.dart';
import 'package:pla_pembaca_layar/models/menu200_registry.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';

/// Uji ronde 3: 150 fitur baru nyata + perbaikan bug navigasi.
void main() {
  test('150 fitur lengkap dan unik', () {
    expect(features3Defs.length, 150);
    expect(features3Defs.map((d) => d.name).toSet().length, 150);
    expect(features3Defs.map((d) => d.key).toSet().length, 150);
    for (final d in features3Defs) {
      expect(d.name.contains(' '), isFalse, reason: d.name);
      expect(d.key.startsWith('f3_'), isTrue, reason: d.key);
    }
  });

  test('FEATURES3.md sama dengan registry', () {
    final List<String> lines = File('FEATURES3.md')
        .readAsLinesSync()
        .where((String l) => RegExp(r'^\d+\. ').hasMatch(l))
        .map((String l) =>
            l.replaceFirst(RegExp(r'^\d+\. '), '').split(' — ').first)
        .toList();
    expect(lines.length, 150);
    expect(lines, features3Defs.map((d) => d.name).toList());
  });

  test('tidak tumpang tindih ronde 2', () {
    final Set<String> names200 = menu200Defs.map((d) => d.name).toSet();
    final Set<String> keys200 = menu200Defs.map((d) => d.key).toSet();
    for (final d in features3Defs) {
      expect(names200.contains(d.name), isFalse, reason: d.name);
      expect(keys200.contains(d.key), isFalse, reason: d.key);
    }
  });

  test('tiap fitur punya berkasnya sendiri', () {
    for (int i = 0; i < features3Defs.length; i++) {
      final String name = features3Defs[i].name.toLowerCase();
      final File f = File(
        'lib/screens/features3/f${i.toString().padLeft(3, '0')}_$name.dart',
      );
      expect(f.existsSync(), isTrue, reason: f.path);
    }
  });

  test('tiap kunci fitur dipakai di sisi Kotlin', () {
    final StringBuffer all = StringBuffer();
    for (final FileSystemEntity e in Directory(
      'android/app/src/main/kotlin/id/pla/pembacalayar',
    ).listSync()) {
      if (e is File && e.path.endsWith('.kt')) {
        all.write(e.readAsStringSync());
      }
    }
    final String kotlin = all.toString();
    expect(kotlin.contains('Features3.load'), isTrue);
    expect(kotlin.contains('Features3.processText'), isTrue);
    expect(kotlin.contains('Features3.notifDecision'), isTrue);
    expect(kotlin.contains('Features3.otpSpeech'), isTrue);
    expect(kotlin.contains('Features3.batteryMessage'), isTrue);
    for (final d in features3Defs) {
      expect(kotlin.contains(d.key), isTrue, reason: d.key);
    }
  });

  test('bawaan Dart sama dengan bawaan Kotlin Features3', () {
    final String kt = File(
      'android/app/src/main/kotlin/id/pla/pembacalayar/Features3.kt',
    ).readAsStringSync();
    for (final d in features3Defs) {
      if (d.kind == 'bool') {
        expect(kt.contains('"${d.key}" to ${d.defaultValue}'), isTrue,
            reason: d.key);
      } else if (d.kind == 'slider') {
        expect(kt.contains('"${d.key}" to ${d.defaultValue}'), isTrue,
            reason: d.key);
      } else {
        expect(kt.contains('"${d.key}" to "${d.defaultValue}"'), isTrue,
            reason: d.key);
      }
    }
  });

  test('tidak ada string terlarang di berkas ronde 3', () {
    const List<String> forbidden = <String>[
      'segera',
      'akan datang',
      'dalam pengembangan',
      'Periksa status',
      'Tes suara',
      'Status layanan:',
      'Perlindungan latar belakang',
    ];
    final List<File> files = <File>[
      File('lib/models/features3_registry.dart'),
      File('FEATURES3.md'),
      for (final FileSystemEntity e
          in Directory('lib/screens/features3').listSync())
        if (e is File) e,
    ];
    for (final File f in files) {
      final String text = f.readAsStringSync().toLowerCase();
      for (final String bad in forbidden) {
        expect(text.contains(bad.toLowerCase()), isFalse,
            reason: '${f.path}: $bad');
      }
    }
  });

  test('bug navigasi: mode baca mengaktifkan jenis yang benar', () {
    expect(ReaderSettings.navTypeForGranularity(0), 1);
    expect(ReaderSettings.navTypeForGranularity(1), 2);
    expect(ReaderSettings.navTypeForGranularity(2), 6);
    expect(ReaderSettings.navTypeForGranularity(3), 7);
    expect(ReaderSettings.navTypeForGranularity(4), 3);
  });

  test('bug navigasi: layanan memakai strategi + jenis aktif', () {
    final String svc = File(
      'android/app/src/main/kotlin/id/pla/pembacalayar/'
      'PlaScreenReaderService.kt',
    ).readAsStringSync();
    // Strategi satu pintu untuk ke-13 jenis.
    expect(svc.contains('NavStrategy.planFor(currentNavType)'), isTrue);
    // Jenis aktif dari pilihan tersimpan, bukan centang pertama.
    expect(svc.contains('NavStrategy.resolveActive'), isTrue);
    expect(svc.contains('"active_nav_type"'), isTrue);
    // Ronde 4: D-pad fisik dan panel — kiri/kanan selalu elemen,
    // atas/bawah menerapkan kontrol baca aktif.
    expect(svc.contains('KEYCODE_DPAD_LEFT -> moveHorizontalElement(-1)'),
        isTrue);
    expect(svc.contains('KEYCODE_DPAD_RIGHT -> moveHorizontalElement(1)'),
        isTrue);
    expect(svc.contains('"left" -> service.moveHorizontalElement(-1)'),
        isTrue);
    expect(svc.contains('"up" -> service.moveVerticalByControl(-1)'),
        isTrue);
    // Pengumuman kontrol berasal dari kontrol yang sama dengan gerak.
    expect(svc.contains('Kontrol baca: '), isTrue);
    final String nav = File(
      'android/app/src/main/kotlin/id/pla/pembacalayar/NavStrategy.kt',
    ).readAsStringSync();
    expect(nav.contains('ACTION_SAME_KIND'), isTrue);
    expect(nav.contains('NAV_SENTENCE'), isTrue);
    expect(nav.contains('NAV_LINE'), isTrue);
  });

  test('bug navigasi: aplikasi meneruskan jenis aktif', () {
    final String apply =
        File('lib/screens/settings_apply.dart').readAsStringSync();
    expect(apply.contains("'active_nav_type': settings.activeNavType"),
        isTrue);
    final String dg =
        File('lib/screens/default_gestures_screen.dart').readAsStringSync();
    expect(dg.contains('Jenis navigasi aktif'), isTrue);
    final String rs =
        File('lib/models/reader_settings.dart').readAsStringSync();
    expect(rs.contains("_keyActiveNavType = 'active_nav_type'"), isTrue);
  });
}
