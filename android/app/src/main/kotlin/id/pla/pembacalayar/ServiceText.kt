package id.pla.pembacalayar

/** Logika teks ucapan yang dipisahkan dari layanan utama (murni):
 * kamus pengucapan dan penyaring kata. */
object ServiceText {
    fun applyDictionaryAndFilter(
        text: String,
        dictionary: Map<String, String>,
        filterWords: List<String>,
    ): String {
        var out = text
        for ((word, spoken) in dictionary) {
            if (word.isBlank() || spoken.isBlank()) {
                continue
            }
            try {
                out = out.replace(
                    Regex("(?i)\\b${Regex.escape(word)}\\b"),
                    spoken,
                )
            } catch (_: Exception) {
            }
        }
        for (word in filterWords) {
            if (word.isBlank()) {
                continue
            }
            try {
                out = out.replace(
                    Regex("(?i)\\b${Regex.escape(word)}\\b"),
                    "disensor",
                )
            } catch (_: Exception) {
            }
        }
        return out
    }
}
