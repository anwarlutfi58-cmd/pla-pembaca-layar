import 'package:flutter_test/flutter_test.dart';
import 'package:pla_pembaca_layar/models/gesture_theme.dart';

void main() {
  test('gestur bawah-kiri adalah salin, sama dengan layanan Kotlin', () {
    expect(GestureTheme.defaultMapping['swipe_down_left'],
        GestureTheme.copyText);
  });
  test('fungsi salin bisa dipasang ke gestur apa pun', () {
    expect(GestureTheme.assignableFunctions, contains(GestureTheme.copyText));
    expect(GestureTheme.assignableFunctions, contains(GestureTheme.rateUp));
    expect(GestureTheme.assignableFunctions, contains(GestureTheme.volumeDown));
    expect(GestureTheme.assignableFunctions, contains(GestureTheme.pauseResume));
  });
  test('tidak ada fungsi hantu asisten suara', () {
    expect(GestureTheme.functionLabels.values,
        isNot(contains('Asisten suara')));
    expect(GestureTheme.defaultMapping.values,
        isNot(contains('voice_assistant')));
  });
}
