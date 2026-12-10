import 'package:flutter_test/flutter_test.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';

void main() {
  test('nama 16 kontrol bersama persis dan berurutan', () {
    final names = ReaderSettings.readingControlIds
        .map(ReaderSettings.navTypeLabel)
        .toList();
    expect(names, <String>[
      'Default',
      'Karakter',
      'Kata',
      'Kalimat',
      'Baris',
      'Paragraf',
      'Halaman',
      'Judul',
      'Tautan',
      'Tombol',
      'Daftar',
      'Kontrol',
      'Kecepatan',
      'Volume',
      'Salin',
      'Terjemahan',
    ]);
  });

  test('centang bawaan kedua set tepat lima', () {
    const expected = <int>{0, 1, 2, 7, 3};
    expect(ReaderSettings.readingControlDefaultChecked.length, 5);
    expect(
      ReaderSettings.readingControlDefaultChecked,
      containsAll(expected),
    );
    final defaults = ReaderSettings();
    expect(defaults.pageNavTypes.length, 5);
    expect(defaults.pageNavTypes, containsAll(expected));
    expect(defaults.viewNavTypes.length, 5);
    expect(defaults.viewNavTypes, containsAll(expected));
  });

  test('salin dan terjemahan terdaftar tetapi tidak tercentang bawaan', () {
    expect(ReaderSettings.readingControlIds, containsAll(<int>[4, 5]));
    expect(
      ReaderSettings.readingControlDefaultChecked,
      isNot(contains(4)),
    );
    expect(
      ReaderSettings.readingControlDefaultChecked,
      isNot(contains(5)),
    );
  });

  test('set halaman memuat 4 khusus web tidak tercentang bawaan', () {
    expect(
      ReaderSettings.pageControlIds,
      containsAll(<int>[16, 17, 18, 19]),
    );
    for (final id in ReaderSettings.pageOnlyControlIds) {
      expect(ReaderSettings.readingControlDefaultChecked, isNot(contains(id)));
      expect(ReaderSettings.viewNavTypeIds, isNot(contains(id)));
    }
  });

  test('tidak ada nama kontrol terlarang', () {
    final allNames = <String>[
      ...ReaderSettings.pageNavTypeLabels,
      ...ReaderSettings.viewNavTypeLabels,
    ];
    expect(allNames.any((n) => n.contains('Tanda Baca')), isFalse);
  });

  test('kedua set independen secara bawaan sama-sama lima', () {
    final s = ReaderSettings();
    s.pageNavTypes = <int>{...s.pageNavTypes, 16};
    expect(s.viewNavTypes, isNot(contains(16)));
  });
}
