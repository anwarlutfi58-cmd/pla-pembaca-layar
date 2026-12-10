import 'dart:convert';

/// Tema gerakan kustom: peta dari kunci gerakan ke id fungsi.
///
/// Kunci gerakan memakai nama yang stabil; layanan native memetakan
/// id gerakan Android ke kunci yang sama. Fungsi hanya yang memang
/// ada di aplikasi ini — jangan tambahkan fungsi plugin pihak ketiga
/// (misalnya dikte AI atau penerjemah) yang tidak ada.
class GestureTheme {
  /// Id fungsi yang bisa ditetapkan pada gerakan.
  static const String navPrev = 'nav_prev';
  static const String navNext = 'nav_next';
  static const String itemPrev = 'item_prev';
  static const String itemNext = 'item_next';
  static const String cycleControlPrev = 'cycle_control_prev';
  static const String cycleControlNext = 'cycle_control_next';
  static const String scrollDown = 'scroll_down';
  static const String scrollUp = 'scroll_up';
  static const String click = 'click';
  static const String clear = 'clear';
  static const String mainMenu = 'main_menu';
  static const String clipboardMenu = 'clipboard_menu';
  static const String notifications = 'notifications';
  static const String dictate = 'dictate';
  static const String readChat = 'read_chat';
  static const String readScreen = 'read_screen';
  static const String extraMenu = 'extra_menu';
  static const String actionMenu = 'action_menu';
  static const String copyText = 'copy_text';
  static const String copyScreen = 'copy_screen';
  static const String rateUp = 'rate_up';
  static const String rateDown = 'rate_down';
  static const String volumeUp = 'volume_up';
  static const String volumeDown = 'volume_down';
  static const String pauseResume = 'pause_resume';
  static const String goHome = 'go_home';
  static const String goRecents = 'go_recents';
  static const String goTop = 'go_top';
  static const String goBottom = 'go_bottom';
  static const String none = 'none';

  /// Label tiap fungsi, seperti yang tampil di editor.
  static const Map<String, String> functionLabels = <String, String>{
    navPrev: 'Gerak atas (kontrol baca aktif)',
    navNext: 'Gerak bawah (kontrol baca aktif)',
    itemPrev: 'Elemen sebelumnya',
    itemNext: 'Elemen berikutnya',
    cycleControlPrev: 'Kontrol baca sebelumnya',
    cycleControlNext: 'Kontrol baca berikutnya',
    scrollDown: 'Gulir ke bawah',
    scrollUp: 'Gulir ke atas',
    click: '[Klik]',
    clear: 'Bersihkan',
    mainMenu: 'Menu utama',
    clipboardMenu: 'Menu papan klip',
    notifications: 'Buka panel pemberitahuan',
    dictate: 'Dikte suara',
    readChat: 'Membaca pesan obrolan otomatis',
    readScreen: 'Baca seluruh layar',
    extraMenu: 'Menu tambahan',
    actionMenu: 'Menu aksi',
    copyText: 'Salin',
    copyScreen: 'Salin layar',
    rateUp: 'Cepat',
    rateDown: 'Lambat',
    volumeUp: 'Keras',
    volumeDown: 'Pelan',
    pauseResume: 'Jeda',
    goHome: 'Beranda',
    goRecents: 'Aplikasi terakhir',
    goTop: 'Pindah ke paling atas layar',
    goBottom: 'Pindah ke paling bawah layar',
    none: 'Tidak ada perintah',
  };

  /// Fungsi yang bisa dipilih di editor, sesuai urutan yang masuk akal.
  static const List<String> assignableFunctions = <String>[
    navPrev,
    navNext,
    itemPrev,
    itemNext,
    cycleControlPrev,
    cycleControlNext,
    scrollDown,
    scrollUp,
    click,
    clear,
    mainMenu,
    clipboardMenu,
    notifications,
    dictate,
    readChat,
    readScreen,
    extraMenu,
    actionMenu,
    copyText,
    copyScreen,
    rateUp,
    rateDown,
    volumeUp,
    volumeDown,
    pauseResume,
    goHome,
    goRecents,
    goTop,
    goBottom,
    none,
  ];

  /// Nama gerakan yang bisa diubah, sesuai urutan contoh Jieshuo.
  static const List<String> gestureKeys = <String>[
    'swipe_up',
    'swipe_down',
    'swipe_left',
    'swipe_right',
    'swipe_left_right',
    'swipe_right_left',
    'swipe_up_down',
    'swipe_down_up',
    'swipe_left_up',
    'swipe_left_down',
    'swipe_right_up',
    'swipe_right_down',
    'swipe_up_left',
    'swipe_up_right',
    'swipe_down_left',
    'swipe_down_right',
    'double_tap',
  ];

  static const Map<String, String> gestureLabels = <String, String>{
    'swipe_up': 'Usap ke atas',
    'swipe_down': 'Usap ke bawah',
    'swipe_left': 'Usap ke kiri',
    'swipe_right': 'Usap ke kanan',
    'swipe_left_right': 'Usap ke kiri lalu ke kanan',
    'swipe_right_left': 'Usap ke kanan lalu ke kiri',
    'swipe_up_down': 'Usap ke atas lalu ke bawah',
    'swipe_down_up': 'Usap ke bawah lalu ke atas',
    'swipe_left_up': 'Usap ke kiri lalu ke atas',
    'swipe_left_down': 'Usap ke kiri lalu ke bawah',
    'swipe_right_up': 'Usap ke kanan lalu ke atas',
    'swipe_right_down': 'Usap ke kanan lalu ke bawah',
    'swipe_up_left': 'Usap ke atas lalu ke kiri',
    'swipe_up_right': 'Usap ke atas lalu ke kanan',
    'swipe_down_left': 'Usap ke bawah lalu ke kiri',
    'swipe_down_right': 'Usap ke bawah lalu ke kanan',
    'double_tap': 'Ketuk dua kali',
  };

  /// Pemetaan bawaan (tema "Bawaan"): mengikuti contoh editor Jieshuo,
  /// dengan penyesuaian jujur — fungsi yang tidak ada di aplikasi ini
  /// diganti fungsi yang memang ada (misalnya Dikte AI diganti
  /// "Baca seluruh layar", penerjemah diganti "Membaca pesan obrolan
  /// otomatis").
  static const Map<String, String> defaultMapping = <String, String>{
    'swipe_up': navPrev,
    'swipe_down': navNext,
    'swipe_left': itemPrev,
    'swipe_right': itemNext,
    'swipe_left_right': scrollDown,
    'swipe_right_left': scrollUp,
    'swipe_up_down': clear,
    'swipe_down_up': click,
    'swipe_left_up': dictate,
    'swipe_left_down': readChat,
    'swipe_right_up': readScreen,
    'swipe_right_down': notifications,
    'swipe_up_left': extraMenu,
    'swipe_up_right': actionMenu,
    'swipe_down_left': clipboardMenu,
    'swipe_down_right': mainMenu,
    'double_tap': click,
  };

  /// Gerakan "berhenti sejenak" (usap lalu tahan): tidak dideteksi
  /// sistem Android, jadi fungsinya tetap dan tidak bisa diubah.
  static const Map<String, String> holdGestures = <String, String>{
    'hold_up': none,
    'hold_down': none,
    'hold_left_right': 'standar',
    'hold_combo': 'standar',
  };

  static const Map<String, String> holdGestureLabels = <String, String>{
    'hold_up': 'Usap ke atas dan berhenti sejenak',
    'hold_down': 'Usap ke bawah dan berhenti sejenak',
    'hold_left_right': 'Usap ke kiri/kanan dan berhenti sejenak',
    'hold_combo': 'Kombinasi dua arah dan berhenti sejenak',
  };

  /// Baca tema dari JSON; bila kosong atau rusak, kembalikan tema bawaan.
  static Map<String, String> fromJson(String jsonText) {
    if (jsonText.isEmpty) {
      return Map<String, String>.from(defaultMapping);
    }
    try {
      final Map<String, dynamic> raw =
          jsonDecode(jsonText) as Map<String, dynamic>;
      final Map<String, String> out =
          Map<String, String>.from(defaultMapping);
      for (final MapEntry<String, dynamic> entry in raw.entries) {
        final String key = entry.key;
        final String value = entry.value.toString();
        if (defaultMapping.containsKey(key) &&
            functionLabels.containsKey(value)) {
          out[key] = value;
        }
      }
      return out;
    } catch (_) {
      return Map<String, String>.from(defaultMapping);
    }
  }

  static String toJson(Map<String, String> mapping) =>
      jsonEncode(mapping);

  /// Teks tema untuk dibagikan (disalin ke papan klip).
  static String toShareText(Map<String, String> mapping) {
    final StringBuffer buffer = StringBuffer()
      ..writeln('Tema gerakan PLA Pembaca Layar (kustom)');
    for (final String key in gestureKeys) {
      final String gesture = gestureLabels[key] ?? key;
      final String function =
          functionLabels[mapping[key] ?? none] ?? 'Tidak ada perintah';
      buffer.writeln('$gesture = $function');
    }
    return buffer.toString();
  }
}
