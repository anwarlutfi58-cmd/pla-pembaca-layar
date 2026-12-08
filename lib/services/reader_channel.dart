import 'package:flutter/services.dart';

/// Jembatan Dart ke layanan native.
///
/// Saluran `pla_pembaca_layar` dilayani di Android oleh `MainActivity`
/// yang meneruskan panggilan ke [PlaScreenReaderService]. Semua metode
/// mengembalikan nilai atau gagal dengan [PlatformException] bila
/// layanan belum berjalan — pemanggil harus menanganinya.
class ReaderChannel {
  static const MethodChannel _channel = MethodChannel('pla_pembaca_layar');

  /// Apakah layanan aksesibilitas PLA Pembaca Layar sedang aktif.
  static Future<bool> isServiceEnabled() async {
    final bool? enabled = await _channel.invokeMethod<bool>(
      'isServiceEnabled',
    );
    return enabled ?? false;
  }

  /// Membuka layar Pengaturan > Aksesibilitas supaya pengguna bisa
  /// mengaktifkan layanan PLA Pembaca Layar.
  static Future<void> openAccessibilitySettings() async {
    await _channel.invokeMethod<void>('openAccessibilitySettings');
  }

  /// Apakah pengecualian optimasi baterai sudah diberikan, supaya
  /// sistem tidak mematikan layanan di latar belakang.
  static Future<bool> isBatteryExemptionGranted() async {
    final bool? granted = await _channel.invokeMethod<bool>(
      'isBatteryExemptionGranted',
    );
    return granted ?? false;
  }

  /// Minta pengecualian optimasi baterai lewat dialog sistem.
  static Future<void> requestBatteryExemption() async {
    await _channel.invokeMethod<void>('requestBatteryExemption');
  }

  /// Mulai membacakan layar (layanan harus sudah diaktifkan).
  static Future<bool> startReading() async {
    final bool? ok = await _channel.invokeMethod<bool>('startReading');
    return ok ?? false;
  }

  /// Berhenti membacakan layar (layanan tetap terpasang).
  static Future<void> stopReading() async {
    await _channel.invokeMethod<void>('stopReading');
  }

  /// Status layanan: aktif, sedang membaca, bahasa, kecepatan, nada,
  /// dan status perlindungan (notifikasi latar depan, pengecualian
  /// baterai).
  static Future<Map<String, dynamic>> getStatus() async {
    final Map<dynamic, dynamic>? status =
        await _channel.invokeMethod<Map<dynamic, dynamic>>('getStatus');
    if (status == null) {
      return <String, dynamic>{};
    }
    return Map<String, dynamic>.from(status);
  }

  /// Bacakan satu teks sekarang (memotong ucapan yang sedang berjalan).
  static Future<void> speak(String text) async {
    await _channel.invokeMethod<void>('speak', <String, dynamic>{
      'text': text,
    });
  }

  /// Hentikan ucapan yang sedang berjalan.
  static Future<void> stopSpeaking() async {
    await _channel.invokeMethod<void>('stopSpeaking');
  }

  /// Bacakan seluruh teks di jendela yang sedang aktif.
  static Future<void> readCurrentScreen() async {
    await _channel.invokeMethod<void>('readCurrentScreen');
  }

  /// Bacakan jam dan baterai saat ini.
  static Future<void> readStatus() async {
    await _channel.invokeMethod<void>('readStatus');
  }

  /// Perintah kembali (tombol kembali sistem) lewat layanan.
  static Future<void> goBack() async {
    await _channel.invokeMethod<void>('goBack');
  }

  /// Perintah ke Beranda lewat layanan.
  static Future<void> goHome() async {
    await _channel.invokeMethod<void>('goHome');
  }

  static Future<void> setRate(double rate) async {
    await _channel.invokeMethod<void>('setRate', <String, dynamic>{
      'rate': rate,
    });
  }

  static Future<void> setPitch(double pitch) async {
    await _channel.invokeMethod<void>('setPitch', <String, dynamic>{
      'pitch': pitch,
    });
  }

  static Future<void> setVolume(double volume) async {
    await _channel.invokeMethod<void>('setVolume', <String, dynamic>{
      'volume': volume,
    });
  }

  static Future<void> setLanguage(String language) async {
    await _channel.invokeMethod<void>('setLanguage', <String, dynamic>{
      'language': language,
    });
  }

  static Future<void> setGranularity(int granularity) async {
    await _channel.invokeMethod<void>('setGranularity', <String, dynamic>{
      'granularity': granularity,
    });
  }

  static Future<void> setVerbosity(int verbosity) async {
    await _channel.invokeMethod<void>('setVerbosity', <String, dynamic>{
      'verbosity': verbosity,
    });
  }

  static Future<void> setEarcons(bool enabled) async {
    await _channel.invokeMethod<void>('setEarcons', <String, dynamic>{
      'enabled': enabled,
    });
  }

  static Future<void> setInvertGestures(bool enabled) async {
    await _channel.invokeMethod<void>('setInvertGestures',
        <String, dynamic>{'enabled': enabled});
  }

  static Future<void> setAutoReadNotifications(bool enabled) async {
    await _channel.invokeMethod<void>('setAutoReadNotifications',
        <String, dynamic>{'enabled': enabled});
  }

  static Future<void> setNotificationVoice(bool enabled) async {
    await _channel.invokeMethod<void>('setNotificationVoice',
        <String, dynamic>{'enabled': enabled});
  }
}
