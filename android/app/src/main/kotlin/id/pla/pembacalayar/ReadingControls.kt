package id.pla.pembacalayar

/** Daftar KONTROL BACA Ronde 4 (model TalkBack/CSR). Murni.
 *
 * Ada 16 kontrol dengan nama persis, dalam urutan giliran ini:
 * Default, Karakter, Kata, Kalimat, Baris, Paragraf, Halaman,
 * Judul, Tautan, Tombol, Daftar, Kontrol, Kecepatan, Volume,
 * Salin, Terjemahan.
 *
 * Yang tercentang secara BAWAAN tepat lima: Default, Karakter,
 * Kata, Baris, Paragraf. Semua kontrol lain — termasuk Salin dan
 * Terjemahan — tetap TERDAFTAR sebagai pilihan, hanya tidak
 * tercentang bawaan; pengguna sendiri yang memilih mencentangnya
 * (koreksi Lutfi 10 Des 2026: jangan dikeluarkan dari daftar).
 *
 * Siklus kontrol hanya melewati kontrol yang tercentang. */
object ReadingControls {
    // Id stabil (sama dengan id jenis navigasi lama untuk kontrol
    // yang sudah ada, supaya preferensi lama tetap terbaca).
    const val DEFAULT = NavStrategy.NAV_DEFAULT
    const val CHARACTER = NavStrategy.NAV_CHARACTER
    const val WORD = NavStrategy.NAV_WORD
    const val SENTENCE = NavStrategy.NAV_SENTENCE
    const val LINE = NavStrategy.NAV_LINE
    const val PARAGRAPH = NavStrategy.NAV_PARAGRAPH
    const val PAGE = NavStrategy.NAV_PAGE
    const val HEADING = NavStrategy.NAV_HEADING
    const val LINK = NavStrategy.NAV_LINK
    const val BUTTON = NavStrategy.NAV_BUTTON
    const val LIST = NavStrategy.NAV_LIST
    const val CONTROL = NavStrategy.NAV_CONTROL
    const val SPEED = NavStrategy.NAV_SPEED
    const val VOLUME = NavStrategy.NAV_VOLUME
    const val COPY = NavStrategy.NAV_COPY
    const val TRANSLATE = NavStrategy.NAV_TRANSLATE
    // Kontrol khusus web — hanya terdaftar di set HALAMAN.
    const val TABLE = NavStrategy.NAV_TABLE
    const val FORM = NavStrategy.NAV_FORM
    const val IMAGE = NavStrategy.NAV_IMAGE
    const val LANDMARK = NavStrategy.NAV_LANDMARK

    /** Ke-16 kontrol dalam urutan giliran/tampil. */
    val ALL: List<Int> = listOf(
        DEFAULT, CHARACTER, WORD, SENTENCE, LINE, PARAGRAPH, PAGE,
        HEADING, LINK, BUTTON, LIST, CONTROL, SPEED, VOLUME,
        COPY, TRANSLATE,
    )

    /** Nama persis tiap kontrol (dipakai pengumuman dan pengaturan). */
    val NAMES: Map<Int, String> = linkedMapOf(
        DEFAULT to "Default",
        CHARACTER to "Karakter",
        WORD to "Kata",
        SENTENCE to "Kalimat",
        LINE to "Baris",
        PARAGRAPH to "Paragraf",
        PAGE to "Halaman",
        HEADING to "Judul",
        LINK to "Tautan",
        BUTTON to "Tombol",
        LIST to "Daftar",
        CONTROL to "Kontrol",
        SPEED to "Kecepatan",
        VOLUME to "Volume",
        COPY to "Salin",
        TRANSLATE to "Terjemahan",
        TABLE to "Tabel",
        FORM to "Formulir",
        IMAGE to "Gambar",
        LANDMARK to "Landmark",
    )

    /** Kontrol khusus web (hanya di daftar centang set Halaman,
     * TIDAK tercentang bawaan — pengguna yang memilih). */
    val WEB_ONLY: List<Int> = listOf(TABLE, FORM, IMAGE, LANDMARK)

    /** Daftar lengkap set HALAMAN: 16 kontrol bersama + 4 khusus web. */
    val PAGE_ALL: List<Int> = ALL + WEB_ONLY

    /** Centang bawaan: tepat lima kontrol ini. */
    val DEFAULT_CHECKED: Set<Int> = setOf(
        DEFAULT, CHARACTER, WORD, LINE, PARAGRAPH,
    )

    fun nameFor(id: Int): String = NAMES[id] ?: "Default"

    /** Kontrol bersama (set Tampilan) — 16 kontrol. */
    fun isControl(id: Int): Boolean = id in ALL

    /** Kontrol apa pun yang dikenal, termasuk khusus web. */
    fun isKnownControl(id: Int): Boolean = id in PAGE_ALL

    /** Kontrol yang ikut giliran: yang tercentang, dalam urutan
     * daftar konteksnya ([ALL] untuk tampilan, [PAGE_ALL] untuk
     * halaman web). */
    fun cycleList(checked: Set<Int>, pageContext: Boolean = false): List<Int> =
        (if (pageContext) PAGE_ALL else ALL).filter { it in checked }

    /** Langkah siklus berikutnya/sebelumnya dari [current] di antara
     * yang tercentang saja. Set centang kosong -> Default. Bila
     * [current] tidak tercentang, mulai dari ujung sesuai arah. */
    fun cycle(
        current: Int,
        checked: Set<Int>,
        delta: Int,
        pageContext: Boolean = false,
    ): Int {
        val list = cycleList(checked, pageContext)
        if (list.isEmpty()) return DEFAULT
        val idx = list.indexOf(current)
        if (idx < 0) {
            return if (delta >= 0) list.first() else list.last()
        }
        return list[(idx + delta).mod(list.size)]
    }

    /** Saring set tersimpan ke kontrol yang sah; hasil kosong
     * (mis. data rusak) diganti centang bawaan. */
    fun sanitizeChecked(saved: Set<Int>, pageContext: Boolean = false): Set<Int> {
        val kept = saved.filter {
            if (pageContext) isKnownControl(it) else isControl(it)
        }.toSet()
        return kept.ifEmpty { DEFAULT_CHECKED }
    }
}
