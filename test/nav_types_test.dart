import 'package:flutter_test/flutter_test.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';

void main() {
  test('satuan baca lengkap: huruf kata kalimat baris paragraf', () {
    expect(ReaderSettings.granularityLabels,
        <String>['Huruf', 'Kata', 'Kalimat', 'Baris', 'Paragraf']);
  });
  test('jenis navigasi elemen ada', () {
    expect(ReaderSettings.navTypeLabel(6), 'Kalimat');
    expect(ReaderSettings.navTypeLabel(7), 'Baris');
    expect(ReaderSettings.navTypeLabel(8), 'Judul');
    expect(ReaderSettings.navTypeLabel(9), 'Tautan');
    expect(ReaderSettings.navTypeLabel(10), 'Tombol');
    expect(ReaderSettings.navTypeLabel(11), 'Daftar');
    expect(ReaderSettings.navTypeLabel(12), 'Kontrol');
    expect(ReaderSettings.pageNavTypeIds, containsAll(<int>[6, 7, 8, 9, 10, 11, 12]));
  });
}
