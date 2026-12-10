import 'package:flutter_test/flutter_test.dart';
import 'package:pla_pembaca_layar/models/gesture_theme.dart';

void main() {
  test('gestur bawah-kiri adalah papan klip, sama dengan Kotlin', () {
    expect(GestureTheme.defaultMapping['swipe_down_left'],
        GestureTheme.clipboardMenu);
    expect(GestureTheme.defaultMapping['swipe_down_right'],
        GestureTheme.mainMenu);
  });
  test('fungsi salin bisa dipasang ke gestur apa pun', () {
    expect(GestureTheme.assignableFunctions, contains(GestureTheme.copyText));
    expect(GestureTheme.assignableFunctions, contains(GestureTheme.rateUp));
    expect(GestureTheme.assignableFunctions, contains(GestureTheme.volumeDown));
    expect(GestureTheme.assignableFunctions, contains(GestureTheme.pauseResume));
  });
  test('ronde 5 lapisan 1: kanan next, kiri prev di tema Dart', () {
    expect(GestureTheme.defaultMapping['swipe_right'],
        GestureTheme.itemNext);
    expect(GestureTheme.defaultMapping['swipe_left'],
        GestureTheme.itemPrev);
    expect(GestureTheme.defaultMapping['swipe_down'],
        GestureTheme.navNext);
    expect(GestureTheme.defaultMapping['swipe_up'],
        GestureTheme.navPrev);
  });
  test('tidak ada fungsi hantu asisten suara', () {
    expect(GestureTheme.functionLabels.values,
        isNot(contains('Asisten suara')));
    expect(GestureTheme.defaultMapping.values,
        isNot(contains('voice_assistant')));
  });
}
