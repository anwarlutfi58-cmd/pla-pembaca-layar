import 'package:shared_preferences/shared_preferences.dart';

/// Pengaturan PLA Pembaca Layar.
///
/// Disimpan di SharedPreferences supaya tetap tersimpan sesudah aplikasi
/// ditutup, dan disinkronkan ke layanan native lewat MethodChannel
/// (lihat [ReaderChannel]) agar kecepatan/nada/bahasa TTS yang dipakai
/// layanan sama dengan yang dipilih di layar Pengaturan.
class ReaderSettings {
  static const String _keyRate = 'rate';
  static const String _keyPitch = 'pitch';
  static const String _keyVolume = 'volume';
  static const String _keyLanguage = 'language';
  static const String _keyGranularity = 'granularity';
  static const String _keyVerbosity = 'verbosity';
  static const String _keyEarcons = 'earcons';
  static const String _keyReadingEnabled = 'reading_enabled';
  static const String _keyInvertGestures = 'invert_gestures';
  static const String _keyAutoReadNotifications = 'auto_read_notifications';
  static const String _keyNotificationVoice = 'notification_voice';
  static const String _keyDisclosureAccepted = 'disclosure_accepted';

  /// Mode baca: 0 = huruf, 1 = kata, 2 = baris.
  static const List<String> granularityLabels = <String>[
    'Huruf',
    'Kata',
    'Baris',
  ];

  /// Keluasan bacaan: 0 = label saja, 1 = label + petunjuk.
  static const List<String> verbosityLabels = <String>[
    'Label saja',
    'Label dan petunjuk',
  ];

  static const List<String> languages = <String>[
    'id-ID',
    'en-US',
  ];

  static const Map<String, String> languageLabels = <String, String>{
    'id-ID': 'Bahasa Indonesia',
    'en-US': 'Bahasa Inggris',
  };

  double rate;
  double pitch;
  double volume;
  String language;
  int granularity;
  int verbosity;
  bool earcons;
  bool readingEnabled;

  /// Balik gerakan: bila hidup, geser kanan/kiri = elemen berikut/
  /// sebelumnya dan geser atas/bawah = ganti mode baca (gaya TalkBack).
  /// Bila mati (bawaan), dipakai skema gerakan CSR: geser bawah =
  /// elemen berikut, geser atas = elemen sebelumnya.
  bool invertGestures;

  /// Bacakan notifikasi yang masuk secara otomatis.
  bool autoReadNotifications;

  /// Bacakan notifikasi dengan suara berbeda (nada lebih tinggi),
  /// supaya notifikasi tidak tercampur dengan bacaan layar utama,
  /// seperti TTS per skenario di CSR.
  bool notificationVoice;

  /// Pengguna sudah membaca dan menyetujui layar "Izin & Kenapa
  /// Diperlukan" (pengungkapan jelas / prominent disclosure) saat
  /// pertama kali membuka aplikasi. Layanan tidak boleh diaktifkan
  /// sebelum ini disetujui.
  bool disclosureAccepted;

  ReaderSettings({
    this.rate = 1.0,
    this.pitch = 1.0,
    this.volume = 1.0,
    this.language = 'id-ID',
    this.granularity = 1,
    this.verbosity = 1,
    this.earcons = true,
    this.readingEnabled = false,
    this.invertGestures = false,
    this.autoReadNotifications = true,
    this.notificationVoice = true,
    this.disclosureAccepted = false,
  });

  static Future<ReaderSettings> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return ReaderSettings(
      rate: prefs.getDouble(_keyRate) ?? 1.0,
      pitch: prefs.getDouble(_keyPitch) ?? 1.0,
      volume: prefs.getDouble(_keyVolume) ?? 1.0,
      language: prefs.getString(_keyLanguage) ?? 'id-ID',
      granularity: prefs.getInt(_keyGranularity) ?? 1,
      verbosity: prefs.getInt(_keyVerbosity) ?? 1,
      earcons: prefs.getBool(_keyEarcons) ?? true,
      readingEnabled: prefs.getBool(_keyReadingEnabled) ?? false,
      invertGestures: prefs.getBool(_keyInvertGestures) ?? false,
      autoReadNotifications:
          prefs.getBool(_keyAutoReadNotifications) ?? true,
      notificationVoice: prefs.getBool(_keyNotificationVoice) ?? true,
      disclosureAccepted: prefs.getBool(_keyDisclosureAccepted) ?? false,
    );
  }

  Future<void> save() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyRate, rate);
    await prefs.setDouble(_keyPitch, pitch);
    await prefs.setDouble(_keyVolume, volume);
    await prefs.setString(_keyLanguage, language);
    await prefs.setInt(_keyGranularity, granularity);
    await prefs.setInt(_keyVerbosity, verbosity);
    await prefs.setBool(_keyEarcons, earcons);
    await prefs.setBool(_keyReadingEnabled, readingEnabled);
    await prefs.setBool(_keyInvertGestures, invertGestures);
    await prefs.setBool(_keyAutoReadNotifications, autoReadNotifications);
    await prefs.setBool(_keyNotificationVoice, notificationVoice);
    await prefs.setBool(_keyDisclosureAccepted, disclosureAccepted);
  }

  String get granularityLabel => granularityLabels[granularity.clamp(0, 2)];

  String get verbosityLabel => verbosityLabels[verbosity.clamp(0, 1)];

  String get languageLabel => languageLabels[language] ?? language;
}
