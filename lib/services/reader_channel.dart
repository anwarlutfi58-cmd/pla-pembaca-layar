import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';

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

  /// Keadaan layanan: aktif, sedang membaca, bahasa, kecepatan, nada,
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

  /// Daftar mesin TTS yang terpasang di HP ini. Tiap entri berisi
  /// 'package' (nama paket) dan 'label' (nama yang ditampilkan).
  /// Daftar kosong berarti tidak ada mesin TTS yang terdeteksi.
  static Future<List<Map<String, String>>> getTtsEngines() async {
    final List<dynamic>? raw =
        await _channel.invokeMethod<List<dynamic>>('getTtsEngines');
    if (raw == null) {
      return <Map<String, String>>[];
    }
    return raw
        .map((dynamic item) => Map<String, dynamic>.from(item as Map))
        .map((Map<String, dynamic> item) => <String, String>{
              'package': item['package'] as String? ?? '',
              'label': item['label'] as String? ?? '',
            })
        .where((Map<String, String> item) => item['package']!.isNotEmpty)
        .toList();
  }

  /// Pilih mesin TTS utama berdasarkan nama paketnya. Paket kosong
  /// berarti kembali ke mesin bawaan sistem. [label] nama mesin
  /// yang diumumkan dengan suara sesudah mesin baru itu dipakai,
  /// sebagai bukti suaranya memang dari mesin yang dipilih.
  static Future<void> setTtsEngine(String packageName,
      {String? label}) async {
    await _channel.invokeMethod<void>('setTtsEngine',
        <String, dynamic>{'package': packageName, 'label': label});
  }

  /// Pilih mesin teks ke ucapan NOTIFIKASI (kosong = ikut utama).
  static Future<void> setNotificationTtsEngine(String packageName,
      {String? label}) async {
    await _channel.invokeMethod<void>(
        'setNotificationTtsEngine',
        <String, dynamic>{'package': packageName, 'label': label});
  }

  /// Paket mesin notifikasi yang benar-benar aktif di layanan
  /// (kosong = notifikasi memakai mesin utama).
  static Future<String> getActiveNotificationEngine() async {
    try {
      final String? value = await _channel
          .invokeMethod<String>('getActiveNotificationEngine');
      return value ?? '';
    } on PlatformException {
      return '';
    }
  }

  /// Status mesin TTS dari layanan: 'running' (layanan berjalan),
  /// 'active' (paket yang BENAR-BENAR dipakai layanan, kosong =
  /// bawaan sistem), 'requested' (paket tersimpan yang diminta).
  /// Inilah bukti mesin aktual — bukan keadaan centang di UI.
  static Future<Map<String, Object>> getTtsEngineStatus() async {
    final Map<dynamic, dynamic>? raw =
        await _channel.invokeMethod<Map<dynamic, dynamic>>(
      'getTtsEngineStatus',
    );
    if (raw == null) {
      return <String, Object>{
        'running': false,
        'active': '',
        'requested': '',
      };
    }
    return <String, Object>{
      'running': raw['running'] == true,
      'active': raw['active'] as String? ?? '',
      'requested': raw['requested'] as String? ?? '',
    };
  }

  /// Uji apakah satu mesin TTS merespons (dibuat sementara lalu
  /// dimatikan). Mengembalikan false bila mesin tidak merespons
  /// dalam 3 detik, supaya mesin yang rusak bisa ditolak dengan
  /// jujur sebelum disimpan.
  static Future<bool> testTtsEngine(String packageName) async {
    final bool? ok = await _channel.invokeMethod<bool>(
      'testTtsEngine',
      <String, dynamic>{'package': packageName},
    );
    return ok ?? false;
  }

  /// Buka layar Pengaturan TTS sistem.
  static Future<void> openTtsSettings() async {
    await _channel.invokeMethod<void>('openTtsSettings');
  }

  /// Apakah bahasa ini didukung mesin TTS di HP ini. Bila layanan
  /// belum berjalan, jawabannya dihitung dari mesin TTS sistem.
  static Future<bool> isLanguageAvailable(String languageTag) async {
    final bool? ok = await _channel.invokeMethod<bool>(
      'isLanguageAvailable',
      <String, dynamic>{'language': languageTag},
    );
    return ok ?? false;
  }

  static Future<void> setSecondaryLanguage(String language) async {
    await _channel.invokeMethod<void>('setSecondaryLanguage',
        <String, dynamic>{'language': language});
  }

  static Future<void> setSingleTtsEngine(bool enabled) async {
    await _channel.invokeMethod<void>('setSingleTtsEngine',
        <String, dynamic>{'enabled': enabled});
  }

  static Future<void> setDuckAudio(bool enabled) async {
    await _channel.invokeMethod<void>('setDuckAudio',
        <String, dynamic>{'enabled': enabled});
  }

  static Future<void> setAccessibilityVolume(bool enabled) async {
    await _channel.invokeMethod<void>('setAccessibilityVolume',
        <String, dynamic>{'enabled': enabled});
  }

  static Future<void> setProximitySensor(bool enabled) async {
    await _channel.invokeMethod<void>('setProximitySensor',
        <String, dynamic>{'enabled': enabled});
  }

  static Future<void> setTouchToStop(bool enabled) async {
    await _channel.invokeMethod<void>('setTouchToStop',
        <String, dynamic>{'enabled': enabled});
  }

  static Future<void> setEmojiMode(int mode) async {
    await _channel.invokeMethod<void>('setEmojiMode',
        <String, dynamic>{'mode': mode});
  }

  static Future<void> setReadCustomLabels(bool enabled) async {
    await _channel.invokeMethod<void>('setReadCustomLabels',
        <String, dynamic>{'enabled': enabled});
  }

  static Future<void> setReadListItems(bool enabled) async {
    await _channel.invokeMethod<void>('setReadListItems',
        <String, dynamic>{'enabled': enabled});
  }

  static Future<void> setReadHints(bool enabled) async {
    await _channel.invokeMethod<void>('setReadHints',
        <String, dynamic>{'enabled': enabled});
  }

  /// Pratinjau berkas suara IMPOR pengguna untuk satu kejadian.
  static Future<void> previewCustomSound(String event) async {
    await _channel.invokeMethod<void>('previewCustomSound',
        <String, dynamic>{'name': event});
  }

  /// Impor berkas suara dari penyimpanan HP untuk satu kejadian.
  /// Mengembalikan nama berkas yang dipilih, atau null bila batal.
  static Future<String?> importSound(String event) async {
    final String? name = await _channel.invokeMethod<String>(
      'importSound',
      <String, dynamic>{'name': event},
    );
    return name;
  }

  /// Pratinjau satu suara efek menurut id-nya.
  static Future<void> previewSound(String name) async {
    await _channel.invokeMethod<void>('previewSound',
        <String, dynamic>{'name': name});
  }

  /// Bunyikan sekali suara penanda (earcon) untuk menguji.
  static Future<void> testEarcon() async {
    await _channel.invokeMethod<void>('testEarcon');
  }

  /// Mainkan satu suara tema untuk menguji: 'next', 'prev',
  /// 'select', atau 'error'.
  static Future<void> testSound(String kind) async {
    await _channel.invokeMethod<void>('testSound',
        <String, dynamic>{'kind': kind});
  }

  static Future<void> setSoundTheme(String theme) async {
    await _channel.invokeMethod<void>('setSoundTheme',
        <String, dynamic>{'theme': theme});
  }

  static Future<void> setSoundThemeVolume(int volume) async {
    await _channel.invokeMethod<void>('setSoundThemeVolume',
        <String, dynamic>{'volume': volume});
  }

  static Future<void> setVibrationFeedback(bool enabled) async {
    await _channel.invokeMethod<void>('setVibrationFeedback',
        <String, dynamic>{'enabled': enabled});
  }

  static Future<void> setVibrationIntensity(int level) async {
    await _channel.invokeMethod<void>('setVibrationIntensity',
        <String, dynamic>{'level': level});
  }

  static Future<void> setPageNavType(int type) async {
    await _channel.invokeMethod<void>('setPageNavType',
        <String, dynamic>{'type': type});
  }

  /// Kirim set jenis navigasi halaman (string "0,1,2,3") ke layanan.
  static Future<void> setPageNavTypes(Set<int> types) async {
    await _channel.invokeMethod<void>('setPageNavTypes',
        <String, dynamic>{'types': ReaderSettings.navTypeSetString(types)});
  }

  static Future<void> setViewNavType(int type) async {
    await _channel.invokeMethod<void>('setViewNavType',
        <String, dynamic>{'type': type});
  }

  /// Kirim set jenis navigasi tampilan (string "0,1,2,3,4") ke layanan.
  static Future<void> setViewNavTypes(Set<int> types) async {
    await _channel.invokeMethod<void>('setViewNavTypes',
        <String, dynamic>{'types': ReaderSettings.navTypeSetString(types)});
  }

  /// Paket mesin TTS yang BENAR-BENAR dipakai layanan saat ini.
  static Future<String> getActiveTtsEngine() async {
    try {
      final String? value =
          await _channel.invokeMethod<String>('getActiveTtsEngine');
      return value ?? '';
    } on PlatformException {
      return '';
    }
  }

  static Future<void> setKeepNavType(bool enabled) async {
    await _channel.invokeMethod<void>('setKeepNavType',
        <String, dynamic>{'enabled': enabled});
  }

  static Future<void> setMultipartGestures(bool enabled) async {
    await _channel.invokeMethod<void>('setMultipartGestures',
        <String, dynamic>{'enabled': enabled});
  }

  static Future<void> setScrollAnnounce(bool enabled) async {
    await _channel.invokeMethod<void>('setScrollAnnounce',
        <String, dynamic>{'enabled': enabled});
  }

  static Future<void> setAutoReadChat(bool enabled) async {
    await _channel.invokeMethod<void>('setAutoReadChat',
        <String, dynamic>{'enabled': enabled});
  }

  /// Kirim tema gerakan kustom (JSON) ke layanan. JSON kosong berarti
  /// kembali ke tema bawaan.
  static Future<void> setGestureTheme(String jsonText) async {
    await _channel.invokeMethod<void>('setGestureTheme',
        <String, dynamic>{'theme': jsonText});
  }

  /// Kirim satu pengaturan ke layanan native secara umum (kunci +
  /// nilai). Dipakai untuk pengaturan baru supaya tidak perlu satu
  /// metode channel per pengaturan. Nilai boleh bool, int, atau String.
  static Future<void> setPref(String key, Object value) async {
    await _channel.invokeMethod<void>('setPref',
        <String, dynamic>{'key': key, 'value': value});
  }

  /// Perintah panel panah (D-pad) di layar: 'up', 'down', 'left',
  /// 'right', 'ok'.
  static Future<void> dpad(String direction) async {
    await _channel.invokeMethod<void>('dpad',
        <String, dynamic>{'direction': direction});
  }

  /// Minta izin mikrofon (untuk Dikte suara). Mengembalikan true bila
  /// diizinkan.
  static Future<bool> ensureMicrophonePermission() async {
    final bool? ok = await _channel.invokeMethod<bool>(
      'ensureMicrophonePermission',
    );
    return ok ?? false;
  }

  // ------------------------------------------------------------------
  // Terjemahan lokal di perangkat (ML Kit Translate, on-device).
  // ------------------------------------------------------------------

  /// Daftar bahasa yang didukung terjemahan. Tiap entri berisi 'code'
  /// (misalnya 'id') dan 'name' (nama dalam bahasa Indonesia).
  static Future<List<Map<String, String>>> getTranslationLanguages() async {
    final List<dynamic>? raw = await _channel.invokeMethod<List<dynamic>>(
      'getTranslationLanguages',
    );
    if (raw == null) {
      return <Map<String, String>>[];
    }
    final List<Map<String, String>> out = <Map<String, String>>[];
    for (final dynamic item in raw) {
      if (item is Map) {
        final String code = item['code']?.toString() ?? '';
        final String name = item['name']?.toString() ?? '';
        if (code.isNotEmpty) {
          out.add(<String, String>{'code': code, 'name': name});
        }
      }
    }
    return out;
  }

  /// Status unduhan model tiap bahasa: 'downloaded', 'downloading',
  /// atau 'not_downloaded'.
  static Future<Map<String, String>> getTranslationModelStatus(
    List<String> codes,
  ) async {
    final Map<dynamic, dynamic>? raw =
        await _channel.invokeMethod<Map<dynamic, dynamic>>(
      'getTranslationModelStatus',
      <String, dynamic>{'codes': codes},
    );
    if (raw == null) {
      return <String, String>{};
    }
    return raw.map(
      (dynamic key, dynamic value) =>
          MapEntry(key.toString(), value.toString()),
    );
  }

  /// Unduh model bahasa. Mengembalikan true bila unduhan selesai.
  static Future<bool> downloadTranslationModel(String code) async {
    final bool? ok = await _channel.invokeMethod<bool>(
      'downloadTranslationModel',
      <String, dynamic>{'code': code},
    );
    return ok ?? false;
  }

  /// Hapus model bahasa yang sudah diunduh.
  static Future<bool> deleteTranslationModel(String code) async {
    final bool? ok = await _channel.invokeMethod<bool>(
      'deleteTranslationModel',
      <String, dynamic>{'code': code},
    );
    return ok ?? false;
  }

  /// Terjemahkan teks. Model bahasa sumber dan tujuan harus sudah
  /// diunduh dulu; bila belum, metode ini mengunduhnya dulu lalu
  /// menerjemahkan. Mengembalikan teks terjemahan, atau null bila gagal.
  static Future<String?> translateText(
    String text,
    String sourceCode,
    String targetCode,
  ) async {
    final String? out = await _channel.invokeMethod<String>(
      'translateText',
      <String, dynamic>{
        'text': text,
        'source': sourceCode,
        'target': targetCode,
      },
    );
    return out;
  }
  static Future<List<String>> getClipHistory() async {
    final List<dynamic>? r =
        await _channel.invokeMethod<List<dynamic>>('getClipHistory');
    return (r ?? <dynamic>[]).map((e) => e.toString()).toList();
  }

  static Future<void> deleteClipItem(int index) =>
      _channel.invokeMethod<void>('deleteClipItem', {'index': index});

  static Future<void> clearClipHistory() =>
      _channel.invokeMethod<void>('clearClipHistory');

  static Future<bool> copyClipItem(int index) async =>
      await _channel.invokeMethod<bool>('copyClipItem', {'index': index}) ??
      false;

  static Future<void> clearCustomSounds() =>
      _channel.invokeMethod<void>('clearCustomSounds');

  static Future<void> setOverlay(bool enabled) =>
      _channel.invokeMethod<void>('setOverlay', {'enabled': enabled});

  static Future<void> startVoiceAssistant() =>
      _channel.invokeMethod<void>('startVoiceAssistant');

  static Future<String?> ocrPickImage() =>
      _channel.invokeMethod<String>('ocrPickImage');

  static Future<String> aiTest({
    required String endpoint,
    required String apiKey,
    required String model,
    required String prompt,
  }) async =>
      await _channel.invokeMethod<String>('aiTest', {
        'endpoint': endpoint,
        'apiKey': apiKey,
        'model': model,
        'prompt': prompt,
      }) ??
      '';

  static Future<bool> scheduleTask(String text, int atMillis) async =>
      await _channel.invokeMethod<bool>('scheduleTask', {
        'text': text,
        'at': atMillis,
      }) ??
      false;

  static Future<List<Map<String, dynamic>>> listTasks() async {
    final List<dynamic>? r =
        await _channel.invokeMethod<List<dynamic>>('listTasks');
    return (r ?? <dynamic>[])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  static Future<void> cancelTask(int id) =>
      _channel.invokeMethod<void>('cancelTask', {'id': id});

  static Future<bool> backupExport() async =>
      await _channel.invokeMethod<bool>('backupExport') ?? false;

  static Future<bool> backupImport() async =>
      await _channel.invokeMethod<bool>('backupImport') ?? false;
}
