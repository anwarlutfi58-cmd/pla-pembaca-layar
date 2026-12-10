package id.pla.pembacalayar

/** Penyusun menu gestur L dari konfigurasi pengguna (murni).
 * Konfigurasi tersimpan di SharedPreferences kunci "lmenu_global",
 * "lmenu_action", "lmenu_extra", "lmenu_clipboard" sebagai array
 * JSON id fungsi, misalnya ["read_screen","back"]. Menu lisan
 * dibangun dari konfigurasi itu: urutan dan tampil/sembunyi
 * dihormati; konfigurasi kosong/rusak memakai bawaan ronde 1. */
object MenuL {
    /** Semua fungsi yang bisa ditetapkan ke menu L: id -> label. */
    val functions: Map<String, String> = linkedMapOf(
        "activate" to "Aktifkan",
        "copy_text" to "Salin teks elemen",
        "copy_screen" to "Salin layar",
        "read_text" to "Baca teks elemen",
        "spell" to "Baca huruf per huruf",
        "read_screen" to "Baca seluruh layar",
        "read_clock" to "Baca jam dan baterai",
        "scroll_down" to "Gulir ke bawah",
        "scroll_up" to "Gulir ke atas",
        "back" to "Kembali",
        "home" to "Beranda",
        "recents" to "Aplikasi terakhir",
        "notifications" to "Notifikasi",
        "settings_sound" to "Pengaturan suara",
        "settings_app" to "Pengaturan aplikasi",
        "stop_reading" to "Berhenti membaca",
        "start_reading" to "Mulai membaca",
        "rate_up" to "Cepat naik",
        "rate_down" to "Cepat turun",
        "volume_up" to "Volume naik",
        "volume_down" to "Volume turun",
        "pause_resume" to "Jeda lanjut",
        "dictate" to "Dikte",
        "translate" to "Terjemah fokus",
        "ocr" to "OCR gambar",
        "go_top" to "Paling atas",
        "go_bottom" to "Paling bawah",
        "paste" to "Tempel",
        "cut" to "Potong",
        "delete_top" to "Hapus salinan teratas",
        "delete_all" to "Hapus semua salinan",
        "spell_word" to "Eja kata fokus",
        "bookmark_set" to "Tandai posisi baca",
        "bookmark_resume" to "Lanjut posisi baca",
        "find_screen" to "Cari di layar",
        "repeat_notif" to "Baca ulang notifikasi",
        "history_search" to "Cari di riwayat ucapan",
        "cycle_control_prev" to "Kontrol baca sebelumnya",
        "cycle_control_next" to "Kontrol baca berikutnya",
    )

    val defaults: Map<String, List<String>> = mapOf(
        "global" to listOf(
            "settings_sound", "settings_app", "read_screen",
            "read_clock", "scroll_down", "scroll_up", "back", "home",
            "stop_reading",
        ),
        "action" to listOf(
            "activate", "copy_text", "read_text", "spell",
        ),
        "extra" to listOf("read_clock", "read_screen"),
        "clipboard" to listOf(
            "paste", "delete_top", "delete_all", "copy_screen",
            "read_text",
        ),
    )

    fun prefKey(kind: String): String = "lmenu_" + kind

    /** Serialisasi konfigurasi (daftar id) ke array JSON sederhana. */
    fun serialize(ids: List<String>): String {
        val kept = ids.filter { functions.containsKey(it) }.distinct()
        return kept.joinToString(",", "[", "]") { "\"" + it + "\"" }
    }

    /** Baca konfigurasi; kosong/tidak sah -> bawaan jenis itu. */
    fun parse(kind: String, raw: String?): List<String> {
        if (raw.isNullOrBlank()) {
            return defaults[kind] ?: emptyList()
        }
        val ids = Regex("\"([a-z_]+)\"").findAll(raw)
            .map { it.groupValues[1] }
            .filter { functions.containsKey(it) }
            .distinct()
            .toList()
        return if (ids.isEmpty()) {
            defaults[kind] ?: emptyList()
        } else {
            ids
        }
    }

    /** Daftar label menu lisan untuk satu jenis menu L. */
    fun buildLabels(kind: String, raw: String?): List<String> =
        parse(kind, raw).mapNotNull { functions[it] }

    /** Id fungsi untuk satu label (untuk menjalankan pilihan). */
    fun idForLabel(label: String): String? =
        functions.entries.firstOrNull { it.value == label }?.key
}
