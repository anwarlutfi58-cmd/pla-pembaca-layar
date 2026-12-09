package id.pla.pembacalayar

/** Tema suara berkelompok ala CSR: satu grup = peta lengkap
 * kejadian -> berkas dasar (berkas res/raw bernama snd_<dasar>.ogg).
 * Tiap kejadian dalam satu grup memakai berkas BERBEDA. */
object SoundGroups {
    val events: List<String> = listOf("up", "down", "left", "right", "next", "prev", "select", "longpress", "error", "back", "notify", "focus", "scrollup", "scrolldown", "pagescroll", "dialog", "copy", "paste", "volup", "voldown", "start", "stop", "charge", "uncharge", "batterylow", "keyboard", "gesture", "translate")
    val groupIds: List<String> = listOf("gamelan", "ketuk", "melodi", "campuran")
    val instruments: Map<String, Map<String, String>> = mapOf(
        "gamelan" to mapOf("up" to "gong", "down" to "bonang", "left" to "kenong", "right" to "kethuk", "next" to "kempyang", "prev" to "gambang", "select" to "gender", "longpress" to "saron", "error" to "kendang", "back" to "ketipung", "notify" to "ciblon", "focus" to "kempul", "scrollup" to "demung", "scrolldown" to "selentem", "pagescroll" to "peking", "dialog" to "kecrek", "copy" to "bende", "paste" to "jenglong", "volup" to "kecapi", "voldown" to "rincik", "start" to "suling", "stop" to "rebab", "charge" to "terompet", "uncharge" to "angklung", "batterylow" to "lonceng", "keyboard" to "gangsa", "gesture" to "talempong", "translate" to "sasando"),
        "ketuk" to mapOf("up" to "ketipung", "down" to "gambang", "left" to "terompet", "right" to "kendang", "next" to "saron", "prev" to "talempong", "select" to "peking", "longpress" to "rincik", "error" to "sasando", "back" to "lonceng", "notify" to "selentem", "focus" to "gangsa", "scrollup" to "kecrek", "scrolldown" to "rebab", "pagescroll" to "gong", "dialog" to "gender", "copy" to "bende", "paste" to "angklung", "volup" to "kecapi", "voldown" to "kempul", "start" to "kethuk", "stop" to "jenglong", "charge" to "kenong", "uncharge" to "bonang", "batterylow" to "suling", "keyboard" to "demung", "gesture" to "kempyang", "translate" to "ciblon"),
        "melodi" to mapOf("up" to "kethuk", "down" to "rincik", "left" to "kempyang", "right" to "peking", "next" to "kempul", "prev" to "kendang", "select" to "ciblon", "longpress" to "kenong", "error" to "bonang", "back" to "angklung", "notify" to "gangsa", "focus" to "jenglong", "scrollup" to "lonceng", "scrolldown" to "gong", "pagescroll" to "demung", "dialog" to "saron", "copy" to "kecapi", "paste" to "sasando", "volup" to "bende", "voldown" to "rebab", "start" to "gender", "stop" to "kecrek", "charge" to "ketipung", "uncharge" to "suling", "batterylow" to "talempong", "keyboard" to "terompet", "gesture" to "selentem", "translate" to "gambang"),
        "campuran" to mapOf("up" to "kecapi", "down" to "bende", "left" to "ciblon", "right" to "rebab", "next" to "sasando", "prev" to "gender", "select" to "gambang", "longpress" to "kempul", "error" to "peking", "back" to "ketipung", "notify" to "lonceng", "focus" to "demung", "scrollup" to "rincik", "scrolldown" to "kecrek", "pagescroll" to "gangsa", "dialog" to "bonang", "copy" to "selentem", "paste" to "kenong", "volup" to "jenglong", "voldown" to "talempong", "start" to "kempyang", "stop" to "terompet", "charge" to "saron", "uncharge" to "kendang", "batterylow" to "angklung", "keyboard" to "gong", "gesture" to "kethuk", "translate" to "suling"),
    )
    fun fileFor(group: String, event: String): String {
        val g = if (instruments.containsKey(group)) group else "gamelan"
        return g + "_" + event
    }
    fun instrumentFor(group: String, event: String): String =
        instruments[group]?.get(event) ?: instruments["gamelan"]!![event] ?: ""
}
