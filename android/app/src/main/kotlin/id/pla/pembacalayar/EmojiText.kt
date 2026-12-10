package id.pla.pembacalayar

/** Pembaca emoji LENGKAP (Ronde 4) — murni, bisa diuji unit.
 *
 * Sumber nama resmi: anotasi CLDR Bahasa Indonesia
 * (common/annotations/id.xml + annotationsDerived/id.xml,
 * type="tts") di [EmojiNames] — 4.358 entri termasuk rangkaian
 * ZWJ, bendera, dan varian warna kulit.
 *
 * Aturan cakupan:
 * - Teks disegmentasi menjadi gugus emoji: pasangan indikator
 *   regional (bendera), keycap, rangkaian tag, dan rangkaian ZWJ
 *   masing-masing SATU gugus utuh.
 * - Nama dicari persis di tabel; varian tanpa FE0F dicoba juga.
 * - Gugus berpenanda warna kulit yang tidak ada di tabel: nama
 *   dasar + nama warna kulitnya (warna kulit selalu disebutkan).
 * - Rangkaian ZWJ yang tidak ada di tabel: disusun dari nama
 *   tiap bagiannya — tetap satu sebutan utuh yang deskriptif.
 * - Nama KURASI (di luar CLDR): keycap dibaca "tombol: ..." dan
 *   emoji yang belum bernama resmi diberi nama deskriptif
 *   menurut kelompok gambarnya (wajah/hewan/makanan/dll.) —
 *   TIDAK pernah kode Unicode, TIDAK pernah dibuang diam-diam
 *   (penegasan Lutfi: sebutan cadangan harus mewakili gambarnya). */
object EmojiText {
    private const val ZWJ = 0x200D
    private const val VS16 = 0xFE0F
    private const val KEYCAP = 0x20E3

    private fun isTone(cp: Int): Boolean = cp in 0x1F3FB..0x1F3FF
    private fun isRegional(cp: Int): Boolean = cp in 0x1F1E6..0x1F1FF
    private fun isTag(cp: Int): Boolean = cp in 0xE0020..0xE007F

    private fun isEmojiBase(cp: Int): Boolean =
        cp in 0x1F000..0x1FAFF || cp in 0x2600..0x26FF ||
            cp in 0x2700..0x27BF || cp in 0x2B00..0x2BFF ||
            cp == 0x2764 || cp == 0x2763 || cp == 0x2665 ||
            cp == 0x2666 || cp == 0x2663 || cp == 0x2660 ||
            cp == 0x2642 || cp == 0x2640 || cp == 0x2695

    /** Nama kurasi untuk keycap: "tombol: 1", "tombol: pagar", dst. */
    private fun keycapName(base: Int): String? {
        val label = when (base) {
            '#'.code -> "pagar"
            '*'.code -> "bintang"
            in '0'.code..'9'.code -> base.toChar().toString()
            else -> return null
        }
        return "tombol: $label"
    }

    /** Nama deskriptif kurasi menurut kelompok gambar kode poin
     * yang belum bernama resmi — mewakili gambarnya, bukan kode. */
    fun descriptiveFallback(cp: Int): String = when (cp) {
        in 0x1F600..0x1F64F -> "emoji wajah"
        in 0x1F32D..0x1F37F -> "emoji makanan"
        in 0x1F400..0x1F43F -> "emoji hewan"
        in 0x1F490..0x1F4FF -> "emoji benda"
        in 0x1F300..0x1F32C -> "emoji alam"
        in 0x1F680..0x1F6FF -> "emoji kendaraan atau tanda"
        in 0x1F900..0x1F9FF -> "emoji orang atau benda"
        in 0x1FA00..0x1FAFF -> "emoji benda"
        in 0x2600..0x27BF -> "emoji simbol"
        in 0x2B00..0x2BFF -> "emoji simbol"
        else -> "emoji gambar"
    }

    private fun codePoints(s: String): List<Int> {
        val out = ArrayList<Int>(s.length)
        var i = 0
        while (i < s.length) {
            val cp = s.codePointAt(i)
            out.add(cp)
            i += Character.charCount(cp)
        }
        return out
    }

    private fun toStr(cps: List<Int>): String {
        val sb = StringBuilder()
        for (cp in cps) {
            sb.appendCodePoint(cp)
        }
        return sb.toString()
    }

    /** Satu gugus emoji mulai dari indeks [start]; mengembalikan
     * indeks akhir (eksklusif) gugus itu. */
    private fun clusterEnd(cps: List<Int>, start: Int): Int {
        var i = start + 1
        // Pasangan indikator regional = satu bendera.
        if (isRegional(cps[start]) && i < cps.size && isRegional(cps[i])) {
            return i + 1
        }
        while (i < cps.size) {
            val cp = cps[i]
            when {
                cp == VS16 || isTone(cp) || cp == KEYCAP || isTag(cp) ->
                    i++
                cp == ZWJ && i + 1 < cps.size -> {
                    // Gabung bagian berikutnya ke gugus yang sama,
                    // termasuk penanda-penandanya.
                    i += 2
                    while (i < cps.size &&
                        (cps[i] == VS16 || isTone(cps[i]) ||
                            cps[i] == KEYCAP || isTag(cps[i]))
                    ) {
                        i++
                    }
                }
                else -> return i
            }
        }
        return i
    }

    /** Nama satu gugus emoji (tanpa spasi pembungkus). */
    fun nameCluster(cps: List<Int>): String {
        if (cps.isEmpty()) return ""
        // Keycap (kurasi): digit/simbol + U+20E3.
        if (cps.last() == KEYCAP) {
            keycapName(cps.first())?.let { return it }
        }
        val exact = EmojiNames.NAMES[toStr(cps)]
        if (exact != null) return exact
        // Coba tanpa pemilih variasi FE0F.
        val noVs = cps.filter { it != VS16 }
        if (noVs.size != cps.size) {
            EmojiNames.NAMES[toStr(noVs)]?.let { return it }
        }
        // Gugus tag (bendera subdivisi): coba abaikan tag.
        val noTags = noVs.filter { !isTag(it) }
        if (noTags.size != noVs.size && noTags.isNotEmpty()) {
            EmojiNames.NAMES[toStr(noTags)]?.let { return it }
        }
        // Warna kulit: nama dasar + nama tiap warna kulit.
        val tones = noVs.filter { isTone(it) }
        if (tones.isNotEmpty()) {
            val base = noVs.filter { !isTone(it) }
            val baseName = if (base.isNotEmpty()) {
                nameCluster(base)
            } else {
                ""
            }
            val toneNames = tones.joinToString(", ") { tone ->
                EmojiNames.NAMES[toStr(listOf(tone))]
                    ?: descriptiveFallback(tone)
            }
            return listOf(baseName, toneNames)
                .filter { it.isNotBlank() }
                .joinToString(": ")
        }
        // Rangkaian ZWJ: susun dari nama bagian-bagiannya.
        if (ZWJ in noVs) {
            val parts = mutableListOf<List<Int>>()
            var current = mutableListOf<Int>()
            for (cp in noVs) {
                if (cp == ZWJ) {
                    parts.add(current)
                    current = mutableListOf()
                } else {
                    current.add(cp)
                }
            }
            parts.add(current)
            return parts.filter { it.isNotEmpty() }
                .joinToString(" ") { nameCluster(it) }
        }
        // Satu kode poin: tabel atau nama deskriptif kurasi.
        if (noVs.size == 1) {
            val cp = noVs.first()
            EmojiNames.NAMES[toStr(noVs)]?.let { return it }
            // Kurasi: keycap 10 tidak ada di CLDR id.
            if (cp == 0x1F51F) return "tombol: 10"
            return descriptiveFallback(cp)
        }
        // Gugus lain yang belum dikenal: namai bagian pertamanya
        // secara deskriptif — tidak ada yang dibuang.
        return nameCluster(noVs.take(1)) +
            " " + descriptiveFallback(noVs.first())
    }

    /** Ganti SEMUA emoji di [text] dengan namanya; teks bukan
     * emoji diteruskan apa adanya. [announceTone] tidak lagi
     * membuang warna kulit: nama di tabel CLDR sudah memuatnya,
     * dan jalur susunan menamakannya — warna kulit selalu
     * disebutkan dalam mode nama lengkap. */
    fun nameAll(text: String, announceTone: Boolean = true): String {
        if (text.isEmpty()) return text
        val cps = codePoints(text)
        val out = StringBuilder()
        var i = 0
        while (i < cps.size) {
            val cp = cps[i]
            // Keycap: digit/simbol + (FE0F) + U+20E3 — dasarnya
            // bukan emoji, jadi dikenali dari penanda keycap-nya.
            val isKeycapStart = (cp == '#'.code || cp == '*'.code ||
                cp in '0'.code..'9'.code) &&
                (cps.getOrNull(i + 1) == KEYCAP ||
                    (cps.getOrNull(i + 1) == VS16 &&
                        cps.getOrNull(i + 2) == KEYCAP))
            if (isKeycapStart) {
                val end = clusterEnd(cps, i)
                out.append(' ')
                out.append(nameCluster(cps.subList(i, end)))
                out.append(' ')
                i = end
            } else if (isEmojiBase(cp) || isRegional(cp)) {
                val end = clusterEnd(cps, i)
                val name = nameCluster(cps.subList(i, end))
                out.append(' ')
                out.append(name)
                out.append(' ')
                i = end
            } else if (cp == KEYCAP || cp == VS16 || isTone(cp) ||
                isTag(cp)
            ) {
                // Penanda yatim (tanpa dasar): namai secara
                // deskriptif, jangan dibuang.
                val name = when {
                    cp == KEYCAP -> "tombol"
                    isTone(cp) -> EmojiNames.NAMES[toStr(listOf(cp))]
                        ?: descriptiveFallback(cp)
                    else -> descriptiveFallback(cp)
                }
                out.append(' ')
                out.append(name)
                out.append(' ')
                i++
            } else {
                out.appendCodePoint(cp)
                i++
            }
        }
        return out.toString().replace(Regex(" +"), " ").trim()
            .ifEmpty { text }
    }
}
