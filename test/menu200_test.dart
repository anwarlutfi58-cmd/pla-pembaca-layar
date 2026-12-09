import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pla_pembaca_layar/models/menu200_registry.dart';

/// Uji ronde 2: 200 menu nyata, grup suara lengkap, Beranda bersih.
int fnv1a(List<int> bytes) {
  int h = 0x811c9dc5;
  for (final int b in bytes) {
    h ^= b;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h;
}

void main() {
  test('200 menu lengkap, unik, satu kata', () {
    expect(menu200Defs.length, 200);
    final Set<String> names = menu200Defs.map((d) => d.name).toSet();
    expect(names.length, 200);
    final Set<String> keys = menu200Defs.map((d) => d.key).toSet();
    expect(keys.length, 200);
    for (final String n in names) {
      expect(n.contains(' '), isFalse, reason: n);
    }
  });

  test('MENUS.md sama dengan registry', () {
    final List<String> lines = File('MENUS.md')
        .readAsLinesSync()
        .where((String l) => RegExp(r'^\d+\. ').hasMatch(l))
        .map((String l) => l.replaceFirst(RegExp(r'^\d+\. '), ''))
        .toList();
    expect(lines.length, 200);
    expect(lines, menu200Defs.map((d) => d.name).toList());
  });

  test('tiap menu punya berkasnya sendiri', () {
    for (int i = 0; i < menu200Defs.length; i++) {
      final String name = menu200Defs[i].name.toLowerCase();
      final File f = File(
        'lib/screens/menu200/m${i.toString().padLeft(3, '0')}_$name.dart',
      );
      expect(f.existsSync(), isTrue, reason: f.path);
    }
  });

  test('tiap kunci menu dipakai di sisi Kotlin', () {
    final StringBuffer all = StringBuffer();
    for (final FileSystemEntity e in Directory(
      'android/app/src/main/kotlin/id/pla/pembacalayar',
    ).listSync()) {
      if (e is File && e.path.endsWith('.kt')) {
        all.write(e.readAsStringSync());
      }
    }
    final String kotlin = all.toString();
    expect(kotlin.contains('Menu200.load'), isTrue);
    for (final d in menu200Defs) {
      expect(kotlin.contains(d.key), isTrue, reason: d.key);
    }
  });

  test('tidak ada string terlarang di UI', () {
    const List<String> forbidden = <String>[
      'segera',
      'akan datang',
      'dalam pengembangan',
      'Periksa status',
      'Tes suara',
      'Nyalakan Layanan di Pengaturan',
      'Status layanan:',
      'Perlindungan latar belakang',
    ];
    for (final FileSystemEntity e
        in Directory('lib').listSync(recursive: true)) {
      if (e is File && e.path.endsWith('.dart')) {
        final String text = e.readAsStringSync().toLowerCase();
        for (final String f in forbidden) {
          expect(text.contains(f.toLowerCase()), isFalse,
              reason: '${e.path}: $f');
        }
      }
    }
  });

  test('grup suara: set lengkap 28 kejadian, berkas berbeda', () {
    expect(menu200GroupIds.length, 4);
    expect(menu200Actions.length, 28);
    for (final String gid in menu200GroupIds) {
      final Map<String, String> set = menu200GroupSounds[gid]!;
      expect(set.length, 28, reason: gid);
      final Set<int> hashes = <int>{};
      for (final String ev in menu200Actions) {
        final String base = set[ev]!;
        final File f = File('android/app/src/main/res/raw/snd_$base.ogg');
        expect(f.existsSync(), isTrue, reason: f.path);
        final List<int> bytes = f.readAsBytesSync();
        expect(bytes.length, greaterThan(1000), reason: f.path);
        hashes.add(fnv1a(bytes));
      }
      // Semua berkas dalam satu grup berbeda isinya.
      expect(hashes.length, 28, reason: gid);
    }
  });

  test('registry grup Dart konsisten dengan Kotlin SoundGroups', () {
    final String kt = File(
      'android/app/src/main/kotlin/id/pla/pembacalayar/SoundGroups.kt',
    ).readAsStringSync();
    for (final String gid in menu200GroupIds) {
      expect(kt.contains('"$gid" to mapOf('), isTrue, reason: gid);
      for (final String ev in menu200Actions) {
        final String inst = menu200GroupInstruments[gid]![ev]!;
        expect(kt.contains('"$ev" to "$inst"'), isTrue,
            reason: '$gid/$ev/$inst');
      }
    }
  });

  test('jalur pratinjau memakai berkas kejadian itu + impor nyata', () {
    final String svc = File(
      'android/app/src/main/kotlin/id/pla/pembacalayar/'
      'PlaScreenReaderService.kt',
    ).readAsStringSync();
    expect(svc.contains('Menu200.resolveSoundFile'), isTrue);
    expect(svc.contains('playCustomSound'), isTrue);
    expect(svc.contains('setOnLoadCompleteListener'), isTrue);
    final String main = File(
      'android/app/src/main/kotlin/id/pla/pembacalayar/MainActivity.kt',
    ).readAsStringSync();
    expect(main.contains('importSoundForEvent'), isTrue);
    expect(main.contains('ACTION_OPEN_DOCUMENT'), isTrue);
  });

  test('Beranda: daftar persis, unik, tanpa dobel tujuan', () {
    final String home =
        File('lib/screens/home_screen_view.dart').readAsStringSync();
    final List<String> titles =
        RegExp(r"MapEntry<String, VoidCallback>\(\s*'([^']+)'")
            .allMatches(home)
            .map((Match m) => m.group(1)!)
            .toList();
    expect(titles, <String>[
      'Cari',
      'Pengaturan umum',
      'Pengaturan teks ke ucapan',
      'Pengaturan umpan balik',
      'Pengaturan tindakan',
      'Pengaturan pengucapan konten',
      'Pengaturan notifikasi',
      'Pengaturan lanjutan',
      'Ekstensi',
      'Plugin dan peralatan',
      'Unduh fitur tambahan',
      'Pengaturan lainnya',
      'Pengaturan aksesibilitas',
      'Pusat pengguna',
      'Ekstra',
      'Bantuan dan umpan balik',
    ]);
    expect(titles.toSet().length, titles.length);
    // AboutScreen hanya dari satu baris Beranda (Pusat pengguna).
    expect('AboutScreen('.allMatches(home).length, 1);
  });

  test('gestur L: bawah-kanan menu, bawah-kiri papan klip', () {
    final String dart =
        File('lib/models/gesture_theme.dart').readAsStringSync();
    expect(dart, contains("'swipe_down_right': mainMenu"));
    expect(dart, contains("'swipe_down_left': clipboardMenu"));
    final String kotlin = File(
      'android/app/src/main/kotlin/id/pla/pembacalayar/GestureMap.kt',
    ).readAsStringSync();
    expect(kotlin, contains('"swipe_down_right" to "main_menu"'));
    expect(kotlin, contains('"swipe_down_left" to "clipboard_menu"'));
  });

  test('menu L dibangun dari konfigurasi tersimpan', () {
    final String svc = File(
      'android/app/src/main/kotlin/id/pla/pembacalayar/'
      'PlaScreenReaderService.kt',
    ).readAsStringSync();
    expect(svc, contains('MenuL.buildLabels'));
    expect(
      File('android/app/src/main/kotlin/id/pla/pembacalayar/MenuL.kt')
          .existsSync(),
      isTrue,
    );
    for (final String kind in <String>[
      'global',
      'action',
      'extra',
      'clipboard',
    ]) {
      expect(
        File('lib/screens/lmenu_${kind}_screen.dart').existsSync(),
        isTrue,
        reason: 'layar menu L hilang: $kind',
      );
    }
  });

  test('riwayat papan klip: penyimpanan, layar, saluran', () {
    final String svc = File(
      'android/app/src/main/kotlin/id/pla/pembacalayar/'
      'PlaScreenReaderService.kt',
    ).readAsStringSync();
    expect(svc, contains('ClipboardHistory.add'));
    final String clipKt = File(
      'android/app/src/main/kotlin/id/pla/pembacalayar/'
      'ClipboardHistory.kt',
    ).readAsStringSync();
    expect(clipKt, contains('"clip_history"'));
    expect(clipKt, contains('MAX_ITEMS = 50'));
    expect(
      File('lib/screens/clipboard_history_screen.dart').existsSync(),
      isTrue,
    );
    final String channel =
        File('lib/services/reader_channel.dart').readAsStringSync();
    expect(channel, contains('getClipHistory'));
    expect(channel, contains('deleteClipItem'));
    expect(channel, contains('clearClipHistory'));
  });

  test('fitur lanjutan nyata: OCR, AI, jadwal, cadangan, overlay', () {
    final String main = File(
      'android/app/src/main/kotlin/id/pla/pembacalayar/MainActivity.kt',
    ).readAsStringSync();
    expect(main, contains('TextRecognition'));
    expect(main, contains('aiTest'));
    expect(main, contains('setExactAndAllowWhileIdle'));
    expect(main, contains('ACTION_CREATE_DOCUMENT'));
    final String svc = File(
      'android/app/src/main/kotlin/id/pla/pembacalayar/'
      'PlaScreenReaderService.kt',
    ).readAsStringSync();
    expect(svc, contains('TYPE_ACCESSIBILITY_OVERLAY'));
    expect(svc, contains('executeVoiceCommand'));
    for (final String f in <String>[
      'ocr_screen.dart',
      'asisten_screen.dart',
      'ai_model_screen.dart',
      'jadwal_screen.dart',
      'profil_screen.dart',
      'data_screen.dart',
      'cadangan_screen.dart',
      'menu_pengaturan_screen.dart',
      'menu_utama_screen.dart',
      'ekstensi_screen.dart',
      'timer_screen.dart',
      'kalkulator_screen.dart',
    ]) {
      expect(File('lib/screens/$f').existsSync(), isTrue,
          reason: 'layar hilang: $f');
    }
  });

  test('tidak ada dua baris satu layar ke tujuan yang sama', () {
    for (final FileSystemEntity e
        in Directory('lib/screens').listSync()) {
      if (e is File && e.path.endsWith('.dart')) {
        final String text = e.readAsStringSync();
        final List<String> targets = RegExp(r'=>\s*(?:const\s+)?([A-Z]\w*Screen)\s*\(')
            .allMatches(text)
            .map((Match m) => m.group(1)!)
            .toList();
        expect(targets.toSet().length, targets.length,
            reason: '${e.path}: $targets');
      }
    }
  });
}
