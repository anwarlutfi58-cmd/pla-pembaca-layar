package id.pla.pembacalayar

/** Logika murni pemecah satuan teks. Tanpa Android, bisa diuji unit. */
object TextUnits {
    const val CHARACTER = 0
    const val WORD = 1
    const val SENTENCE = 2
    const val LINE = 3
    const val PARAGRAPH = 4

    fun split(kind: Int, text: String): List<String> {
        if (text.isBlank()) return emptyList()
        return when (kind) {
            CHARACTER -> text.map { it.toString() }
            SENTENCE -> text.split(Regex("(?<=[.!?\u2026])\\s+"))
                .map { it.trim() }.filter { it.isNotEmpty() }
            LINE -> text.split("\n").map { it.trim() }
                .filter { it.isNotEmpty() }
            PARAGRAPH -> text.split(Regex("\\n\\s*\\n"))
                .map { it.trim() }.filter { it.isNotEmpty() }
            else -> text.split(Regex("\\s+")).filter { it.isNotEmpty() }
        }
    }
}

/** Logika murni penggolongan elemen dari nama kelasnya. */
object ElementKinds {
    const val HEADING = "judul"
    const val LINK = "tautan"
    const val BUTTON = "tombol"
    const val LIST = "daftar"
    const val CONTROL = "kontrol"

    fun classify(className: String, isHeading: Boolean = false): String? {
        if (isHeading) return HEADING
        val cls = className.substringAfterLast(".")
        return when {
            // Kontrol dicek PERTAMA: RadioButton dan ToggleButton
            // juga berakhiran "Button" tapi golongannya kontrol,
            // dan SwitchCompat tidak sama dengan "Switch".
            cls == "EditText" || cls == "CheckBox" ||
                cls == "RadioButton" || cls.contains("Switch") ||
                cls == "SeekBar" || cls == "Spinner" ||
                cls == "ToggleButton" -> CONTROL
            cls.contains("Link") -> LINK
            cls.endsWith("Button") || cls == "ImageButton" -> BUTTON
            cls == "ListView" || cls == "RecyclerView" ||
                cls == "GridView" -> LIST
            else -> null
        }
    }
}
