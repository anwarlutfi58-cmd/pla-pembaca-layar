/// Katalog fungsi menu gestur L (cermin MenuL.kt).
/// Konfigurasi tiap menu disimpan sebagai array JSON id fungsi
/// di SharedPreferences kunci lmenu_global/lmenu_action/
/// lmenu_extra/lmenu_clipboard dan dikirim ke sisi Kotlin.
class MenuL {
  static const Map<String, String> functions = <String, String>{
    'activate': 'Aktifkan',
    'copy_text': 'Salin teks elemen',
    'copy_screen': 'Salin layar',
    'read_text': 'Baca teks elemen',
    'spell': 'Baca huruf per huruf',
    'read_screen': 'Baca seluruh layar',
    'read_clock': 'Baca jam dan baterai',
    'scroll_down': 'Gulir ke bawah',
    'scroll_up': 'Gulir ke atas',
    'back': 'Kembali',
    'home': 'Beranda',
    'recents': 'Aplikasi terakhir',
    'notifications': 'Notifikasi',
    'settings_sound': 'Pengaturan suara',
    'settings_app': 'Pengaturan aplikasi',
    'stop_reading': 'Berhenti membaca',
    'start_reading': 'Mulai membaca',
    'rate_up': 'Cepat naik',
    'rate_down': 'Cepat turun',
    'volume_up': 'Volume naik',
    'volume_down': 'Volume turun',
    'pause_resume': 'Jeda lanjut',
    'dictate': 'Dikte',
    'translate': 'Terjemah fokus',
    'ocr': 'OCR gambar',
    'go_top': 'Paling atas',
    'go_bottom': 'Paling bawah',
    'paste': 'Tempel',
    'cut': 'Potong',
    'delete_top': 'Hapus salinan teratas',
    'delete_all': 'Hapus semua salinan',
    'spell_word': 'Eja kata fokus',
    'bookmark_set': 'Tandai posisi baca',
    'bookmark_resume': 'Lanjut posisi baca',
    'find_screen': 'Cari di layar',
    'repeat_notif': 'Baca ulang notifikasi',
    'history_search': 'Cari di riwayat ucapan',
  };

  static const Map<String, List<String>> defaults = <String, List<String>>{
    'global': <String>[
      'settings_sound', 'settings_app', 'read_screen', 'read_clock',
      'scroll_down', 'scroll_up', 'back', 'home', 'stop_reading',
    ],
    'action': <String>['activate', 'copy_text', 'read_text', 'spell'],
    'extra': <String>['read_clock', 'read_screen'],
    'clipboard': <String>[
      'paste', 'delete_top', 'delete_all', 'copy_screen', 'read_text',
    ],
  };

  /// Fungsi yang boleh ditetapkan per jenis menu.
  static const Map<String, List<String>> assignable =
      <String, List<String>>{
    'global': <String>[
      'settings_sound', 'settings_app', 'read_screen', 'read_clock',
      'scroll_down', 'scroll_up', 'back', 'home', 'recents',
      'notifications', 'stop_reading', 'start_reading', 'rate_up',
      'rate_down', 'volume_up', 'volume_down', 'pause_resume',
      'dictate', 'translate', 'ocr', 'go_top', 'go_bottom',
      'copy_screen', 'spell_word', 'bookmark_set', 'bookmark_resume',
      'find_screen', 'repeat_notif', 'history_search',
    ],
    'action': <String>[
      'activate', 'copy_text', 'read_text', 'spell', 'copy_screen',
      'cut', 'translate', 'read_clock', 'dictate', 'ocr',
      'spell_word', 'bookmark_set', 'bookmark_resume', 'find_screen',
    ],
    'extra': <String>[
      'read_clock', 'read_screen', 'copy_screen', 'back', 'home',
      'notifications', 'rate_up', 'rate_down', 'volume_up',
      'volume_down', 'pause_resume', 'dictate', 'translate', 'ocr',
      'stop_reading', 'start_reading', 'go_top', 'go_bottom',
      'spell_word', 'bookmark_set', 'bookmark_resume', 'find_screen',
      'repeat_notif', 'history_search',
    ],
    'clipboard': <String>[
      'paste', 'cut', 'delete_top', 'delete_all', 'copy_screen',
      'read_text',
    ],
  };

  static String prefKey(String kind) => 'lmenu_$kind';
}
