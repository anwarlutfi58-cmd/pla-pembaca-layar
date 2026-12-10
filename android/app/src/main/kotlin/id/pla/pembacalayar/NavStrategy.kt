package id.pla.pembacalayar

/** Strategi gerak untuk KONTROL BACA (Ronde 4, model TalkBack/CSR).
 * Murni, bisa diuji unit.
 *
 * Pemetaan arah yang mengikat sejak Ronde 4:
 * - Kiri/kanan (horizontal) SELALU pindah elemen (Default), apa pun
 *   kontrol baca yang aktif, di semua aplikasi. Lihat
 *   [horizontalPlan].
 * - Atas/bawah (vertikal) menerapkan kontrol baca aktif. Lihat
 *   [planFor]: satuan teks bergerak di dalam teks elemen fokus,
 *   Judul/Tautan/Tombol/Daftar/Kontrol bergerak antar elemen
 *   sejenis, Halaman menggulir satu halaman, Kecepatan/Volume
 *   menaikkan/menurunkan nilai, Salin menyalin teks elemen fokus,
 *   Terjemahan menerjemahkan teks elemen fokus.
 *
 * Daftar kontrol, urutan giliran, nama persis, dan centang bawaan
 * ada di [ReadingControls]. Salin dan Terjemahan TETAP terdaftar
 * sebagai kontrol (koreksi Lutfi 10 Des 2026): hanya tidak
 * tercentang secara bawaan, pengguna yang memilih mencentangnya. */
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
    const val NAV_PAGE = 13
    const val NAV_SPEED = 14
    const val NAV_VOLUME = 15
    // Kontrol khusus web — hanya ada di daftar set HALAMAN.
    const val NAV_TABLE = 16
    const val NAV_FORM = 17
    const val NAV_IMAGE = 18
    const val NAV_LANDMARK = 19

    const val ACTION_ELEMENT = 0
    const val ACTION_TEXT_UNIT = 1
    const val ACTION_SAME_KIND = 2
    const val ACTION_TRANSLATED = 3
    const val ACTION_COPY = 4
    const val ACTION_PAGE = 5
    const val ACTION_SPEED = 6
    const val ACTION_VOLUME = 7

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

    /** Rencana gerak HORIZONTAL (kiri/kanan): selalu elemen,
     * untuk SEMUA kontrol baca tanpa kecuali. */
    fun horizontalPlan(): Plan = Plan(ACTION_ELEMENT, TextUnits.WORD, null)

    /** Rencana gerak VERTIKAL (atas/bawah) menurut kontrol aktif. */
    fun planFor(navType: Int): Plan = when (navType) {
        NAV_CHARACTER -> Plan(ACTION_TEXT_UNIT, TextUnits.CHARACTER, null)
        NAV_WORD -> Plan(ACTION_TEXT_UNIT, TextUnits.WORD, null)
        NAV_SENTENCE -> Plan(ACTION_TEXT_UNIT, TextUnits.SENTENCE, null)
        NAV_LINE -> Plan(ACTION_TEXT_UNIT, TextUnits.LINE, null)
        NAV_PARAGRAPH -> Plan(ACTION_TEXT_UNIT, TextUnits.PARAGRAPH, null)
        NAV_COPY -> Plan(ACTION_COPY, TextUnits.WORD, null)
        NAV_TRANSLATE -> Plan(ACTION_TRANSLATED, TextUnits.WORD, null)
        NAV_PAGE -> Plan(ACTION_PAGE, TextUnits.WORD, null)
        NAV_SPEED -> Plan(ACTION_SPEED, TextUnits.WORD, null)
        NAV_VOLUME -> Plan(ACTION_VOLUME, TextUnits.WORD, null)
        NAV_HEADING -> Plan(ACTION_SAME_KIND, TextUnits.WORD, ElementKinds.HEADING)
        NAV_LINK -> Plan(ACTION_SAME_KIND, TextUnits.WORD, ElementKinds.LINK)
        NAV_BUTTON -> Plan(ACTION_SAME_KIND, TextUnits.WORD, ElementKinds.BUTTON)
        NAV_LIST -> Plan(ACTION_SAME_KIND, TextUnits.WORD, ElementKinds.LIST)
        NAV_CONTROL -> Plan(ACTION_SAME_KIND, TextUnits.WORD, ElementKinds.CONTROL)
        NAV_TABLE -> Plan(ACTION_SAME_KIND, TextUnits.WORD, ElementKinds.TABLE)
        NAV_FORM -> Plan(ACTION_SAME_KIND, TextUnits.WORD, ElementKinds.FORM)
        NAV_IMAGE -> Plan(ACTION_SAME_KIND, TextUnits.WORD, ElementKinds.IMAGE)
        NAV_LANDMARK -> Plan(ACTION_SAME_KIND, TextUnits.WORD, ElementKinds.LANDMARK)
        else -> Plan(ACTION_ELEMENT, TextUnits.WORD, null)
    }

    /** Arah penyesuaian untuk kontrol Kecepatan/Volume: gerak
     * vertikal "berikutnya" (bawah, delta +1) MENAIKKAN nilai dan
     * "sebelumnya" (atas, delta -1) MENURUNKAN — konsisten dengan
     * kontrol lain yang bergerak maju pada delta +1. */
    fun adjustSign(delta: Int): Int = if (delta >= 0) 1 else -1

    /** Jenis aktif efektif: pilihan tersimpan pengguna menang
     * selama masih dicentang; bila belum pernah memilih (-1)
     * atau pilihannya dicabut centangnya, barulah kontrol pertama
     * yang dicentang (menurut urutan [ReadingControls.ALL]) dipakai.
     * Set kosong -> Default. */
    fun resolveActive(savedActive: Int, checked: Set<Int>): Int {
        if (checked.isEmpty()) return NAV_DEFAULT
        if (savedActive in checked) return savedActive
        return ReadingControls.PAGE_ALL.firstOrNull { it in checked }
            ?: checked.sorted().first()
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
