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
  static const String _keyTtsEngine = 'tts_engine';
  static const String _keyNotificationTtsEngine =
      'notification_tts_engine';
  static const String _keySecondaryLanguage = 'secondary_language';
  static const String _keySingleTtsEngine = 'single_tts_engine';
  static const String _keyDuckAudio = 'duck_audio';
  static const String _keyAccessibilityVolume = 'accessibility_volume';
  static const String _keyProximitySensor = 'proximity_sensor';
  static const String _keyTouchToStop = 'touch_to_stop';
  static const String _keyEmojiMode = 'emoji_mode';
  static const String _keyReadCustomLabels = 'read_custom_labels';
  static const String _keyReadListItems = 'read_list_items';
  static const String _keySoundTheme = 'sound_theme';
  static const String _keySoundThemeVolume = 'sound_theme_volume';
  static const String _keyVibrationFeedback = 'vibration_feedback';
  static const String _keyVibrationIntensity = 'vibration_intensity';
  static const String _keyPageNavType = 'page_nav_type';
  static const String _keyViewNavType = 'view_nav_type';
  // Kunci baru: jenis navigasi MULTI-PILIH seperti CSR (set,
  // disimpan sebagai string "0,1,2,3"). Kunci int lama dipakai
  // hanya sekali untuk migrasi.
  static const String _keyPageNavTypes = 'page_nav_types';
  static const String _keyViewNavTypes = 'view_nav_types';
  static const String _keyKeepNavType = 'keep_nav_type';
  static const String _keyActiveNavType = 'active_nav_type';
  static const String _keyMultipartGestures = 'multipart_gestures';
  static const String _keyScrollAnnounce = 'scroll_announce';
  static const String _keyAutoReadChat = 'auto_read_chat';
  static const String _keyGestureTheme = 'gesture_theme';
  static const String _keyExploreMoreFocus = 'explore_more_focus';
  static const String _keySpeedMode = 'speed_mode';
  static const String _keyLoopNavigation = 'loop_navigation';
  static const String _keyEmptyPromptBeforeLoop = 'empty_prompt_before_loop';
  static const String _keyNewWebNavigation = 'new_web_navigation';
  static const String _keyAutoScrollPage = 'auto_scroll_page';
  static const String _keyAutoWindowSwitch = 'auto_window_switch';
  static const String _keyObjectExploreMode = 'object_explore_mode';
  static const String _keyListItemNavigation = 'list_item_navigation';
  static const String _keySingleTapActivate = 'single_tap_activate';
  static const String _keyLiftToActivate = 'lift_to_activate';
  static const String _keyLiftWaitSound = 'lift_wait_sound';
  static const String _keyDirectTouch = 'direct_touch';
  static const String _keyExploreLiftActivate = 'explore_lift_activate';
  static const String _keyLongPressActionMenu = 'long_press_action_menu';
  static const String _keyShowUnavailableActions =
      'show_unavailable_actions';
  static const String _keyLongPressDelay = 'long_press_delay';
  static const String _keyLiftToActivateMenuOption =
      'lift_to_activate_menu_option';
  static const String _keyLiftToActivateNavButton =
      'lift_to_activate_nav_button';
  static const String _keyVolumeShortcut = 'volume_shortcut';
  static const String _keyShowVolumePanel = 'show_volume_panel';
  static const String _keyVolumeDuringLongText = 'volume_during_long_text';
  static const String _keyVolumeUpShort = 'volume_up_short';
  static const String _keyVolumeDownShort = 'volume_down_short';
  static const String _keyVolumeBothPause = 'volume_both_pause';
  static const String _keyHeadsetButton = 'headset_button';
  static const String _keyArrowKeysToMove = 'arrow_keys_to_move';
  static const String _keyAnnounceFocusedControl =
      'announce_focused_control';
  static const String _keyReadPageElementTypes = 'read_page_element_types';
  static const String _keyGuessUnlabeledLabel = 'guess_unlabeled_label';
  static const String _keyReadUnlabeledIndex = 'read_unlabeled_index';
  static const String _keyReadEditHint = 'read_edit_hint';
  static const String _keyReadStatusFirst = 'read_status_first';
  static const String _keyAnnounceChangedContent =
      'announce_changed_content';
  static const String _keyAutoReadScreen = 'auto_read_screen';
  static const String _keyAnnounceWindowTitle = 'announce_window_title';
  static const String _keyAnnounceCaller = 'announce_caller';
  static const String _keySpeechPauseMs = 'speech_pause_ms';
  static const String _keySoundMove = 'sound_move';
  static const String _keySoundSelect = 'sound_select';
  static const String _keySoundError = 'sound_error';
  static const String _keyDictionary = 'dictionary';
  static const String _keyFilterWords = 'filter_words';
  static const String _keyFocusContentMode = 'focus_content_mode';
  static const String _keyVibrationPatternMove = 'vib_pattern_move';
  static const String _keyVibrationPatternActivate = 'vib_pattern_activate';
  static const String _keyVibrationPatternBack = 'vib_pattern_back';
  static const String _keyVibrationPatternError = 'vib_pattern_error';
  static const String _keyVibrationPatternNotification =
      'vib_pattern_notification';

  /// Mode baca: 0 huruf, 1 kata, 2 kalimat, 3 baris, 4 paragraf.
  static const List<String> granularityLabels = <String>[
    'Huruf',
    'Kata',
    'Kalimat',
    'Baris',
    'Paragraf',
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

  /// Paket mesin TTS utama yang dipilih. Kosong berarti mesin bawaan
  /// sistem (yang dipilih di Pengaturan TTS sistem).
  String ttsEngine;

  /// Mesin teks ke ucapan khusus notifikasi (paket, kosong =
  /// ikut mesin utama).
  String notificationTtsEngine;

  /// Bahasa TTS sekunder, dipakai untuk suara notifikasi bila suara
  /// notifikasi berbeda dihidupkan dan mesin TTS tunggal dimatikan.
  String secondaryLanguage;

  /// Bila hidup, semua konten memakai TTS utama. Bila mati, notifikasi
  /// boleh memakai bahasa dan suara sekunder.
  bool singleTtsEngine;

  /// Kecilkan audio lain saat berbicara (audio ducking).
  bool duckAudio;

  /// Pakai volume aksesibilitas untuk suara, bukan volume media.
  bool accessibilityVolume;

  /// Berhenti membaca ketika sensor kedekatan disentuh.
  bool proximitySensor;

  /// Sentuh layar untuk menghentikan ucapan yang sedang berjalan.
  bool touchToStop;

  /// Mode pembacaan emoji: 0 = baca apa adanya, 1 = ganti dengan kata
  /// "emoji", 2 = lewati emoji.
  int emojiMode;

  /// Baca label buatan (contentDescription) sebagai label elemen.
  /// Bila mati, label elemen diambil dari teksnya dulu.
  bool readCustomLabels;

  /// Bacakan penanda "item daftar" untuk elemen di dalam daftar.
  bool readListItems;

  /// Tema suara umpan balik: "Gamelan" (bawaan) atau "Standar".
  String soundTheme;

  /// Volume tema suara, 0 sampai 100 (bawaan 60).
  int soundThemeVolume;

  /// Umpan balik getaran saat berpindah elemen atau mengaktifkan.
  bool vibrationFeedback;

  /// Intensitas getaran: 0 = Kecil, 1 = Sedang, 2 = Besar.
  int vibrationIntensity;

  /// Set kontrol baca HALAMAN (multi-pilih seperti CSR): dipakai
  /// saat konten yang dibaca adalah halaman WEB (WebView/browser).
  /// Independen dari set tampilan.
  Set<int> pageNavTypes;

  /// Set kontrol baca TAMPILAN (multi-pilih): dipakai untuk
  /// aplikasi/UI biasa. Independen dari set halaman.
  Set<int> viewNavTypes;

  /// Tetap pada jenis navigasi saat jendela berubah.
  bool keepNavTypeOnWindowChange;

  /// Jenis navigasi AKTIF pilihan pengguna (id 0-12, -1 = belum
  /// memilih). Inilah yang dipakai usap kanan/kiri di layanan;
  /// memilih mode di aplikasi mengisi nilai ini dan layanan
  /// membacanya lewat kunci active_nav_type.
  int activeNavType;

  /// Gerakan multi-bagian (dua arah, misalnya geser bawah lalu kanan)
  /// dihidupkan.
  bool multipartGestures;

  /// Bacakan arah saat menggulir ("Digulir ke bawah.").
  bool scrollAnnounce;

  /// Bacakan pesan obrolan otomatis dari aplikasi pesan.
  bool autoReadChat;

  /// Tema gerakan kustom sebagai JSON (peta kunci gerakan ke id
  /// fungsi). Kosong berarti memakai tema bawaan.
  String gestureThemeJson;

  // --- Pengaturan lanjutan (layar "Pengaturan lanjutan") ---
  /// Jelajahi lebih banyak fokus: sertakan juga elemen yang hanya bisa
  /// difokuskan, bukan hanya yang punya teks atau bisa diklik.
  bool exploreMoreFocus;
  /// Mode kecepatan: bangun ulang daftar elemen lebih sering.
  bool speedMode;
  /// Navigasi loop: dari elemen terakhir kembali ke pertama.
  bool loopNavigation;
  /// Tambahkan jeda hening sebelum loop kembali ke awal.
  bool emptyPromptBeforeLoop;
  /// Penjelajahan web baru: kumpulkan elemen halaman web lebih dalam.
  bool newWebNavigation;
  /// Gulir halaman otomatis saat mencapai akhir halaman.
  bool autoScrollPage;
  /// Pengalihan jendela otomatis: baca elemen pertama jendela baru.
  bool autoWindowSwitch;
  /// Mode penelusuran object: sebutkan jenis objek yang difokus.
  bool objectExploreMode;
  /// Gunakan item daftar untuk berpindah (hanya antar butir daftar).
  bool listItemNavigation;

  // --- Pengaturan tindakan ketuk ---
  /// Ketuk sekali untuk mengaktifkan item yang difokuskan.
  bool singleTapActivate;
  /// Angkat jari dari suatu elemen untuk mengaktifkan.
  bool liftToActivate;
  /// Putar suara saat waktu tunggu fitur angkat.
  bool liftWaitSound;
  /// Gunakan sentuhan langsung dari perangkat saat mengaktifkan.
  bool directTouch;
  /// Telusuri dan angkat jari untuk mengaktifkan (klik lama).
  bool exploreLiftActivate;
  /// Tampilkan menu tindakan saat ditekan lama.
  bool longPressActionMenu;
  /// Tampilkan tindakan yang tidak tersedia di menu.
  bool showUnavailableActions;
  /// Penundaan sentuh dan tahan: 0 = Cepat, 1 = Medium, 2 = Lambat.
  int longPressDelay;
  /// Angkat jari untuk mengaktifkan opsi menu.
  bool liftToActivateMenuOption;
  /// Angkat jari untuk mengaktifkan tombol navigasi.
  bool liftToActivateNavButton;

  // --- Pengaturan tombol pintasan ---
  /// Gunakan tombol volume sebagai tombol pintasan.
  bool volumeShortcut;
  /// Tampilkan panel volume ketika menyesuaikan volume.
  bool showVolumePanel;
  /// Saat membaca teks panjang, tekan tombol volume:
  /// 0 = Jeda/Lanjutkan, 1 = Berhenti, 2 = Tidak ada.
  int volumeDuringLongText;
  /// Tekan singkat tombol volume atas: 0 = Tambah volume,
  /// 1 = Item sebelumnya, 2 = Tidak ada.
  int volumeUpShort;
  /// Tekan singkat tombol volume bawah: 0 = Kurangi volume,
  /// 1 = Item berikutnya, 2 = Tidak ada.
  int volumeDownShort;
  /// Tekan kedua tombol volume bersamaan: tangguhkan penelusuran.
  bool volumeBothPause;
  /// Gunakan tombol headset untuk mengontrol.
  bool headsetButton;
  /// Gunakan tombol panah (keyboard fisik/Bluetooth dan panel panah
  /// di layar) untuk menggerakkan fokus.
  bool arrowKeysToMove;

  // --- Pengaturan pengucapan label ---
  /// Bacakan fokus kontrol saat ini (jenis elemen yang difokus).
  bool announceFocusedControl;
  /// Baca jenis elemen halaman (semua jenis elemen dibacakan).
  bool readPageElementTypes;
  /// Menebak label item yang tidak berlabel (dari ID-nya).
  bool guessUnlabeledLabel;
  /// Membaca indeks kontrol yang tidak berlabel.
  bool readUnlabeledIndex;
  /// Baca teks prompt dari kotak edit.
  bool readEditHint;
  /// Bacakan status item terlebih dahulu (sebelum label).
  bool readStatusFirst;

  // --- Pengaturan pengucapan konten ---
  /// Umumkan konten yang berubah di layar.
  bool announceChangedContent;
  /// Baca layar otomatis saat jendela baru dibuka.
  bool autoReadScreen;
  /// Umumkan judul jendela saat berpindah jendela.
  bool announceWindowTitle;
  /// Umumkan panggilan masuk (nama penelepon dari notifikasi).
  bool announceCaller;
  /// Kamus pengucapan sebagai JSON (kata -> dibaca sebagai).
  String dictionaryJson;
  /// Kata yang disaring saat dibacakan, sebagai JSON (daftar kata).
  String filterWordsJson;
  /// Mode konten fokus: 0 = Normal, 1 = Hanya teks fokus.
  int focusContentMode;

  /// Jeda antar bagian bacaan panjang, milidetik.
  int speechPauseMs;

  /// Suara efek untuk pindah / pilih / salah (id di SoundRegistry).
  String soundMove;
  String soundSelect;
  String soundError;

  // --- Pola getaran per kejadian: 0 = Halus, 1 = Pendek, 2 = Panjang,
  // 3 = Ganda, 4 = Panjang-Halus. ---
  int vibrationPatternMove;
  int vibrationPatternActivate;
  int vibrationPatternBack;
  int vibrationPatternError;
  int vibrationPatternNotification;

  /// Baca petunjuk penggunaan (sama dengan keluasan bacaan:
  /// hidup = label dan petunjuk, mati = label saja).
  bool get readHints => verbosity == 1;
  set readHints(bool value) {
    verbosity = value ? 1 : 0;
  }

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
    this.ttsEngine = '',
    this.notificationTtsEngine = '',
    this.secondaryLanguage = 'en-US',
    this.singleTtsEngine = true,
    this.duckAudio = false,
    this.accessibilityVolume = false,
    this.proximitySensor = false,
    this.touchToStop = false,
    this.emojiMode = 0,
    this.readCustomLabels = false,
    this.readListItems = false,
    this.soundTheme = 'Gamelan',
    this.soundThemeVolume = 60,
    this.vibrationFeedback = false,
    this.vibrationIntensity = 0,
    this.pageNavTypes = const <int>{0, 1, 2, 7, 3},
    this.viewNavTypes = const <int>{0, 1, 2, 7, 3},
    this.keepNavTypeOnWindowChange = false,
    this.activeNavType = -1,
    this.multipartGestures = true,
    this.scrollAnnounce = true,
    this.autoReadChat = false,
    this.gestureThemeJson = '',
    this.exploreMoreFocus = false,
    this.speedMode = false,
    this.loopNavigation = true,
    this.emptyPromptBeforeLoop = false,
    this.newWebNavigation = true,
    this.autoScrollPage = false,
    this.autoWindowSwitch = false,
    this.objectExploreMode = false,
    this.listItemNavigation = false,
    this.singleTapActivate = false,
    this.liftToActivate = false,
    this.liftWaitSound = false,
    this.directTouch = true,
    this.exploreLiftActivate = true,
    this.longPressActionMenu = true,
    this.showUnavailableActions = true,
    this.longPressDelay = 1,
    this.liftToActivateMenuOption = false,
    this.liftToActivateNavButton = true,
    this.volumeShortcut = true,
    this.showVolumePanel = true,
    this.volumeDuringLongText = 0,
    this.volumeUpShort = 0,
    this.volumeDownShort = 0,
    this.volumeBothPause = false,
    this.headsetButton = false,
    this.arrowKeysToMove = true,
    this.announceFocusedControl = true,
    this.readPageElementTypes = true,
    this.guessUnlabeledLabel = true,
    this.readUnlabeledIndex = false,
    this.readEditHint = false,
    this.readStatusFirst = true,
    this.announceChangedContent = false,
    this.autoReadScreen = false,
    this.announceWindowTitle = true,
    this.announceCaller = false,
    this.dictionaryJson = '',
    this.filterWordsJson = '',
    this.focusContentMode = 0,
    this.speechPauseMs = 0,
    this.soundMove = 'saron',
    this.soundSelect = 'gong',
    this.soundError = 'kendang',
    this.vibrationPatternMove = 0,
    this.vibrationPatternActivate = 1,
    this.vibrationPatternBack = 0,
    this.vibrationPatternError = 2,
    this.vibrationPatternNotification = 3,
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
      ttsEngine: prefs.getString(_keyTtsEngine) ?? '',
      notificationTtsEngine:
          prefs.getString(_keyNotificationTtsEngine) ?? '',
      secondaryLanguage:
          prefs.getString(_keySecondaryLanguage) ?? 'en-US',
      singleTtsEngine: prefs.getBool(_keySingleTtsEngine) ?? true,
      duckAudio: prefs.getBool(_keyDuckAudio) ?? false,
      accessibilityVolume:
          prefs.getBool(_keyAccessibilityVolume) ?? false,
      proximitySensor: prefs.getBool(_keyProximitySensor) ?? false,
      touchToStop: prefs.getBool(_keyTouchToStop) ?? false,
      emojiMode: prefs.getInt(_keyEmojiMode) ?? 0,
      readCustomLabels: prefs.getBool(_keyReadCustomLabels) ?? false,
      readListItems: prefs.getBool(_keyReadListItems) ?? false,
      soundTheme: prefs.getString(_keySoundTheme) ?? 'Gamelan',
      soundThemeVolume: prefs.getInt(_keySoundThemeVolume) ?? 60,
      vibrationFeedback: prefs.getBool(_keyVibrationFeedback) ?? false,
      vibrationIntensity: prefs.getInt(_keyVibrationIntensity) ?? 0,
      pageNavTypes: _readNavTypeSet(
        prefs,
        _keyPageNavTypes,
        _keyPageNavType,
        const <int>{0, 1, 2, 7, 3},
      ),
      viewNavTypes: _readNavTypeSet(
        prefs,
        _keyViewNavTypes,
        _keyViewNavType,
        const <int>{0, 1, 2, 7, 3},
      ),
      keepNavTypeOnWindowChange:
          prefs.getBool(_keyKeepNavType) ?? false,
      activeNavType: prefs.getInt(_keyActiveNavType) ?? -1,
      multipartGestures: prefs.getBool(_keyMultipartGestures) ?? true,
      scrollAnnounce: prefs.getBool(_keyScrollAnnounce) ?? true,
      autoReadChat: prefs.getBool(_keyAutoReadChat) ?? false,
      gestureThemeJson: prefs.getString(_keyGestureTheme) ?? '',
      exploreMoreFocus: prefs.getBool(_keyExploreMoreFocus) ?? false,
      speedMode: prefs.getBool(_keySpeedMode) ?? false,
      loopNavigation: prefs.getBool(_keyLoopNavigation) ?? true,
      emptyPromptBeforeLoop:
          prefs.getBool(_keyEmptyPromptBeforeLoop) ?? false,
      newWebNavigation: prefs.getBool(_keyNewWebNavigation) ?? true,
      autoScrollPage: prefs.getBool(_keyAutoScrollPage) ?? false,
      autoWindowSwitch: prefs.getBool(_keyAutoWindowSwitch) ?? false,
      objectExploreMode: prefs.getBool(_keyObjectExploreMode) ?? false,
      listItemNavigation:
          prefs.getBool(_keyListItemNavigation) ?? false,
      singleTapActivate: prefs.getBool(_keySingleTapActivate) ?? false,
      liftToActivate: prefs.getBool(_keyLiftToActivate) ?? false,
      liftWaitSound: prefs.getBool(_keyLiftWaitSound) ?? false,
      directTouch: prefs.getBool(_keyDirectTouch) ?? true,
      exploreLiftActivate:
          prefs.getBool(_keyExploreLiftActivate) ?? true,
      longPressActionMenu:
          prefs.getBool(_keyLongPressActionMenu) ?? true,
      showUnavailableActions:
          prefs.getBool(_keyShowUnavailableActions) ?? true,
      longPressDelay: prefs.getInt(_keyLongPressDelay) ?? 1,
      liftToActivateMenuOption:
          prefs.getBool(_keyLiftToActivateMenuOption) ?? false,
      liftToActivateNavButton:
          prefs.getBool(_keyLiftToActivateNavButton) ?? true,
      volumeShortcut: prefs.getBool(_keyVolumeShortcut) ?? true,
      showVolumePanel: prefs.getBool(_keyShowVolumePanel) ?? true,
      volumeDuringLongText:
          prefs.getInt(_keyVolumeDuringLongText) ?? 0,
      volumeUpShort: prefs.getInt(_keyVolumeUpShort) ?? 0,
      volumeDownShort: prefs.getInt(_keyVolumeDownShort) ?? 0,
      volumeBothPause: prefs.getBool(_keyVolumeBothPause) ?? false,
      headsetButton: prefs.getBool(_keyHeadsetButton) ?? false,
      arrowKeysToMove: prefs.getBool(_keyArrowKeysToMove) ?? true,
      announceFocusedControl:
          prefs.getBool(_keyAnnounceFocusedControl) ?? true,
      readPageElementTypes:
          prefs.getBool(_keyReadPageElementTypes) ?? true,
      guessUnlabeledLabel:
          prefs.getBool(_keyGuessUnlabeledLabel) ?? true,
      readUnlabeledIndex:
          prefs.getBool(_keyReadUnlabeledIndex) ?? false,
      readEditHint: prefs.getBool(_keyReadEditHint) ?? false,
      readStatusFirst: prefs.getBool(_keyReadStatusFirst) ?? true,
      announceChangedContent:
          prefs.getBool(_keyAnnounceChangedContent) ?? false,
      autoReadScreen: prefs.getBool(_keyAutoReadScreen) ?? false,
      announceWindowTitle:
          prefs.getBool(_keyAnnounceWindowTitle) ?? true,
      announceCaller: prefs.getBool(_keyAnnounceCaller) ?? false,
      dictionaryJson: prefs.getString(_keyDictionary) ?? '',
      filterWordsJson: prefs.getString(_keyFilterWords) ?? '',
      focusContentMode: prefs.getInt(_keyFocusContentMode) ?? 0,
      speechPauseMs: prefs.getInt(_keySpeechPauseMs) ?? 0,
      soundMove: prefs.getString(_keySoundMove) ?? 'saron',
      soundSelect: prefs.getString(_keySoundSelect) ?? 'gong',
      soundError: prefs.getString(_keySoundError) ?? 'kendang',
      vibrationPatternMove:
          prefs.getInt(_keyVibrationPatternMove) ?? 0,
      vibrationPatternActivate:
          prefs.getInt(_keyVibrationPatternActivate) ?? 1,
      vibrationPatternBack:
          prefs.getInt(_keyVibrationPatternBack) ?? 0,
      vibrationPatternError:
          prefs.getInt(_keyVibrationPatternError) ?? 2,
      vibrationPatternNotification:
          prefs.getInt(_keyVibrationPatternNotification) ?? 3,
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
    await prefs.setString(_keyTtsEngine, ttsEngine);
    await prefs.setString(
        _keyNotificationTtsEngine, notificationTtsEngine);
    await prefs.setString(_keySecondaryLanguage, secondaryLanguage);
    await prefs.setBool(_keySingleTtsEngine, singleTtsEngine);
    await prefs.setBool(_keyDuckAudio, duckAudio);
    await prefs.setBool(_keyAccessibilityVolume, accessibilityVolume);
    await prefs.setBool(_keyProximitySensor, proximitySensor);
    await prefs.setBool(_keyTouchToStop, touchToStop);
    await prefs.setInt(_keyEmojiMode, emojiMode);
    await prefs.setBool(_keyReadCustomLabels, readCustomLabels);
    await prefs.setBool(_keyReadListItems, readListItems);
    await prefs.setString(_keySoundTheme, soundTheme);
    await prefs.setInt(_keySoundThemeVolume, soundThemeVolume);
    await prefs.setBool(_keyVibrationFeedback, vibrationFeedback);
    await prefs.setInt(_keyVibrationIntensity, vibrationIntensity);
    await prefs.setString(
        _keyPageNavTypes, _navTypeSetString(pageNavTypes));
    await prefs.setString(
        _keyViewNavTypes, _navTypeSetString(viewNavTypes));
    await prefs.setBool(
        _keyKeepNavType, keepNavTypeOnWindowChange);
    await prefs.setInt(_keyActiveNavType, activeNavType);
    await prefs.setBool(_keyMultipartGestures, multipartGestures);
    await prefs.setBool(_keyScrollAnnounce, scrollAnnounce);
    await prefs.setBool(_keyAutoReadChat, autoReadChat);
    await prefs.setString(_keyGestureTheme, gestureThemeJson);
    await prefs.setBool(_keyExploreMoreFocus, exploreMoreFocus);
    await prefs.setBool(_keySpeedMode, speedMode);
    await prefs.setBool(_keyLoopNavigation, loopNavigation);
    await prefs.setBool(
        _keyEmptyPromptBeforeLoop, emptyPromptBeforeLoop);
    await prefs.setBool(_keyNewWebNavigation, newWebNavigation);
    await prefs.setBool(_keyAutoScrollPage, autoScrollPage);
    await prefs.setBool(_keyAutoWindowSwitch, autoWindowSwitch);
    await prefs.setBool(_keyObjectExploreMode, objectExploreMode);
    await prefs.setBool(_keyListItemNavigation, listItemNavigation);
    await prefs.setBool(_keySingleTapActivate, singleTapActivate);
    await prefs.setBool(_keyLiftToActivate, liftToActivate);
    await prefs.setBool(_keyLiftWaitSound, liftWaitSound);
    await prefs.setBool(_keyDirectTouch, directTouch);
    await prefs.setBool(_keyExploreLiftActivate, exploreLiftActivate);
    await prefs.setBool(_keyLongPressActionMenu, longPressActionMenu);
    await prefs.setBool(
        _keyShowUnavailableActions, showUnavailableActions);
    await prefs.setInt(_keyLongPressDelay, longPressDelay);
    await prefs.setBool(
        _keyLiftToActivateMenuOption, liftToActivateMenuOption);
    await prefs.setBool(
        _keyLiftToActivateNavButton, liftToActivateNavButton);
    await prefs.setBool(_keyVolumeShortcut, volumeShortcut);
    await prefs.setBool(_keyShowVolumePanel, showVolumePanel);
    await prefs.setInt(_keyVolumeDuringLongText, volumeDuringLongText);
    await prefs.setInt(_keyVolumeUpShort, volumeUpShort);
    await prefs.setInt(_keyVolumeDownShort, volumeDownShort);
    await prefs.setBool(_keyVolumeBothPause, volumeBothPause);
    await prefs.setBool(_keyHeadsetButton, headsetButton);
    await prefs.setBool(_keyArrowKeysToMove, arrowKeysToMove);
    await prefs.setBool(
        _keyAnnounceFocusedControl, announceFocusedControl);
    await prefs.setBool(
        _keyReadPageElementTypes, readPageElementTypes);
    await prefs.setBool(_keyGuessUnlabeledLabel, guessUnlabeledLabel);
    await prefs.setBool(_keyReadUnlabeledIndex, readUnlabeledIndex);
    await prefs.setBool(_keyReadEditHint, readEditHint);
    await prefs.setBool(_keyReadStatusFirst, readStatusFirst);
    await prefs.setBool(
        _keyAnnounceChangedContent, announceChangedContent);
    await prefs.setBool(_keyAutoReadScreen, autoReadScreen);
    await prefs.setBool(_keyAnnounceWindowTitle, announceWindowTitle);
    await prefs.setBool(_keyAnnounceCaller, announceCaller);
    await prefs.setString(_keyDictionary, dictionaryJson);
    await prefs.setString(_keyFilterWords, filterWordsJson);
    await prefs.setInt(_keyFocusContentMode, focusContentMode);
    await prefs.setInt(_keySpeechPauseMs, speechPauseMs);
    await prefs.setString(_keySoundMove, soundMove);
    await prefs.setString(_keySoundSelect, soundSelect);
    await prefs.setString(_keySoundError, soundError);
    await prefs.setInt(_keyVibrationPatternMove, vibrationPatternMove);
    await prefs.setInt(
        _keyVibrationPatternActivate, vibrationPatternActivate);
    await prefs.setInt(_keyVibrationPatternBack, vibrationPatternBack);
    await prefs.setInt(_keyVibrationPatternError, vibrationPatternError);
    await prefs.setInt(
        _keyVibrationPatternNotification, vibrationPatternNotification);
  }

  /// Kembalikan semua pengaturan ke nilai bawaan, lalu simpan.
  /// Dipakai dari "Pengaturan lainnya".
  static ReaderSettings defaults() => ReaderSettings();

  /// Kecepatan sebagai persen (100 = normal), seperti yang ditampilkan
  /// di layar TTS ala Jieshuo.
  int get ratePercent => (rate * 100).round();

  /// Nada sebagai persen (100 = normal).
  int get pitchPercent => (pitch * 100).round();

  /// Volume sebagai persen.
  int get volumePercent => (volume * 100).round();

  static const List<String> emojiModeLabels = <String>[
    'Baca emoji apa adanya',
    'Ganti emoji dengan kata "emoji"',
    'Lewati emoji (jangan dibaca)',
  ];

  static const List<String> vibrationIntensityLabels = <String>[
    'Kecil',
    'Sedang',
    'Besar',
  ];

  /// Label ke-16 kontrol baca dalam urutan [readingControlIds].
  /// Daftar yang sama untuk set Halaman dan set Tampilan.
  static const List<String> readingControlLabels = <String>[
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
  ];

  /// Label set Halaman: 16 bersama + Tabel, Formulir, Gambar,
  /// Landmark.
  static const List<String> pageNavTypeLabels = <String>[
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
    'Tabel',
    'Formulir',
    'Gambar',
    'Landmark',
  ];

  static const List<String> viewNavTypeLabels = readingControlLabels;

  /// Mode baca Pengaturan konten (0 Huruf, 1 Kata, 2 Kalimat,
  /// 3 Baris, 4 Paragraf) -> id jenis navigasi yang diaktifkan.
  static int navTypeForGranularity(int g) {
    switch (g) {
      case 0:
        return 1;
      case 1:
        return 2;
      case 2:
        return 6;
      case 3:
        return 7;
      default:
        return 3;
    }
  }

  /// Nama jenis navigasi menurut id-nya (termasuk Terjemahan).
  static String navTypeLabel(int id) {
    switch (id) {
      case 0:
        return 'Default';
      case 1:
        return 'Karakter';
      case 2:
        return 'Kata';
      case 3:
        return 'Paragraf';
      case 4:
        return 'Salin';
      case 5:
        return 'Terjemahan';
      case 6:
        return 'Kalimat';
      case 7:
        return 'Baris';
      case 8:
        return 'Judul';
      case 9:
        return 'Tautan';
      case 10:
        return 'Tombol';
      case 11:
        return 'Daftar';
      case 12:
        return 'Kontrol';
      case 13:
        return 'Halaman';
      case 14:
        return 'Kecepatan';
      case 15:
        return 'Volume';
      case 16:
        return 'Tabel';
      case 17:
        return 'Formulir';
      case 18:
        return 'Gambar';
      case 19:
        return 'Landmark';
      default:
        return 'Default';
    }
  }

  /// Ke-16 kontrol baca Ronde 4 dalam urutan giliran/tampil:
  /// Default, Karakter, Kata, Kalimat, Baris, Paragraf, Halaman,
  /// Judul, Tautan, Tombol, Daftar, Kontrol, Kecepatan, Volume,
  /// Salin, Terjemahan. Salin dan Terjemahan TETAP terdaftar —
  /// hanya tidak tercentang bawaan (pilihan pengguna sendiri).
  static const List<int> readingControlIds = <int>[
    0, 1, 2, 6, 7, 3, 13, 8, 9, 10, 11, 12, 14, 15, 4, 5,
  ];

  /// Centang bawaan kontrol baca: tepat lima — Default, Karakter,
  /// Kata, Baris, Paragraf. Berlaku sama untuk set Halaman dan
  /// set Tampilan.
  static const Set<int> readingControlDefaultChecked = <int>{
    0, 1, 2, 7, 3,
  };

  /// Kontrol khusus web — HANYA di daftar centang set Halaman,
  /// tidak tercentang bawaan: Tabel, Formulir, Gambar, Landmark.
  static const List<int> pageOnlyControlIds = <int>[16, 17, 18, 19];

  /// Daftar lengkap set Halaman: 16 kontrol bersama + 4 khusus web.
  static const List<int> pageControlIds = <int>[
    0, 1, 2, 6, 7, 3, 13, 8, 9, 10, 11, 12, 14, 15, 4, 5,
    16, 17, 18, 19,
  ];

  /// Daftar id jenis yang boleh dicentang untuk halaman.
  static const List<int> pageNavTypeIds = pageControlIds;

  /// Daftar id jenis yang boleh dicentang untuk tampilan.
  static const List<int> viewNavTypeIds = readingControlIds;

  /// Ubah set jenis navigasi menjadi string "0,1,2,3" untuk
  /// disimpan di SharedPreferences (Dart dan Kotlin).
  static String navTypeSetString(Set<int> types) =>
      _navTypeSetString(types);

  /// Baca set jenis navigasi dari prefs. Bila kunci set baru belum
  /// ada, migrasi dari kunci int lama: set berisi jenis lama itu
  /// plus Default.
  static Set<int> _readNavTypeSet(
    SharedPreferences prefs,
    String setKey,
    String intKey,
    Set<int> fallback,
  ) {
    final stored = prefs.getString(setKey);
    if (stored != null) {
      final parsed = stored
          .split(',')
          .map((part) => int.tryParse(part.trim()))
          .whereType<int>()
          .toSet();
      if (parsed.isNotEmpty) {
        return parsed;
      }
    }
    final old = prefs.getInt(intKey);
    if (old != null) {
      return <int>{0, old};
    }
    return fallback;
  }

  static String _navTypeSetString(Set<int> types) {
    final sorted = types.toList()..sort();
    return sorted.join(',');
  }

  /// Nama tema suara yang tersedia di aplikasi ini.
  static const List<String> soundThemes = <String>[
    'Gamelan',
    'Standar',
  ];

  /// Pola getaran: 0 = Halus, 1 = Pendek, 2 = Panjang, 3 = Ganda,
  /// 4 = Panjang-Halus.
  static const List<String> vibrationPatternLabels = <String>[
    'Halus',
    'Pendek',
    'Panjang',
    'Ganda',
    'Panjang-Halus',
  ];

  static const List<String> longPressDelayLabels = <String>[
    'Cepat',
    'Medium',
    'Lambat',
  ];

  static const List<String> volumeDuringLongTextLabels = <String>[
    'Jeda/Lanjutkan ucapan',
    'Berhenti membaca',
    'Tidak ada',
  ];

  static const List<String> volumeUpShortLabels = <String>[
    'Tambah volume',
    'Pindah ke item sebelumnya',
    'Tidak ada',
  ];

  static const List<String> volumeDownShortLabels = <String>[
    'Kurangi volume',
    'Pindah ke item berikutnya',
    'Tidak ada',
  ];

  static const List<String> focusContentModeLabels = <String>[
    'Normal',
    'Hanya teks fokus',
  ];

  /// Kembalikan semua pengaturan ke nilai bawaan, kecuali status
  /// membaca, persetujuan izin, dan mesin TTS yang dipilih.
  void applyDefaults() {
    final ReaderSettings fresh = ReaderSettings.defaults();
    rate = fresh.rate;
    pitch = fresh.pitch;
    volume = fresh.volume;
    language = fresh.language;
    granularity = fresh.granularity;
    verbosity = fresh.verbosity;
    earcons = fresh.earcons;
    invertGestures = fresh.invertGestures;
    autoReadNotifications = fresh.autoReadNotifications;
    notificationVoice = fresh.notificationVoice;
    secondaryLanguage = fresh.secondaryLanguage;
    singleTtsEngine = fresh.singleTtsEngine;
    duckAudio = fresh.duckAudio;
    accessibilityVolume = fresh.accessibilityVolume;
    proximitySensor = fresh.proximitySensor;
    touchToStop = fresh.touchToStop;
    emojiMode = fresh.emojiMode;
    readCustomLabels = fresh.readCustomLabels;
    readListItems = fresh.readListItems;
    soundTheme = fresh.soundTheme;
    soundThemeVolume = fresh.soundThemeVolume;
    vibrationFeedback = fresh.vibrationFeedback;
    vibrationIntensity = fresh.vibrationIntensity;
    pageNavTypes = Set<int>.from(fresh.pageNavTypes);
    viewNavTypes = Set<int>.from(fresh.viewNavTypes);
    keepNavTypeOnWindowChange = fresh.keepNavTypeOnWindowChange;
    activeNavType = fresh.activeNavType;
    multipartGestures = fresh.multipartGestures;
    scrollAnnounce = fresh.scrollAnnounce;
    autoReadChat = fresh.autoReadChat;
    gestureThemeJson = fresh.gestureThemeJson;
    exploreMoreFocus = fresh.exploreMoreFocus;
    speedMode = fresh.speedMode;
    loopNavigation = fresh.loopNavigation;
    emptyPromptBeforeLoop = fresh.emptyPromptBeforeLoop;
    newWebNavigation = fresh.newWebNavigation;
    autoScrollPage = fresh.autoScrollPage;
    autoWindowSwitch = fresh.autoWindowSwitch;
    objectExploreMode = fresh.objectExploreMode;
    listItemNavigation = fresh.listItemNavigation;
    singleTapActivate = fresh.singleTapActivate;
    liftToActivate = fresh.liftToActivate;
    liftWaitSound = fresh.liftWaitSound;
    directTouch = fresh.directTouch;
    exploreLiftActivate = fresh.exploreLiftActivate;
    longPressActionMenu = fresh.longPressActionMenu;
    showUnavailableActions = fresh.showUnavailableActions;
    longPressDelay = fresh.longPressDelay;
    liftToActivateMenuOption = fresh.liftToActivateMenuOption;
    liftToActivateNavButton = fresh.liftToActivateNavButton;
    volumeShortcut = fresh.volumeShortcut;
    showVolumePanel = fresh.showVolumePanel;
    volumeDuringLongText = fresh.volumeDuringLongText;
    volumeUpShort = fresh.volumeUpShort;
    volumeDownShort = fresh.volumeDownShort;
    volumeBothPause = fresh.volumeBothPause;
    headsetButton = fresh.headsetButton;
    arrowKeysToMove = fresh.arrowKeysToMove;
    announceFocusedControl = fresh.announceFocusedControl;
    readPageElementTypes = fresh.readPageElementTypes;
    guessUnlabeledLabel = fresh.guessUnlabeledLabel;
    readUnlabeledIndex = fresh.readUnlabeledIndex;
    readEditHint = fresh.readEditHint;
    readStatusFirst = fresh.readStatusFirst;
    announceChangedContent = fresh.announceChangedContent;
    autoReadScreen = fresh.autoReadScreen;
    announceWindowTitle = fresh.announceWindowTitle;
    announceCaller = fresh.announceCaller;
    dictionaryJson = fresh.dictionaryJson;
    filterWordsJson = fresh.filterWordsJson;
    focusContentMode = fresh.focusContentMode;
    speechPauseMs = fresh.speechPauseMs;
    soundMove = fresh.soundMove;
    soundSelect = fresh.soundSelect;
    soundError = fresh.soundError;
    vibrationPatternMove = fresh.vibrationPatternMove;
    vibrationPatternActivate = fresh.vibrationPatternActivate;
    vibrationPatternBack = fresh.vibrationPatternBack;
    vibrationPatternError = fresh.vibrationPatternError;
    vibrationPatternNotification = fresh.vibrationPatternNotification;
  }

  String get granularityLabel => granularityLabels[granularity.clamp(0, 4)];

  String get verbosityLabel => verbosityLabels[verbosity.clamp(0, 1)];

  String get languageLabel => languageLabels[language] ?? language;
}
