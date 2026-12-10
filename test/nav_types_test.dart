import 'package:flutter_test/flutter_test.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';

void main() {
  test('satuan baca lengkap: huruf kata kalimat baris paragraf', () {
    expect(ReaderSettings.granularityLabels,
        <String>['Huruf', 'Kata', 'Kalimat', 'Baris', 'Paragraf']);
  });
  test('label kontrol baca lengkap 16 bersama + 4 khusus web', () {
    expect(ReaderSettings.navTypeLabel(0), 'Default');
    expect(ReaderSettings.navTypeLabel(1), 'Karakter');
    expect(ReaderSettings.navTypeLabel(2), 'Kata');
    expect(ReaderSettings.navTypeLabel(6), 'Kalimat');
    expect(ReaderSettings.navTypeLabel(7), 'Baris');
    expect(ReaderSettings.navTypeLabel(3), 'Paragraf');
    expect(ReaderSettings.navTypeLabel(13), 'Halaman');
    expect(ReaderSettings.navTypeLabel(8), 'Judul');
    expect(ReaderSettings.navTypeLabel(9), 'Tautan');
    expect(ReaderSettings.navTypeLabel(10), 'Tombol');
    expect(ReaderSettings.navTypeLabel(11), 'Daftar');
    expect(ReaderSettings.navTypeLabel(12), 'Kontrol');
    expect(ReaderSettings.navTypeLabel(14), 'Kecepatan');
    expect(ReaderSettings.navTypeLabel(15), 'Volume');
    expect(ReaderSettings.navTypeLabel(4), 'Salin');
    expect(ReaderSettings.navTypeLabel(5), 'Terjemahan');
    expect(ReaderSettings.navTypeLabel(16), 'Tabel');
    expect(ReaderSettings.navTypeLabel(17), 'Formulir');
    expect(ReaderSettings.navTypeLabel(18), 'Gambar');
    expect(ReaderSettings.navTypeLabel(19), 'Landmark');
  });
  test('daftar set tampilan 16, set halaman 20', () {
    expect(ReaderSettings.viewNavTypeIds.length, 16);
    expect(ReaderSettings.pageNavTypeIds.length, 20);
    expect(
      ReaderSettings.pageNavTypeIds,
      containsAll(<int>[16, 17, 18, 19]),
    );
    expect(
      ReaderSettings.viewNavTypeIds,
      isNot(contains(16)),
    );
  });
}
