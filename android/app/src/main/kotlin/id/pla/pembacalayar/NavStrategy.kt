package id.pla.pembacalayar

/** Strategi gerak usap kanan/kiri untuk tiap jenis navigasi.
 * Murni, bisa diuji unit. Inilah satu-satunya penentu jalur
 * pindah: elemen, satuan teks, elemen sejenis, atau terjemahan.
 *
 * Perbaikan bug uji HP: dulu moveByCurrentNavType tidak memuat
 * Kalimat (6) dan Baris (7) pada cabang satuan teks sehingga
 * keduanya jatuh ke pindah elemen, D-pad/panel/tombol eksternal
 * memanggil moveByUnit langsung dengan granularity turunan
 * (semua jenis non-teks menjadi Kata), dan jenis aktif selalu
 * ditimpa jenis pertama yang dicentang di loadPrefs dan saat
 * jendela berubah. */
object NavStrategy {
    const val NAV_DEFAULT = 0
    const val NAV_CHARACTER = 1
    const val NAV_WORD = 2
    const val NAV_PARAGRAPH = 3
    const val NAV_COPY = 4
    const val NAV_TRANSLATE = 5
    const val NAV_SENTENCE = 6
    const val NAV_LINE = 7
    const val NAV_HEADING = 8
    const val NAV_LINK = 9
    const val NAV_BUTTON = 10
    const val NAV_LIST = 11
    const val NAV_CONTROL = 12

    const val ACTION_ELEMENT = 0
    const val ACTION_TEXT_UNIT = 1
    const val ACTION_SAME_KIND = 2
    const val ACTION_TRANSLATED = 3

    data class Plan(val action: Int, val unit: Int, val kind: String?)

    /** Satuan teks untuk jenis ini (dipakai hanya bila aksinya
     * ACTION_TEXT_UNIT; jenis lain mengembalikan Kata sebagai
     * nilai netral yang tidak dipakai jalur pindah). */
    fun unitFor(navType: Int): Int = when (navType) {
        NAV_CHARACTER -> TextUnits.CHARACTER
        NAV_WORD -> TextUnits.WORD
        NAV_SENTENCE -> TextUnits.SENTENCE
        NAV_LINE -> TextUnits.LINE
        NAV_PARAGRAPH -> TextUnits.PARAGRAPH
        else -> TextUnits.WORD
    }

    fun planFor(navType: Int): Plan = when (navType) {
        NAV_CHARACTER -> Plan(ACTION_TEXT_UNIT, TextUnits.CHARACTER, null)
        NAV_WORD -> Plan(ACTION_TEXT_UNIT, TextUnits.WORD, null)
        NAV_SENTENCE -> Plan(ACTION_TEXT_UNIT, TextUnits.SENTENCE, null)
        NAV_LINE -> Plan(ACTION_TEXT_UNIT, TextUnits.LINE, null)
        NAV_PARAGRAPH -> Plan(ACTION_TEXT_UNIT, TextUnits.PARAGRAPH, null)
        NAV_TRANSLATE -> Plan(ACTION_TRANSLATED, TextUnits.WORD, null)
        NAV_HEADING -> Plan(ACTION_SAME_KIND, TextUnits.WORD, ElementKinds.HEADING)
        NAV_LINK -> Plan(ACTION_SAME_KIND, TextUnits.WORD, ElementKinds.LINK)
        NAV_BUTTON -> Plan(ACTION_SAME_KIND, TextUnits.WORD, ElementKinds.BUTTON)
        NAV_LIST -> Plan(ACTION_SAME_KIND, TextUnits.WORD, ElementKinds.LIST)
        NAV_CONTROL -> Plan(ACTION_SAME_KIND, TextUnits.WORD, ElementKinds.CONTROL)
        else -> Plan(ACTION_ELEMENT, TextUnits.WORD, null)
    }

    /** Jenis aktif efektif: pilihan tersimpan pengguna menang
     * selama masih dicentang; bila belum pernah memilih (-1)
     * atau pilihannya dicabut centangnya, barulah jenis pertama
     * yang dicentang dipakai. Set kosong -> Default. */
    fun resolveActive(savedActive: Int, checked: Set<Int>): Int {
        if (checked.isEmpty()) return NAV_DEFAULT
        if (savedActive in checked) return savedActive
        return checked.sorted().first()
    }

    /** Mode baca di Pengaturan konten (0 Huruf, 1 Kata, 2 Kalimat,
     * 3 Baris, 4 Paragraf) -> jenis navigasi yang diaktifkan. */
    fun navTypeForGranularity(granularity: Int): Int = when (granularity) {
        0 -> NAV_CHARACTER
        1 -> NAV_WORD
        2 -> NAV_SENTENCE
        3 -> NAV_LINE
        else -> NAV_PARAGRAPH
    }
}
