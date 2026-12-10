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

/** Pemecah ucapan panjang menjadi potongan pendek (Ronde 4,
 * butir kecepatan respons). Potongan dibatasi [MAX_CHARS] dan
 * dipecah pada batas kalimat bila memungkinkan, supaya gestur
 * berikutnya dapat memotong ucapan di tengah: QUEUE_FLUSH/stop
 * membuang antrean potongan yang belum terucap, dan potongan yang
 * sedang terucap pun pendek. Murni, bisa diuji unit. */
object SpeechChunks {
    const val MAX_CHARS = 300

    fun split(text: String, maxChars: Int = MAX_CHARS): List<String> {
        val clean = text.trim()
        if (clean.isEmpty()) return emptyList()
        if (clean.length <= maxChars) return listOf(clean)
        val sentences = TextUnits.split(TextUnits.SENTENCE, clean)
        val units = if (sentences.size > 1) sentences else
            TextUnits.split(TextUnits.WORD, clean)
        val out = mutableListOf<String>()
        val current = StringBuilder()
        for (unit in units) {
            // Satuan tunggal yang masih terlalu panjang (kata sangat
            // panjang / tanpa spasi): potong paksa per maxChars.
            if (unit.length > maxChars) {
                if (current.isNotEmpty()) {
                    out.add(current.toString().trim())
                    current.clear()
                }
                var i = 0
                while (i < unit.length) {
                    out.add(unit.substring(i, minOf(i + maxChars, unit.length)))
                    i += maxChars
                }
                continue
            }
            val candidate = if (current.isEmpty()) unit else "$current $unit"
            if (candidate.length > maxChars && current.isNotEmpty()) {
                out.add(current.toString().trim())
                current.clear()
                current.append(unit)
            } else {
                if (current.isNotEmpty()) current.append(' ')
                current.append(unit)
            }
        }
        if (current.isNotEmpty()) {
            out.add(current.toString().trim())
        }
        return out.filter { it.isNotEmpty() }
    }
}

/** Logika murni penggolongan elemen dari nama kelasnya. */
object ElementKinds {
    const val HEADING = "judul"
    const val LINK = "tautan"
    const val BUTTON = "tombol"
    const val LIST = "daftar"
    const val CONTROL = "kontrol"
    // Golongan khusus web (kontrol set Halaman Ronde 4).
    const val TABLE = "tabel"
    const val FORM = "formulir"
    const val IMAGE = "gambar"
    const val LANDMARK = "landmark"

    private fun isControlClass(cls: String): Boolean =
        cls == "EditText" || cls == "CheckBox" ||
            cls == "RadioButton" || cls.contains("Switch") ||
            cls == "SeekBar" || cls == "Spinner" ||
            cls == "ToggleButton"

    /** SEMUA golongan yang cocok untuk satu elemen (satu elemen
     * bisa beberapa golongan: kotak edit adalah kontrol DAN isian
     * formulir; tombol gambar adalah tombol DAN gambar berlabel).
     * Dipakai jalur gerak antar-elemen-sejenis Ronde 4, termasuk
     * kontrol khusus web Tabel/Formulir/Gambar/Landmark.
     * [hasLabel] = punya teks atau contentDescription tidak kosong
     * (Gambar hanya menghitung gambar BERLABEL). */
    fun kindsOf(
        className: String,
        isHeading: Boolean = false,
        hasLabel: Boolean = false,
        landmarkHint: String = "",
    ): Set<String> {
        val cls = className.substringAfterLast(".")
        val out = mutableSetOf<String>()
        if (isHeading) out.add(HEADING)
        if (isControlClass(cls)) {
            out.add(CONTROL)
            // Isian formulir: kotak edit, kotak centang, tombol
            // radio, pemilih, saklar, penggeser — semua kontrol
            // isian adalah formulir.
            out.add(FORM)
        }
        if (cls.contains("Link")) out.add(LINK)
        if (cls.endsWith("Button") || cls == "ImageButton") out.add(BUTTON)
        if (cls == "ListView" || cls == "RecyclerView" ||
            cls == "GridView"
        ) {
            out.add(LIST)
        }
        if (cls.contains("Table")) out.add(TABLE)
        if ((cls == "ImageView" || cls == "ImageButton") && hasLabel) {
            out.add(IMAGE)
        }
        if (landmarkRole(className, landmarkHint) != null) {
            out.add(LANDMARK)
        }
        return out
    }

    /** Peran landmark dari petunjuk peran/semantik simpul (nama
     * kelas atau label peran web), atau null bila tidak ada.
     * Nilai balik: "utama", "navigasi", "pencarian", "kaki",
     * "kepala", "pelengkap". Bila peran tidak tersedia sama
     * sekali, pemanggil jatuh ke judul terdekat (lihat layanan). */
    fun landmarkRole(className: String, hint: String = ""): String? {
        val hay = (className + " " + hint).lowercase()
        return when {
            hay.contains("landmark") && hay.contains("main") ||
                hay.contains("role=main") || hay.contains(" main ") ||
                hay.endsWith(" main") -> "utama"
            hay.contains("navigation") || hay.contains("navigasi") ||
                hay.contains("role=navigation") -> "navigasi"
            hay.contains("search") || hay.contains("pencarian") ||
                hay.contains("role=search") -> "pencarian"
            hay.contains("contentinfo") || hay.contains("footer") ||
                hay.contains("kaki") -> "kaki"
            hay.contains("banner") || hay.contains("header") -> "kepala"
            hay.contains("complementary") || hay.contains("pelengkap") ->
                "pelengkap"
            else -> null
        }
    }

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
