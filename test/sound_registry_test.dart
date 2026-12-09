import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pla_pembaca_layar/models/sound_registry.dart';

void main() {
  test('suara lebih dari 20 dan unik', () {
    expect(SoundRegistry.sounds.length, greaterThan(20));
    expect(SoundRegistry.ids.toSet().length, SoundRegistry.ids.length);
  });
  test('setiap suara punya berkas rekaman dan catatan sumber', () {
    for (final String id in SoundRegistry.ids) {
      final File f = File('android/app/src/main/res/raw/snd_$id.ogg');
      expect(f.existsSync(), isTrue, reason: 'berkas hilang: $id');
      expect(f.lengthSync(), greaterThan(1000), reason: 'terlalu kecil: $id');
    }
    final String prov = File('SOUND_SOURCES.md').readAsStringSync();
    for (final String id in SoundRegistry.ids) {
      expect(prov, contains('- $id:'), reason: 'sumber belum dicatat: $id');
    }
  });
}
