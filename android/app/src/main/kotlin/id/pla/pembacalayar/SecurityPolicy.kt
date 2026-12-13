package id.pla.pembacalayar

/**
 * Kebijakan keamanan ronde 6 (lihat SECURITY.md).
 *
 * Logika murni supaya bisa dibuktikan uji unit di komputer:
 * - kunci preferensi peka tidak pernah ikut ekspor/impor berkas
 *   cadangan manual;
 * - endpoint model AI yang diatur pengguna wajib HTTPS supaya
 *   kunci API tidak terkirim sebagai teks polos.
 */
object SecurityPolicy {

    /**
     * Kunci SharedPreferences yang isinya peka: kunci API model AI
     * dan riwayat isi layar/papan klip/notifikasi. Kunci-kunci ini
     * tidak ditulis ke berkas ekspor cadangan dan tidak diterima
     * dari berkas impor, supaya berkas cadangan yang dibagikan
     * pengguna tidak membocorkannya.
     */
    val SENSITIVE_PREF_KEYS: Set<String> = setOf(
        "ai_api_key",
        "clip_history",
        "f3_speech_history",
        "f3_notif_history",
    )

    fun isSensitivePrefKey(key: String): Boolean =
        key in SENSITIVE_PREF_KEYS

    /**
     * Endpoint model AI hanya boleh HTTPS. Mengembalikan pesan
     * kesalahan Bahasa Indonesia, atau null bila endpoint boleh
     * dipakai.
     */
    fun aiEndpointError(endpoint: String): String? {
        val e = endpoint.trim()
        if (e.isEmpty()) {
            return "Endpoint dan model harus diisi dulu."
        }
        val lower = e.lowercase()
        if (lower.startsWith("http://")) {
            return "Endpoint harus memakai https, bukan http, " +
                "supaya kunci API tidak terkirim terbuka."
        }
        if (!lower.startsWith("https://")) {
            return "Endpoint harus diawali https://."
        }
        val host = e.substring("https://".length)
            .substringBefore('/')
            .substringBefore('?')
            .substringBefore('#')
        if (host.isBlank() || host.contains(' ') ||
            !host.contains('.') && host != "localhost"
        ) {
            return "Alamat endpoint tidak lengkap."
        }
        return null
    }
}
