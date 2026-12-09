package id.pla.pembacalayar

import android.content.SharedPreferences

/** Mesin pengaturan 200 menu ronde 2: memuat nilai dari
 * SharedPreferences dan MEMAKAINYA (pemrosesan teks ucapan,
 * faktor TTS per konteks, pemetaan gestur, gerbang navigasi,
 * resolusi berkas suara per kejadian). Murni kecuali load(). */
object Menu200 {
    val boolDefaults: Map<String, Boolean> = mapOf(
        "m200_nav_0" to true,
        "m200_nav_1" to true,
        "m200_nav_2" to true,
        "m200_nav_3" to true,
        "m200_nav_4" to true,
        "m200_nav_5" to true,
        "m200_nav_6" to true,
        "m200_nav_7" to true,
        "m200_nav_8" to true,
        "m200_nav_9" to true,
        "m200_nav_10" to true,
        "m200_nav_11" to true,
        "m200_nav_12" to true,
        "m200_sndon_up" to true,
        "m200_sndon_down" to true,
        "m200_sndon_left" to true,
        "m200_sndon_right" to true,
        "m200_sndon_next" to true,
        "m200_sndon_prev" to true,
        "m200_sndon_select" to true,
        "m200_sndon_longpress" to true,
        "m200_sndon_error" to true,
        "m200_sndon_back" to true,
        "m200_sndon_notify" to true,
        "m200_sndon_focus" to true,
        "m200_sndon_scrollup" to true,
        "m200_sndon_scrolldown" to true,
        "m200_sndon_pagescroll" to true,
        "m200_sndon_dialog" to true,
        "m200_sndon_copy" to true,
        "m200_sndon_paste" to true,
        "m200_sndon_volup" to true,
        "m200_sndon_voldown" to true,
        "m200_sndon_start" to true,
        "m200_sndon_stop" to true,
        "m200_sndon_charge" to true,
        "m200_sndon_uncharge" to true,
        "m200_sndon_batterylow" to true,
        "m200_sndon_keyboard" to true,
        "m200_sndon_gesture" to true,
        "m200_sndon_translate" to true,
        "m200_x_capital" to true,
        "m200_x_punct" to false,
        "m200_x_digits" to false,
        "m200_x_money" to true,
        "m200_x_percent" to true,
        "m200_x_url" to true,
        "m200_x_email" to false,
        "m200_x_hashtag" to true,
        "m200_x_mention" to true,
        "m200_x_bracket" to false,
        "m200_x_quote" to false,
        "m200_x_slash" to false,
        "m200_x_dot" to false,
        "m200_x_abbrev" to true,
        "m200_x_emoji_name" to true,
        "m200_x_emoji_strip" to false,
        "m200_x_phone" to false,
        "m200_x_date" to true,
        "m200_x_time" to true,
        "m200_x_newline" to false,
        "m200_x_spaces" to false,
        "m200_x_repeat_long" to false,
        "m200_i_position" to false,
        "m200_i_count" to false,
        "m200_i_role" to false,
        "m200_i_checked" to false,
        "m200_i_selected" to false,
        "m200_i_expanded" to false,
        "m200_i_enabled" to false,
        "m200_i_focused" to false,
        "m200_i_clickable" to false,
        "m200_i_longclick" to false,
        "m200_i_scrollable" to false,
        "m200_i_editable" to false,
        "m200_i_password" to false,
        "m200_i_headinglevel" to false,
        "m200_i_collection" to false,
        "m200_i_row" to false,
        "m200_i_column" to false,
        "m200_i_hint" to false,
        "m200_i_error" to false,
        "m200_i_viewid" to false,
        "m200_a_window" to true,
        "m200_a_content" to true,
        "m200_a_scroll" to true,
        "m200_a_focus" to true,
        "m200_a_click" to true,
        "m200_a_longpress" to true,
        "m200_a_typing" to true,
        "m200_a_chat" to true,
        "m200_a_caller" to true,
        "m200_a_system" to true,
        "m200_a_media" to true,
        "m200_a_promo" to true,
        "m200_a_social" to true,
        "m200_a_news" to true,
        "m200_a_shop" to true,
        "m200_a_bank" to true,
        "m200_a_battery" to true,
        "m200_a_charge" to true,
        "m200_a_timeprefix" to true,
        "m200_a_package" to true,
        "m200_c_copy" to true,
        "m200_c_copyscreen" to true,
        "m200_c_speaklast" to true,
        "m200_c_spelllast" to true,
        "m200_c_repeatlast" to true,
        "m200_c_paste" to true,
        "m200_c_cut" to true,
        "m200_c_clearclip" to true,
        "m200_r_heading" to true,
        "m200_r_link" to true,
        "m200_r_button" to true,
        "m200_r_list" to true,
        "m200_r_control" to true,
        "m200_r_image" to true,
        "m200_r_text" to true,
        "m200_r_switch" to true,
        "m200_r_tab" to true,
        "m200_r_bar" to true,
    )
    val intDefaults: Map<String, Int> = mapOf(
        "m200_vib_move" to 0,
        "m200_vib_activate" to 1,
        "m200_vib_back" to 0,
        "m200_vib_error" to 2,
        "m200_vib_notify" to 3,
        "m200_vib_focus" to 0,
        "m200_vib_click" to 0,
        "m200_vib_longpress" to 1,
        "m200_vib_scroll" to 0,
        "m200_vib_window" to 0,
        "m200_x_comma_pause" to 1,
        "m200_x_maxchars" to 0,
        "m200_rate_utama" to 100,
        "m200_pitch_utama" to 100,
        "m200_vol_utama" to 100,
        "m200_rate_notif" to 100,
        "m200_pitch_notif" to 100,
        "m200_vol_notif" to 100,
        "m200_rate_obrolan" to 100,
        "m200_pitch_obrolan" to 100,
        "m200_vol_obrolan" to 100,
        "m200_rate_panggilan" to 100,
        "m200_pitch_panggilan" to 100,
        "m200_vol_panggilan" to 100,
        "m200_rate_judul" to 100,
        "m200_pitch_judul" to 100,
        "m200_vol_judul" to 100,
        "m200_rate_daftar" to 100,
        "m200_pitch_daftar" to 100,
        "m200_vol_daftar" to 100,
    )
    val stringDefaults: Map<String, String> = mapOf(
        "m200_g_swipe_up" to "nav_prev",
        "m200_g_swipe_down" to "nav_next",
        "m200_g_swipe_left" to "item_prev",
        "m200_g_swipe_right" to "item_next",
        "m200_g_swipe_left_right" to "scroll_down",
        "m200_g_swipe_right_left" to "scroll_up",
        "m200_g_swipe_up_down" to "clear",
        "m200_g_swipe_down_up" to "click",
        "m200_g_swipe_left_up" to "dictate",
        "m200_g_swipe_left_down" to "read_chat",
        "m200_g_swipe_right_up" to "read_screen",
        "m200_g_swipe_right_down" to "notifications",
        "m200_g_swipe_up_left" to "extra_menu",
        "m200_g_swipe_up_right" to "action_menu",
        "m200_g_swipe_down_left" to "clipboard_menu",
        "m200_g_swipe_down_right" to "main_menu",
        "m200_g_double_tap" to "click",
        "m200_group_gamelan" to "gamelan",
        "m200_group_ketuk" to "ketuk",
        "m200_group_melodi" to "melodi",
        "m200_group_campuran" to "campuran",
        "m200_snd_up" to "",
        "m200_snd_down" to "",
        "m200_snd_left" to "",
        "m200_snd_right" to "",
        "m200_snd_next" to "",
        "m200_snd_prev" to "",
        "m200_snd_select" to "",
        "m200_snd_longpress" to "",
        "m200_snd_error" to "",
        "m200_snd_back" to "",
        "m200_snd_notify" to "",
        "m200_snd_focus" to "",
        "m200_snd_scrollup" to "",
        "m200_snd_scrolldown" to "",
        "m200_snd_pagescroll" to "",
        "m200_snd_dialog" to "",
        "m200_snd_copy" to "",
        "m200_snd_paste" to "",
        "m200_snd_volup" to "",
        "m200_snd_voldown" to "",
        "m200_snd_start" to "",
        "m200_snd_stop" to "",
        "m200_snd_charge" to "",
        "m200_snd_uncharge" to "",
        "m200_snd_batterylow" to "",
        "m200_snd_keyboard" to "",
        "m200_snd_gesture" to "",
        "m200_snd_translate" to "",
    )
    fun load(prefs: SharedPreferences): Map<String, Any> {
        val out = mutableMapOf<String, Any>()
        for ((k, d) in boolDefaults) out[k] = prefs.getBoolean(k, d)
        for ((k, d) in intDefaults) out[k] = prefs.getInt(k, d)
        for ((k, d) in stringDefaults) out[k] = prefs.getString(k, d) ?: d
        out["sound_group"] = prefs.getString("sound_group", "gamelan") ?: "gamelan"
        return out
    }
    fun on(v: Map<String, Any>, key: String): Boolean =
        (v[key] as? Boolean) ?: boolDefaults[key] ?: false
    fun intVal(v: Map<String, Any>, key: String): Int =
        (v[key] as? Number)?.toInt() ?: intDefaults[key] ?: 0
    fun strVal(v: Map<String, Any>, key: String): String =
        (v[key] as? String) ?: stringDefaults[key] ?: ""
    fun navAllowed(v: Map<String, Any>, navId: Int): Boolean =
        on(v, "m200_nav_" + navId)
    fun gestureFor(v: Map<String, Any>, gestureKey: String): String =
        strVal(v, "m200_g_" + gestureKey)
    /** Faktor persen (25..200) untuk konteks ucapan. */
    fun factor(v: Map<String, Any>, kind: String, ctx: String): Float =
        (intVal(v, "m200_" + kind + "_" + ctx).coerceIn(25, 200)) / 100f
    /** Resolusi berkas suara satu kejadian: 'custom', id alat,
     * atau berkas grup. Inilah jalur yang dipakai pratinjau dan
     * umpan balik, jadi baris menu dan bunyinya selalu sama. */
    fun resolveSoundFile(v: Map<String, Any>, event: String): String {
        val override = strVal(v, "m200_snd_" + event)
        if (override == "custom") return "custom"
        if (override.isNotEmpty()) return override
        val group = (v["sound_group"] as? String) ?: "gamelan"
        return SoundGroups.fileFor(group, event)
    }
    fun soundEnabled(v: Map<String, Any>, event: String): Boolean =
        on(v, "m200_sndon_" + event)
    fun processText(raw: String, v: Map<String, Any>): String {
        var t = raw
        if (on(v, "m200_x_spaces")) t = t.replace(Regex(" +"), " ")
        if (on(v, "m200_x_newline")) t = t.replace("\n", " baris baru ")
        if (on(v, "m200_x_url")) t = t.replace(Regex("(https?://|www\\.)\\S+"), "tautan web")
        if (on(v, "m200_x_email")) t = t.replace("@", " at ")
        if (on(v, "m200_x_hashtag")) t = t.replace(Regex("#(\\w+)"), "tagar $1")
        if (on(v, "m200_x_mention")) t = t.replace(Regex("@(\\w+)"), "sebutan $1")
        if (on(v, "m200_x_money")) t = t.replace(Regex("Rp\\s?([\\d.]+)"), "$1 rupiah")
        if (on(v, "m200_x_percent")) t = t.replace("%", " persen")
        if (on(v, "m200_x_date")) t = t.replace(Regex("(\\d{1,2})/(\\d{1,2})/(\\d{4})"), "tanggal $1 bulan $2 tahun $3")
        if (on(v, "m200_x_time")) t = t.replace(Regex("(\\d{1,2}):(\\d{2})"), "pukul $1 $2")
        if (on(v, "m200_x_abbrev")) {
            val map = mapOf("yg" to "yang", "dg" to "dengan", "utk" to "untuk", "krn" to "karena", "tsb" to "tersebut", "dll" to "dan lain lain", "dst" to "dan seterusnya", "sbb" to "sebagai berikut", "dr" to "dari", "pd" to "pada")
            for ((a, b) in map) t = t.replace(Regex("(?i)\\b" + Regex.escape(a) + "\\b"), b)
        }
        if (on(v, "m200_x_phone")) t = spellDigitsInPhones(t)
        if (on(v, "m200_x_bracket")) { t = t.replace("(", " kurung buka ").replace(")", " kurung tutup ") }
        if (on(v, "m200_x_quote")) t = t.replace("\"", " kutip ")
        if (on(v, "m200_x_slash")) t = t.replace("/", " garis miring ")
        if (on(v, "m200_x_dot")) t = t.replace("...", " titik titik titik ")
        if (on(v, "m200_x_capital")) t = t.replace(Regex("\\b[A-Z]{2,}\\b")) { "kapital " + it.value }
        if (on(v, "m200_x_punct")) { t = t.replace(";", " titik koma ").replace(":", " titik dua ").replace("!", " tanda seru ").replace("?", " tanda tanya ") }
        val comma = intVal(v, "m200_x_comma_pause")
        if (comma == 1) t = t.replace(", ", ", . ")
        if (comma == 2) t = t.replace(", ", ", . . ")
        if (on(v, "m200_x_emoji_strip")) t = stripEmoji(t)
        else if (on(v, "m200_x_emoji_name")) t = nameEmoji(t)
        if (on(v, "m200_x_digits")) t = spellAllDigits(t)
        val max = intVal(v, "m200_x_maxchars")
        if (max > 0 && t.length > max) t = t.take(max) + " dan seterusnya"
        if (on(v, "m200_x_repeat_long") && t.length > 300) t = t + " " + t
        return t
    }
    private val digitWords = mapOf('0' to "nol", '1' to "satu", '2' to "dua", '3' to "tiga", '4' to "empat", '5' to "lima", '6' to "enam", '7' to "tujuh", '8' to "delapan", '9' to "sembilan")
    fun spellAllDigits(t: String): String = t.map { c -> digitWords[c]?.let { " $it " } ?: c.toString() }.joinToString("").replace(Regex(" +"), " ")
    fun spellDigitsInPhones(t: String): String =
        t.replace(Regex("0\\d{8,}")) { m -> m.value.map { c -> digitWords[c] ?: c.toString() }.joinToString(" ") }
    fun stripEmoji(t: String): String =
        t.replace(Regex("[\\uD83C-\\uDBFF\\uDC00-\\uDFFF\\u2600-\\u27BF]"), "")
    fun nameEmoji(t: String): String = t
        .replace("\uD83D\uDE00", " wajah tersenyum ")
        .replace("\u2764\uFE0F", " hati ").replace("\u2764", " hati ")
        .replace("\uD83D\uDC4D", " jempol ")
}
