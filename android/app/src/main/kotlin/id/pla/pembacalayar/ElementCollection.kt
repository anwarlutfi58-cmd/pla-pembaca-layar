package id.pla.pembacalayar

/** Kelayakan fokus satu elemen untuk daftar traversal (Ronde 4,
 * butir kelengkapan baca). Murni, bisa diuji unit.
 *
 * Akar masalah lama: pengumpulan mensyaratkan teks ATAU
 * contentDescription ATAU clickable ATAU checkable — elemen yang
 * hanya FOKUSABLE (peran tombol/saklar lewat fokus), elemen edit,
 * dan judul tanpa teks/cd terbuang, dan elemen di luar bidang
 * pandang (isVisibleToUser = false, misalnya butir daftar di
 * bawah lipatan) ikut terbuang sehingga sebagian isi halaman —
 * contohnya daftar Pengaturan Aksesibilitas — tidak terbaca.
 *
 * Aturan baru: elemen layak masuk daftar bila punya SATU saja
 * tanda layak fokus: teks, label contentDescription, bisa diklik,
 * bisa diklik-lama, bisa dicentang, fokusable, bisa diedit, atau
 * judul. Keterlihatan ditangani pemanggil: elemen berbatas layar
 * (bounds tidak kosong) tetap dikumpulkan walau belum terlihat,
 * supaya traversal bisa menggulir menjangkaunya. */
object ElementCollection {
    data class Facts(
        val hasText: Boolean = false,
        val hasDescription: Boolean = false,
        val clickable: Boolean = false,
        val longClickable: Boolean = false,
        val checkable: Boolean = false,
        val focusable: Boolean = false,
        val editable: Boolean = false,
        val heading: Boolean = false,
    )

    fun isFocusableCandidate(f: Facts): Boolean =
        f.hasText || f.hasDescription || f.clickable ||
            f.longClickable || f.checkable || f.focusable ||
            f.editable || f.heading

    /** Apakah elemen boleh dikumpulkan dari sisi keterlihatan:
     * terlihat langsung, ATAU punya batas layar tidak kosong
     * (di luar lipatan tetapi nyata), ATAU pengguna menghidupkan
     * baca elemen tersembunyi. */
    fun visibilityPasses(
        visibleToUser: Boolean,
        hasScreenBounds: Boolean,
        readHidden: Boolean,
    ): Boolean = visibleToUser || hasScreenBounds || readHidden
}
