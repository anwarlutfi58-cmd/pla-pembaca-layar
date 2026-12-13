import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Uji ronde 6 (keamanan): manifest tidak mundur dari daftar
/// periksa MASVS di SECURITY.md / tools/security_check.py.
void main() {
  final String manifest =
      File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();

  test('backup mati dan aturan ekstraksi terpasang', () {
    expect(manifest.contains('android:allowBackup="false"'), isTrue);
    expect(manifest.contains('android:dataExtractionRules='), isTrue);
    expect(manifest.contains('android:fullBackupContent='), isTrue);
    expect(
      manifest.contains('android:usesCleartextTraffic="true"'),
      isFalse,
    );
    expect(manifest.contains('android:debuggable="true"'), isFalse);
  });

  test('hanya tiga komponen exported yang beralasan', () {
    final List<String> exported = <String>[];
    final RegExp re = RegExp(
      r'android:name="(\.[A-Za-z]+)"\s*\n\s*android:exported="true"',
    );
    for (final RegExpMatch m in re.allMatches(manifest)) {
      exported.add(m.group(1)!);
    }
    expect(
      exported.toSet(),
      <String>{
        '.MainActivity',
        '.PlaScreenReaderService',
        '.PlaBootReceiver',
      },
    );
    expect(
      manifest.contains(
        'android:permission='
        '"android.permission.BIND_ACCESSIBILITY_SERVICE"',
      ),
      isTrue,
    );
  });

  test('izin hanya enam yang beralasan', () {
    final Set<String> perms = RegExp(
      r'<uses-permission android:name="([^"]+)"',
    ).allMatches(manifest).map((RegExpMatch m) => m.group(1)!).toSet();
    expect(perms, <String>{
      'android.permission.RECEIVE_BOOT_COMPLETED',
      'android.permission.FOREGROUND_SERVICE',
      'android.permission.FOREGROUND_SERVICE_SPECIAL_USE',
      'android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS',
      'android.permission.INTERNET',
      'android.permission.RECORD_AUDIO',
    });
  });

  test('aturan backup mengecualikan sharedpref', () {
    for (final String rel in <String>[
      'android/app/src/main/res/xml/data_extraction_rules.xml',
      'android/app/src/main/res/xml/backup_rules.xml',
    ]) {
      final String xml = File(rel).readAsStringSync();
      expect(xml.contains('domain="sharedpref"'), isTrue, reason: rel);
    }
  });
}
