package id.pla.pembacalayar

/** Riwayat papan klip persisten (murni, bisa diuji unit).
 * Disimpan di SharedPreferences kunci "clip_history" dengan
 * pengkodean awalan-panjang: "5:halo3:dia..." supaya teks apa pun
 * (termasuk baris baru) aman. Paling banyak 50 salinan terakhir,
 * duplikat berturut-turut yang sama persis tidak digandakan. */
object ClipboardHistory {
    const val MAX_ITEMS = 50
    const val PREF_KEY = "clip_history"

    fun add(history: List<String>, text: String): List<String> {
        val clean = text.trim()
        if (clean.isEmpty()) {
            return history
        }
        if (history.firstOrNull() == clean) {
            return history
        }
        val out = mutableListOf(clean)
        out.addAll(history.filter { it != clean })
        return out.take(MAX_ITEMS)
    }

    fun removeAt(history: List<String>, index: Int): List<String> {
        if (index < 0 || index >= history.size) {
            return history
        }
        return history.filterIndexed { i, _ -> i != index }
    }

    fun moveToTop(history: List<String>, index: Int): List<String> {
        if (index <= 0 || index >= history.size) {
            return history
        }
        val item = history[index]
        val out = mutableListOf(item)
        out.addAll(history.filterIndexed { i, _ -> i != index })
        return out
    }

    fun encode(history: List<String>): String {
        val sb = StringBuilder()
        for (item in history) {
            sb.append(item.length).append(':').append(item)
        }
        return sb.toString()
    }

    fun decode(raw: String): List<String> {
        val out = mutableListOf<String>()
        var i = 0
        while (i < raw.length) {
            var j = i
            while (j < raw.length && raw[j].isDigit()) {
                j++
            }
            if (j == i || j >= raw.length || raw[j] != ':') {
                break
            }
            val len = raw.substring(i, j).toIntOrNull() ?: break
            val start = j + 1
            if (start + len > raw.length) {
                break
            }
            out.add(raw.substring(start, start + len))
            i = start + len
        }
        return out.take(MAX_ITEMS)
    }
}
