package id.pla.pembacalayar

/** Daftar suara efek: rekaman alat asli, lihat SOUND_SOURCES.md. */
object SoundRegistry {
    data class Entry(val id: String, val label: String)

    val entries: List<Entry> = listOf(
        Entry("gong", "Gong"),
        Entry("bonang", "Bonang"),
        Entry("kenong", "Kenong"),
        Entry("kethuk", "Kethuk"),
        Entry("kempyang", "Kempyang"),
        Entry("gambang", "Gambang"),
        Entry("gender", "Gender"),
        Entry("saron", "Saron"),
        Entry("kendang", "Kendang"),
        Entry("ketipung", "Ketipung"),
        Entry("ciblon", "Ciblon"),
        Entry("kempul", "Kempul"),
        Entry("demung", "Demung"),
        Entry("selentem", "Selentem"),
        Entry("peking", "Peking"),
        Entry("kecrek", "Kecrek"),
        Entry("bende", "Bende"),
        Entry("jenglong", "Jenglong"),
        Entry("kecapi", "Kecapi"),
        Entry("rincik", "Rincik"),
        Entry("suling", "Suling"),
        Entry("rebab", "Rebab"),
        Entry("terompet", "Terompet"),
        Entry("angklung", "Angklung"),
        Entry("lonceng", "Lonceng"),
        Entry("gangsa", "Gangsa"),
        Entry("talempong", "Talempong"),
        Entry("sasando", "Sasando"),
        Entry("bedug", "Bedug"),
        Entry("rebana", "Rebana"),
        Entry("kentongan", "Kentongan"),
        Entry("kolintang", "Kolintang"),
        Entry("tifa", "Tifa")
    )

    fun ids(): List<String> = entries.map { it.id }
    fun isValid(id: String): Boolean = entries.any { it.id == id }
}
