package id.pla.pembacalayar

/** Penentu mesin TTS dari nilai tersimpan (murni, bisa diuji).
 *
 * Rantai yang dibuktikan uji: nilai tersimpan di preferensi ->
 * paket yang diteruskan ke konstruktor TextToSpeech -> keputusan
 * membuat ulang mesin di layanan. Paket kosong berarti mesin
 * bawaan sistem (konstruktor menerima null). Paket tersimpan yang
 * TIDAK ada di daftar mesin terpasang tidak diteruskan ke
 * konstruktor — layanan jatuh ke bawaan dan mengumumkannya,
 * bukan diam-diam berpura-pura memakai pilihan pengguna. */
object TtsEngineResolver {
    /** Hasil penentuan: [target] paket efektif ("" = bawaan),
     * [constructorPackage] argumen konstruktor TextToSpeech
     * (null = bawaan), [storedValid] false bila nilai tersimpan
     * menunjuk mesin yang tidak terpasang. */
    data class Decision(
        val target: String,
        val constructorPackage: String?,
        val storedValid: Boolean,
    )

    fun decide(saved: String, installed: Set<String>): Decision {
        val wanted = saved.trim()
        if (wanted.isEmpty()) {
            return Decision("", null, true)
        }
        if (wanted !in installed) {
            return Decision("", null, false)
        }
        return Decision(wanted, wanted, true)
    }

    /** Apakah mesin harus dibuat ulang: paket konstruktor yang
     * sedang aktif berbeda dari target keputusan. [active] adalah
     * paket konstruktor aktif ("" = bawaan). */
    fun needsRebuild(active: String, decision: Decision): Boolean =
        active != decision.target

    /** Keputusan pemicu perubahan preferensi: "buat" bila nilai
     * tersimpan yang baru menuntut mesin lain dari yang aktif,
     * "tetap" bila sama. Inilah logika yang dijalankan pendengar
     * perubahan preferensi di layanan. */
    fun onStoredChanged(
        stored: String,
        active: String,
        installed: Set<String>,
    ): String {
        val d = decide(stored, installed)
        return if (needsRebuild(active, d)) "buat" else "tetap"
    }
}
