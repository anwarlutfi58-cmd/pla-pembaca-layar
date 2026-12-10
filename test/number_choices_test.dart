import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pla_pembaca_layar/models/number_choices.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';

void main() {
  test('kecepatan: ujung 1 dan 100 memetakan ke internal min/maks', () {
    expect(NumberChoices.rateToInternal(1), closeTo(0.5, 1e-9));
    expect(NumberChoices.rateToInternal(100), closeTo(2.0, 1e-9));
    for (final int n in <int>[1, 25, 50, 75, 100]) {
      expect(NumberChoices.rateToNumber(NumberChoices.rateToInternal(n)), n);
    }
  });

  test('volume TTS: ujung 1 dan 100 memetakan ke internal min/maks', () {
    expect(NumberChoices.volumeToInternal(1), closeTo(0.1, 1e-9));
    expect(NumberChoices.volumeToInternal(100), closeTo(1.0, 1e-9));
    for (final int n in <int>[1, 25, 50, 75, 100]) {
      expect(
        NumberChoices.volumeToNumber(NumberChoices.volumeToInternal(n)),
        n,
      );
    }
  });

  test('nada: daftar 50..150 memetakan ke internal 0,5..1,5', () {
    expect(NumberChoices.pitchToInternal(50), 0.5);
    expect(NumberChoices.pitchToInternal(100), 1.0);
    expect(NumberChoices.pitchToInternal(150), 1.5);
    expect(NumberChoices.pitchNumbers.first, 50);
    expect(NumberChoices.pitchNumbers.last, 150);
    expect(NumberChoices.pitchToNumber(1.0), 100);
  });

  test('volume musik: ujung 1 dan 100', () {
    expect(NumberChoices.musicToInternal(1), 1);
    expect(NumberChoices.musicToInternal(100), 100);
    expect(NumberChoices.hundred.length, 100);
    expect(NumberChoices.hundred.first, 1);
    expect(NumberChoices.hundred.last, 100);
  });

  test('volume TTS dan volume musik independen', () {
    final ReaderSettings s = ReaderSettings();
    final int musicBefore = s.soundThemeVolume;
    s.volume = NumberChoices.volumeToInternal(30);
    expect(s.soundThemeVolume, musicBefore);
    final double ttsBefore = s.volume;
    s.soundThemeVolume = NumberChoices.musicToInternal(80);
    expect(s.volume, ttsBefore);
  });

  test('tidak ada penggeser/chip pilihan menyamping di seluruh lib', () {
    for (final FileSystemEntity e
        in Directory('lib').listSync(recursive: true)) {
      if (e is! File || !e.path.endsWith('.dart')) {
        continue;
      }
      final String text = e.readAsStringSync();
      for (final String bad in <String>[
        'Slider(',
        'ToggleButtons',
        'SegmentedButton',
        'ChoiceChip',
        'FilterChip',
        'Wrap(',
      ]) {
        expect(text.contains(bad), isFalse, reason: '${e.path}: $bad');
      }
    }
  });
}
