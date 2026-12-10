package id.pla.pembacalayar

/** Pendeteksi konteks HALAMAN (web) vs TAMPILAN (aplikasi) dari
 * deskripsi pohon simpul — murni, bisa diuji unit (Ronde 4).
 *
 * CSR/Jieshuo punya dua daftar jenis navigasi terpisah karena
 * tampilan aplikasi dan halaman web berbeda. Di sini:
 * - Set HALAMAN dipakai bila pohon berisi konten web: ada simpul
 *   WebView (android.webkit.WebView dan turunannya) atau simpul
 *   berkonten HTML. Browser campuran (bilah alat aplikasi + isi
 *   WebView) tetap konteks HALAMAN untuk isi webnya.
 * - Selain itu konteks TAMPILAN (aplikasi/UI biasa). */
object WebContextDetector {
    const val VIEW = 0
    const val PAGE = 1

    fun isWebClass(className: String): Boolean {
        val cls = className.substringAfterLast(".").lowercase()
        return cls.contains("webview") ||
            cls.contains("web view") ||
            className.lowercase().contains("chromium") &&
            cls.contains("web")
    }

    fun isWebTree(classNames: Collection<String>): Boolean =
        classNames.any { isWebClass(it) }

    fun contextFor(classNames: Collection<String>): Int =
        if (isWebTree(classNames)) PAGE else VIEW

    /** Set centang yang berlaku untuk satu konteks: HALAMAN untuk
     * web, TAMPILAN untuk aplikasi. Kedua set independen. */
    fun checkedSetFor(
        isWeb: Boolean,
        pageSet: Set<Int>,
        viewSet: Set<Int>,
    ): Set<Int> = if (isWeb) pageSet else viewSet

    /** Kontrol efektif sesudah pindah konteks: kontrol aktif
     * dipertahankan sejauh tercentang di set konteks baru; bila
     * tidak tercentang, jatuh ke kontrol tercentang pertama di
     * set itu (aturan NavStrategy.resolveActive). Inilah juga
     * perilaku keepNavType sesudah pemisahan dua set. */
    fun reconcileActive(current: Int, checkedForContext: Set<Int>): Int =
        NavStrategy.resolveActive(current, checkedForContext)
}
