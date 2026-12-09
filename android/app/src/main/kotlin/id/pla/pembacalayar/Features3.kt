package id.pla.pembacalayar

import android.content.SharedPreferences

/** Mesin 150 fitur ronde 3: memuat nilai dari SharedPreferences
 * (kunci f3_*) dan MEMAKAINYA: profil per aplikasi, keputusan
 * notifikasi, pemecah kode verifikasi, format angka/uang/tanggal/
 * waktu, ejaan fonetik, perluasan singkatan, info elemen, baterai,
 * profil jam, dan riwayat. Murni kecuali load(). */
object Features3 {
    val boolDefaults: Map<String, Boolean> = mapOf(
        "f3_app_rules_on" to true,
        "f3_otp_on" to true,
        "f3_otp_digits" to true,
        "f3_notif_summary_on" to false,
        "f3_notif_title_only" to false,
        "f3_notif_body_only" to false,
        "f3_notif_sender_on" to true,
        "f3_notif_group_on" to false,
        "f3_notif_repeat_last" to true,
        "f3_notif_night_quiet" to false,
        "f3_phonetic_on" to false,
        "f3_phonetic_capital" to true,
        "f3_num_thousand" to true,
        "f3_money_decimal" to false,
        "f3_percent_decimal" to true,
        "f3_abbrev_on" to true,
        "f3_emoji_full" to true,
        "f3_emoji_tone" to false,
        "f3_skip_links" to false,
        "f3_link_short" to true,
        "f3_roman_on" to true,
        "f3_fraction_on" to true,
        "f3_unit_on" to true,
        "f3_caps_word" to false,
        "f3_spell_mixed" to false,
        "f3_repeat_word" to false,
        "f3_bracket_skip" to false,
        "f3_quote_read" to true,
        "f3_url_domain" to true,
        "f3_email_spell" to false,
        "f3_leading_zero" to true,
        "f3_power_on" to true,
        "f3_bookmark_on" to true,
        "f3_resume_on" to true,
        "f3_search_jump" to true,
        "f3_count_focus" to false,
        "f3_article_mode" to false,
        "f3_table_header" to true,
        "f3_scroll_smooth" to false,
        "f3_skip_ads" to true,
        "f3_skip_images" to false,
        "f3_read_hidden" to false,
        "f3_repeat_line" to false,
        "f3_read_from_focus" to true,
        "f3_stop_at_link" to false,
        "f3_list_compact" to false,
        "f3_read_code" to false,
        "f3_word_highlight" to false,
        "f3_auto_repeat_focus" to false,
        "f3_batt_remind_on" to true,
        "f3_full_remind_on" to true,
        "f3_pocket_mode" to false,
        "f3_pocket_sensor" to true,
        "f3_gesture_lock" to false,
        "f3_announce_volume" to true,
        "f3_announce_ringer" to true,
        "f3_announce_rotate" to false,
        "f3_announce_network" to false,
        "f3_announce_headset" to true,
        "f3_profile_time_on" to false,
        "f3_dnd_on" to false,
        "f3_dnd_block_notif" to true,
        "f3_profile_app_auto" to true,
        "f3_schedule_read_on" to false,
        "f3_weekend_quiet" to false,
        "f3_screen_off_mute" to false,
        "f3_lang_detect" to true,
        "f3_spell_en_phonetic" to false,
        "f3_num_en_words" to false,
        "f3_mixed_voice" to false,
        "f3_abbrev_en" to true,
        "f3_lang_caps" to false,
        "f3_arabic_on" to true,
        "f3_latin_spell" to false,
        "f3_accent_on" to false,
        "f3_history_on" to true,
        "f3_history_copy_last" to false,
        "f3_bookmark_time" to true,
        "f3_last_count_on" to false,
        "f3_hourly_on" to false,
        "f3_notif_repeat_gesture" to true,
        "f3_bookmark_auto" to true,
        "f3_bookmark_restore" to true,
        "f3_daily_summary" to false,
    )
    val intDefaults: Map<String, Int> = mapOf(
        "f3_app_rate" to 100,
        "f3_app_pitch" to 100,
        "f3_app_vol" to 100,
        "f3_otp_repeat" to 1,
        "f3_notif_summary_min" to 30,
        "f3_notif_max" to 200,
        "f3_phone_group" to 3,
        "f3_pause_comma" to 1,
        "f3_pause_period" to 2,
        "f3_pause_line" to 1,
        "f3_scroll_lines" to 3,
        "f3_scroll_speed" to 300,
        "f3_elem_pause" to 0,
        "f3_list_max" to 20,
        "f3_word_chars" to 0,
        "f3_sentence_max" to 0,
        "f3_auto_repeat_sec" to 5,
        "f3_batt_threshold" to 20,
        "f3_full_threshold" to 100,
        "f3_batt_repeat_min" to 10,
        "f3_profile_start" to 22,
        "f3_profile_end" to 6,
        "f3_profile_rate" to 80,
        "f3_profile_vol" to 60,
        "f3_dnd_start" to 22,
        "f3_dnd_end" to 6,
        "f3_schedule_min" to 60,
        "f3_rate_id" to 100,
        "f3_rate_en" to 90,
        "f3_rate_mixed" to 100,
        "f3_pitch_id" to 100,
        "f3_pitch_en" to 100,
        "f3_history_max" to 20,
        "f3_notif_history_max" to 10,
    )
    val stringDefaults: Map<String, String> = mapOf(
        "f3_app_rules" to "",
        "f3_app_exclude" to "",
        "f3_app_mode" to "ikut",
        "f3_app_ctx" to "utama",
        "f3_app_lang" to "ikut",
        "f3_app_dict" to "",
        "f3_app_focus" to "",
        "f3_app_order" to "biasa",
        "f3_notif_rules" to "",
        "f3_notif_silent_pkgs" to "",
        "f3_notif_skip_pkgs" to "",
        "f3_notif_keywords" to "",
        "f3_contact_voice" to "",
        "f3_notif_priority" to "semua",
        "f3_num_decimal" to "koma",
        "f3_money_format" to "penuh",
        "f3_abbrev_extra" to "",
        "f3_time_format" to "24",
        "f3_date_format" to "kata",
        "f3_symbol_names" to "",
        "f3_search_last" to "",
        "f3_pos_format" to "dari",
        "f3_read_order" to "biasa",
        "f3_table_mode" to "baris",
        "f3_first_focus" to "pertama",
        "f3_read_dir" to "maju",
        "f3_gesture_code" to "",
        "f3_dnd_allow" to "",
        "f3_profile_name" to "",
        "f3_dict_priority" to "umum",
        "f3_foreign_terms" to "",
        "f3_history_search" to "",
    )
    fun load(prefs: SharedPreferences): Map<String, Any> {
        val out = mutableMapOf<String, Any>()
        for ((k, d) in boolDefaults) out[k] = prefs.getBoolean(k, d)
        for ((k, d) in intDefaults) out[k] = prefs.getInt(k, d)
        for ((k, d) in stringDefaults) out[k] = prefs.getString(k, d) ?: d
        return out
    }
    fun on(v: Map<String, Any>, key: String): Boolean =
        (v[key] as? Boolean) ?: boolDefaults[key] ?: false
    fun intVal(v: Map<String, Any>, key: String): Int =
        (v[key] as? Number)?.toInt() ?: intDefaults[key] ?: 0
    fun strVal(v: Map<String, Any>, key: String): String =
        (v[key] as? String) ?: stringDefaults[key] ?: ""

    // ---------- umum ----------
    fun inWindow(hour: Int, start: Int, end: Int): Boolean {
        if (start == end) return true
        return if (start < end) hour in start until end
        else hour >= start || hour < end
    }
    fun csv(text: String): List<String> =
        text.split(",").map { it.trim().lowercase() }.filter { it.isNotEmpty() }
    /** Baris "a|b|c" dipisah titik koma. */
    fun rows(text: String): List<List<String>> =
        text.split(";").map { it.trim() }.filter { it.isNotEmpty() }
            .map { row -> row.split("|").map { it.trim() } }

    // ---------- profil per aplikasi ----------
    /** Profil efektif satu paket: aturan tertulis menang, lalu
     * nilai cadangan f3_app_*. */
    fun profileForPackage(v: Map<String, Any>, pkg: String): Map<String, String> {
        val base = mutableMapOf(
            "rate" to intVal(v, "f3_app_rate").toString(),
            "pitch" to intVal(v, "f3_app_pitch").toString(),
            "vol" to intVal(v, "f3_app_vol").toString(),
            "mode" to strVal(v, "f3_app_mode"),
            "ctx" to strVal(v, "f3_app_ctx"),
            "lang" to strVal(v, "f3_app_lang"),
            "focus" to "",
            "order" to strVal(v, "f3_app_order"),
        )
        val rulesOn = on(v, "f3_app_rules_on")
        val auto = on(v, "f3_profile_app_auto")
        if (rulesOn && pkg.isNotBlank()) {
            for (r in rows(strVal(v, "f3_app_rules"))) {
                if (r.isNotEmpty() && r[0].equals(pkg, ignoreCase = true)) {
                    if (r.size > 1 && r[1].isNotBlank()) base["rate"] = r[1]
                    if (r.size > 2 && r[2].isNotBlank()) base["pitch"] = r[2]
                    if (r.size > 3 && r[3].isNotBlank()) base["mode"] = r[3]
                }
            }
        }
        if (auto && pkg.isNotBlank()) {
            for (r in rows(strVal(v, "f3_app_focus"))) {
                if (r.size > 1 && r[0].equals(pkg, ignoreCase = true)) {
                    base["focus"] = r[1]
                }
            }
        }
        return base
    }
    fun excluded(v: Map<String, Any>, pkg: String): Boolean =
        pkg.isNotBlank() && csv(strVal(v, "f3_app_exclude"))
            .any { it.equals(pkg, ignoreCase = true) }
    fun factorForPackage(v: Map<String, Any>, pkg: String, kind: String): Float {
        if (excluded(v, pkg)) return 1f
        val p = profileForPackage(v, pkg)
        val raw = when (kind) {
            "rate" -> p["rate"]
            "pitch" -> p["pitch"]
            else -> p["vol"]
        }?.toIntOrNull() ?: 100
        return raw.coerceIn(10, 300) / 100f
    }
    fun focusLabelForPackage(v: Map<String, Any>, pkg: String): String =
        profileForPackage(v, pkg)["focus"] ?: ""
    fun orderForPackage(v: Map<String, Any>, pkg: String): String =
        profileForPackage(v, pkg)["order"] ?: "biasa"
    /** Terapkan kamus satu paket (paket|kata|bacaan). */
    fun applyAppDict(v: Map<String, Any>, pkg: String, text: String): String {
        var t = text
        for (r in rows(strVal(v, "f3_app_dict"))) {
            if (r.size > 2 && r[0].equals(pkg, ignoreCase = true) &&
                r[1].isNotEmpty()
            ) {
                t = t.replace(Regex("(?i)\\b" + Regex.escape(r[1]) + "\\b"), r[2])
            }
        }
        return t
    }
    fun applyPairs(text: String, pairsText: String): String {
        var t = text
        for (r in rows(pairsText)) {
            if (r.size > 1 && r[0].isNotEmpty()) {
                t = t.replace(Regex("(?i)\\b" + Regex.escape(r[0]) + "\\b"), r[1])
            }
        }
        return t
    }

    // ---------- jangan ganggu + profil jam ----------
    fun isDnd(v: Map<String, Any>, hour: Int): Boolean =
        on(v, "f3_dnd_on") && inWindow(hour, intVal(v, "f3_dnd_start"), intVal(v, "f3_dnd_end"))
    fun isNightProfile(v: Map<String, Any>, hour: Int): Boolean =
        on(v, "f3_profile_time_on") &&
            inWindow(hour, intVal(v, "f3_profile_start"), intVal(v, "f3_profile_end"))
    fun profileFactor(v: Map<String, Any>, hour: Int, kind: String): Float {
        if (!isNightProfile(v, hour)) return 1f
        val raw = if (kind == "vol") intVal(v, "f3_profile_vol") else intVal(v, "f3_profile_rate")
        return raw.coerceIn(5, 300) / 100f
    }
    fun profileLabel(v: Map<String, Any>, hour: Int): String {
        val name = strVal(v, "f3_profile_name")
        if (name.isNotBlank()) return name
        return if (isNightProfile(v, hour)) "Malam" else "Umum"
    }

    // ---------- notifikasi ----------
    /** Keputusan: "baca", "lewati", atau "diam" (simpan saja). */
    fun notifDecision(
        v: Map<String, Any>, pkg: String, body: String, hour: Int, dayOfWeek: Int,
    ): String {
        if (excluded(v, pkg)) return "lewati"
        for (r in rows(strVal(v, "f3_notif_rules"))) {
            if (r.size > 1 && r[0].equals(pkg, ignoreCase = true)) {
                return when (r[1].lowercase()) {
                    "lewati" -> "lewati"
                    "diam" -> "diam"
                    else -> "baca"
                }
            }
        }
        if (csv(strVal(v, "f3_notif_skip_pkgs")).any { it.equals(pkg, ignoreCase = true) }) {
            return "lewati"
        }
        if (csv(strVal(v, "f3_notif_silent_pkgs")).any { it.equals(pkg, ignoreCase = true) }) {
            return "diam"
        }
        if (isDnd(v, hour) && on(v, "f3_dnd_block_notif")) {
            val allow = csv(strVal(v, "f3_dnd_allow"))
            if (!allow.any { it.equals(pkg, ignoreCase = true) }) return "diam"
        }
        if (on(v, "f3_notif_night_quiet") && isNightProfile(v, hour)) return "diam"
        if (on(v, "f3_weekend_quiet") && (dayOfWeek == 1 || dayOfWeek == 7)) return "diam"
        val keywords = csv(strVal(v, "f3_notif_keywords"))
        if (keywords.isNotEmpty()) {
            val lower = body.lowercase()
            if (keywords.none { lower.contains(it) }) return "lewati"
        }
        if (strVal(v, "f3_notif_priority") == "penting") {
            val lower = body.lowercase()
            val marks = listOf("penting", "darurat", "kode", "verifikasi", "otp", "jatuh tempo")
            if (marks.none { lower.contains(it) }) return "lewati"
        }
        return "baca"
    }
    /** Bentuk teks notifikasi yang diucapkan. */
    fun notifText(v: Map<String, Any>, title: String, body: String): String {
        var t = when {
            on(v, "f3_notif_title_only") -> title
            on(v, "f3_notif_body_only") -> body
            else -> listOf(title, body).filter { it.isNotBlank() }.joinToString(". ")
        }
        if (!on(v, "f3_notif_sender_on")) {
            // Tanpa pengirim: buang judul (pengirim) dari gabungan.
            t = if (on(v, "f3_notif_title_only")) "" else body
        }
        if (on(v, "f3_notif_group_on")) {
            val g = title.substringAfter("@", "").trim()
            if (g.isNotEmpty() && g != title) t = "Grup $g. $t"
        }
        val max = intVal(v, "f3_notif_max")
        if (max > 0 && t.length > max) t = t.take(max) + " dan seterusnya"
        return t
    }
    fun contactCtx(v: Map<String, Any>, sender: String): String {
        for (r in rows(strVal(v, "f3_contact_voice"))) {
            if (r.size > 1 && sender.contains(r[0], ignoreCase = true)) return r[1]
        }
        return "notif"
    }
    fun summaryDue(v: Map<String, Any>, minutesSince: Int): Boolean =
        on(v, "f3_notif_summary_on") && minutesSince >= intVal(v, "f3_notif_summary_min")
    fun scheduleDue(v: Map<String, Any>, minutesSince: Int): Boolean =
        on(v, "f3_schedule_read_on") && minutesSince >= intVal(v, "f3_schedule_min")
    fun notifRepeatEnabled(v: Map<String, Any>): Boolean = on(v, "f3_notif_repeat_last")

    // ---------- kode verifikasi ----------
    fun extractOtp(text: String): String? {
        val lower = text.lowercase()
        val marks = listOf("kode", "otp", "verifikasi", "pin", "sandi sekali")
        val codes = Regex("\\b\\d{4,8}\\b").findAll(text).toList()
        if (codes.isEmpty()) return null
        for (c in codes) {
            val from = (c.range.first - 40).coerceAtLeast(0)
            val to = (c.range.last + 20).coerceAtMost(lower.length)
            val near = lower.substring(from, to)
            if (marks.any { near.contains(it) }) return c.value
        }
        return codes.firstOrNull { it.value.length == 6 }?.value
    }
    fun otpSpeech(v: Map<String, Any>, text: String): String? {
        if (!on(v, "f3_otp_on")) return null
        val code = extractOtp(text) ?: return null
        val spoken = if (on(v, "f3_otp_digits")) {
            code.map { it.toString() }.joinToString(" ")
        } else {
            code
        }
        val once = "Kode verifikasi $spoken"
        val times = intVal(v, "f3_otp_repeat").coerceIn(1, 3)
        return List(times) { once }.joinToString(". ")
    }

    // ---------- angka ----------
    private val satuan = listOf("", "satu", "dua", "tiga", "empat", "lima", "enam", "tujuh", "delapan", "sembilan")
    fun terbilang(n: Long): String {
        if (n < 0) return "minus " + terbilang(-n)
        if (n < 10) return if (n == 0L) "nol" else satuan[n.toInt()]
        if (n == 10L) return "sepuluh"
        if (n == 11L) return "sebelas"
        if (n < 20) return satuan[(n - 10).toInt()] + " belas"
        if (n < 100) return satuan[(n / 10).toInt()] + " puluh" +
            if (n % 10 > 0) " " + satuan[(n % 10).toInt()] else ""
        if (n < 200) return "seratus" + if (n % 100 > 0) " " + terbilang(n % 100) else ""
        if (n < 1000) return satuan[(n / 100).toInt()] + " ratus" +
            if (n % 100 > 0) " " + terbilang(n % 100) else ""
        if (n < 2000) return "seribu" + if (n % 1000 > 0) " " + terbilang(n % 1000) else ""
        if (n < 1_000_000) return terbilang(n / 1000) + " ribu" +
            if (n % 1000 > 0) " " + terbilang(n % 1000) else ""
        if (n < 1_000_000_000) return terbilang(n / 1_000_000) + " juta" +
            if (n % 1_000_000 > 0) " " + terbilang(n % 1_000_000) else ""
        if (n < 1_000_000_000_000) return terbilang(n / 1_000_000_000) + " miliar" +
            if (n % 1_000_000_000 > 0) " " + terbilang(n % 1_000_000_000) else ""
        return terbilang(n / 1_000_000_000_000) + " triliun" +
            if (n % 1_000_000_000_000 > 0) " " + terbilang(n % 1_000_000_000_000) else ""
    }
    private val enSmall = listOf("zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen")
    private val enTens = listOf("", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety")
    fun terbilangEn(n: Long): String {
        if (n < 0) return "minus " + terbilangEn(-n)
        if (n < 20) return enSmall[n.toInt()]
        if (n < 100) return enTens[(n / 10).toInt()] +
            if (n % 10 > 0) " " + enSmall[(n % 10).toInt()] else ""
        if (n < 1000) return enSmall[(n / 100).toInt()] + " hundred" +
            if (n % 100 > 0) " " + terbilangEn(n % 100) else ""
        if (n < 1_000_000) return terbilangEn(n / 1000) + " thousand" +
            if (n % 1000 > 0) " " + terbilangEn(n % 1000) else ""
        return n.toString()
    }
    fun groupDigits(text: String, group: Int): String {
        val digits = text.filter { it.isDigit() }
        if (digits.length < 5) return text
        return digits.chunked(group.coerceIn(2, 5)).joinToString(" ")
    }

    // ---------- bahasa ----------
    private val idWords = setOf("yang", "dan", "di", "ke", "dari", "untuk", "dengan", "ini", "itu", "tidak", "ada", "saya", "anda", "pada", "dalam", "akan", "bisa", "hari", "orang", "sudah")
    private val enWords = setOf("the", "and", "of", "to", "in", "is", "you", "that", "it", "for", "on", "are", "with", "this", "will", "your", "from", "have", "not", "day")
    fun detectLang(text: String): String {
        val words = text.lowercase().split(Regex("[^a-z]+")).filter { it.isNotEmpty() }
        if (words.isEmpty()) return "none"
        val id = words.count { it in idWords }
        val en = words.count { it in enWords }
        if (id > 0 && en > 0) return "mixed"
        if (en > id) return "en"
        if (id > 0) return "id"
        return "none"
    }
    fun languageFactor(v: Map<String, Any>, text: String, kind: String): Float {
        if (!on(v, "f3_lang_detect")) return 1f
        val lang = detectLang(text)
        val key = when (kind) {
            "pitch" -> when (lang) {
                "en" -> "f3_pitch_en"
                else -> "f3_pitch_id"
            }
            else -> when (lang) {
                "en" -> "f3_rate_en"
                "mixed" -> "f3_rate_mixed"
                else -> "f3_rate_id"
            }
        }
        return intVal(v, key).coerceIn(10, 300) / 100f
    }
    fun contextFor(v: Map<String, Any>, text: String, base: String): String {
        if (on(v, "f3_mixed_voice") && detectLang(text) == "mixed") return "obrolan"
        return base
    }

    // ---------- ejaan fonetik ----------
    private val phoneticId = mapOf(
        'a' to "alfa", 'b' to "bravo", 'c' to "carli", 'd' to "delta", 'e' to "eko",
        'f' to "foksrot", 'g' to "golf", 'h' to "hotel", 'i' to "india", 'j' to "juli",
        'k' to "kilo", 'l' to "lima", 'm' to "mike", 'n' to "november", 'o' to "oscar",
        'p' to "papa", 'q' to "quebec", 'r' to "romeo", 's' to "sierra", 't' to "tango",
        'u' to "uniform", 'v' to "victor", 'w' to "wiski", 'x' to "xray", 'y' to "yankee",
        'z' to "zulu",
    )
    private val phoneticEn = phoneticId + mapOf('c' to "charlie", 'e' to "echo", 'j' to "juliett", 'w' to "whiskey")
    fun spellWord(v: Map<String, Any>, word: String, english: Boolean = false): String {
        val usePhonetic = on(v, "f3_phonetic_on") || (english && on(v, "f3_spell_en_phonetic"))
        val table = if (english) phoneticEn else phoneticId
        return word.map { c ->
            when {
                c.isDigit() -> terbilang(c.toString().toLong())
                usePhonetic && c.lowercaseChar() in table -> {
                    val name = table[c.lowercaseChar()]!!
                    if (c.isUpperCase() && on(v, "f3_phonetic_capital")) "kapital $name" else name
                }
                else -> c.toString()
            }
        }.joinToString(" ")
    }
    fun spellLetters(word: String): String =
        word.map { it.toString() }.joinToString(" ")

    // ---------- tanggal / waktu ----------
    private val monthNames = listOf("", "januari", "februari", "maret", "april", "mei", "juni", "juli", "agustus", "september", "oktober", "november", "desember")
    private val dayNames = listOf("minggu", "senin", "selasa", "rabu", "kamis", "jumat", "sabtu")
    fun dayOfWeekName(d: Int, m: Int, y: Int): String {
        val t = intArrayOf(0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4)
        val yy = if (m < 3) y - 1 else y
        val w = (yy + yy / 4 - yy / 100 + yy / 400 + t[m - 1] + d) % 7
        return dayNames[w]
    }
    fun formatTime(v: Map<String, Any>, hour: Int, minute: Int): String {
        val mm = minute.toString().padStart(2, '0')
        return when (strVal(v, "f3_time_format")) {
            "12" -> {
                val part = when {
                    hour < 11 -> "pagi"
                    hour < 15 -> "siang"
                    hour < 19 -> "sore"
                    else -> "malam"
                }
                val h12 = if (hour % 12 == 0) 12 else hour % 12
                "pukul $h12 $mm $part"
            }
            "kata" -> "pukul " + terbilang(hour.toLong()) +
                if (minute > 0) " lewat " + terbilang(minute.toLong()) else ""
            else -> "pukul $hour $mm"
        }
    }
    fun formatDate(v: Map<String, Any>, d: Int, m: Int, y: Int): String {
        return when (strVal(v, "f3_date_format")) {
            "angka" -> "tanggal $d $m $y"
            "lengkap" -> dayOfWeekName(d, m, y) + ", tanggal $d " +
                monthNames[m.coerceIn(1, 12)] + " $y"
            else -> "tanggal $d " + monthNames[m.coerceIn(1, 12)] + " $y"
        }
    }

    // ---------- romawi ----------
    private val romanMap = mapOf(
        "I" to 1, "II" to 2, "III" to 3, "IV" to 4, "V" to 5, "VI" to 6,
        "VII" to 7, "VIII" to 8, "IX" to 9, "X" to 10, "XI" to 11, "XII" to 12,
        "XIII" to 13, "XIV" to 14, "XV" to 15, "XVI" to 16, "XVII" to 17,
        "XVIII" to 18, "XIX" to 19, "XX" to 20,
    )
    fun romanValue(token: String): Int? = romanMap[token]

    // ---------- pemrosesan teks utama ----------
    fun processText(raw: String, v: Map<String, Any>, pkg: String = ""): String {
        var t = raw
        val lang = detectLang(t)
        // Kamus: urutan menurut f3_dict_priority.
        if (strVal(v, "f3_dict_priority") == "aplikasi") {
            t = applyAppDict(v, pkg, t)
            t = applyPairs(t, strVal(v, "f3_foreign_terms"))
        } else {
            t = applyPairs(t, strVal(v, "f3_foreign_terms"))
            t = applyAppDict(v, pkg, t)
        }
        // Simbol buatan.
        for (r in rows(strVal(v, "f3_symbol_names"))) {
            if (r.size > 1 && r[0].isNotEmpty()) t = t.replace(r[0], " " + r[1] + " ")
        }
        // Kurung dan kutip.
        if (on(v, "f3_bracket_skip")) {
            t = t.replace(Regex("\\([^)]*\\)"), " ")
        }
        if (!on(v, "f3_quote_read")) {
            t = t.replace(Regex("\"[^\"]*\""), " ")
        }
        // Tautan.
        val urlRe = Regex("https?://\\S+|www\\.\\S+")
        if (on(v, "f3_skip_links")) {
            t = t.replace(urlRe, " ")
        } else if (on(v, "f3_url_domain")) {
            t = t.replace(urlRe) { m ->
                m.value.removePrefix("https://").removePrefix("http://")
                    .removePrefix("www.").substringBefore("/")
            }
        } else if (on(v, "f3_link_short")) {
            t = t.replace(urlRe) { m -> if (m.value.length > 30) "tautan" else m.value }
        }
        // Surel dieja.
        if (on(v, "f3_email_spell")) {
            t = t.replace(Regex("[\\w.]+@[\\w.]+")) { m ->
                m.value.replace("@", " at ").replace(".", " dot ")
            }
        }
        // Telepon berkelompok.
        val group = intVal(v, "f3_phone_group")
        t = t.replace(Regex("0\\d{8,}")) { m -> groupDigits(m.value, group) }
        // Waktu. Titik hanya untuk jam bila tidak diikuti digit
        // atau titik lain (supaya 1.500.000 tidak terbaca jam).
        t = t.replace(Regex("\\b(\\d{1,2}):(\\d{2})\\b")) { m ->
            formatTime(v, m.groupValues[1].toInt(), m.groupValues[2].toInt())
        }
        t = t.replace(Regex("\\b(\\d{1,2})\\.(\\d{2})(?![\\d.])")) { m ->
            formatTime(v, m.groupValues[1].toInt(), m.groupValues[2].toInt())
        }
        // Tanggal.
        t = t.replace(Regex("\\b(\\d{1,2})[/-](\\d{1,2})[/-](\\d{4})\\b")) { m ->
            formatDate(v, m.groupValues[1].toInt(), m.groupValues[2].toInt(), m.groupValues[3].toInt())
        }
        // Romawi.
        if (on(v, "f3_roman_on")) {
            t = t.replace(Regex("\\b(XVIII|XVII|XVI|XIX|XIII|XIV|XV|XX|XII|IV|IX|VIII|VII|VI|III|II|XI|X|V)\\b")) { m ->
                romanValue(m.value)?.toString() ?: m.value
            }
        }
        // Pecahan dan pangkat (sebelum satuan/angka).
        if (on(v, "f3_fraction_on")) {
            t = t.replace(Regex("\\b(\\d+)/(\\d+)\\b")) { m ->
                m.groupValues[1] + " per " + m.groupValues[2]
            }
        }
        if (on(v, "f3_power_on")) {
            t = t.replace(Regex("(\\d+)\\^(\\d+)")) { m ->
                m.groupValues[1] + " pangkat " + m.groupValues[2]
            }
        }
        // Satuan ukur.
        if (on(v, "f3_unit_on")) {
            val units = mapOf(
                "km/jam" to "kilometer per jam", "km" to "kilometer",
                "cm" to "sentimeter", "mm" to "milimeter", "kg" to "kilogram",
                "gr" to "gram", "mg" to "miligram", "ml" to "mililiter",
                "lt" to "liter", "m" to "meter", "l" to "liter",
            )
            t = t.replace(Regex("(\\d+)\\s?(km/jam|km|cm|mm|kg|gr|mg|ml|lt|m|l)\\b")) { m ->
                m.groupValues[1] + " " + (units[m.groupValues[2]] ?: m.groupValues[2])
            }
        }
        // Nol di awal angka: dibuang bila dimatikan.
        if (!on(v, "f3_leading_zero")) {
            t = t.replace(Regex("\\b0+(\\d)"), "$1")
        }
        // Uang.
        t = t.replace(Regex("Rp\\s?([\\d.]+)(?:,(\\d{2}))?")) { m ->
            val amount = m.groupValues[1].replace(".", "").toLongOrNull() ?: 0L
            val sen = m.groupValues[2]
            when (strVal(v, "f3_money_format")) {
                "singkat" -> "Rp " + m.groupValues[1]
                "angka" -> m.groupValues[1]
                else -> terbilang(amount) + " rupiah" +
                    if (on(v, "f3_money_decimal") && sen.isNotEmpty() && sen != "00") {
                        " " + terbilang(sen.toLong()) + " sen"
                    } else {
                        ""
                    }
            }
        }
        // Persen.
        t = t.replace(Regex("(\\d+)(?:,(\\d+))?\\s?%")) { m ->
            val whole = m.groupValues[1]
            val dec = m.groupValues[2]
            if (on(v, "f3_percent_decimal") && dec.isNotEmpty()) {
                "$whole koma $dec persen"
            } else {
                "$whole persen"
            }
        }
        // Angka desimal lalu angka besar.
        val decWord = if (strVal(v, "f3_num_decimal") == "titik") "titik" else "koma"
        t = t.replace(Regex("\\b(\\d+),(\\d{1,4})\\b|\\b(\\d+)\\.(\\d{1,2})\\b")) { m ->
            val g1 = m.groupValues[1].ifEmpty { m.groupValues[3] }
            val g2 = m.groupValues[2].ifEmpty { m.groupValues[4] }
            val whole = g1.toLongOrNull() ?: 0L
            val wholeWords = if (whole >= 1000 && on(v, "f3_num_thousand")) {
                terbilang(whole)
            } else {
                g1
            }
            wholeWords + " " + decWord + " " +
                g2.map { ch -> terbilang((ch - '0').toLong()) }.joinToString(" ")
        }
        if (on(v, "f3_num_en_words") && lang == "en") {
            t = t.replace(Regex("\\b\\d{1,6}\\b")) { m ->
                terbilangEn(m.value.toLongOrNull() ?: 0L)
            }
        } else if (on(v, "f3_num_thousand")) {
            t = t.replace(Regex("\\b\\d{4,}\\b")) { m ->
                val n = m.value.toLongOrNull()
                if (n != null && n !in 1900..2099) terbilang(n) else m.value
            }
        }
        // Singkatan.
        if (on(v, "f3_abbrev_on")) {
            val map = mapOf(
                "sdr" to "saudara", "sdri" to "saudari", "yth" to "yang terhormat",
                "tgl" to "tanggal", "bln" to "bulan", "thn" to "tahun",
                "no" to "nomor", "jl" to "jalan", "gg" to "gang",
                "rt" to "rukun tetangga", "rw" to "rukun warga",
                "kec" to "kecamatan", "kab" to "kabupaten", "prov" to "provinsi",
                "a.n" to "atas nama", "u.p" to "untuk perhatian",
            )
            for ((a, b) in map) {
                t = t.replace(Regex("(?i)\\b" + Regex.escape(a) + "\\b"), b)
            }
            t = applyPairs(t, strVal(v, "f3_abbrev_extra"))
        }
        if (on(v, "f3_abbrev_en") && lang != "id") {
            val mapEn = mapOf(
                "mr" to "mister", "mrs" to "misses", "dr" to "doctor",
                "etc" to "and so on", "vs" to "versus",
            )
            for ((a, b) in mapEn) {
                t = t.replace(Regex("(?i)\\b" + Regex.escape(a) + "\\b"), b)
            }
        }
        // Kata kapital semua dieja.
        if (on(v, "f3_caps_word")) {
            t = t.replace(Regex("\\b[A-Z]{3,}\\b")) { m -> spellLetters(m.value) }
        }
        // Kata campuran huruf-angka dieja.
        if (on(v, "f3_spell_mixed")) {
            t = t.replace(Regex("\\b(?=\\w*[A-Za-z])(?=\\w*\\d)\\w+\\b")) { m ->
                spellLetters(m.value)
            }
        }
        // Kata sangat panjang dieja (latin / ambang huruf).
        val maxChars = intVal(v, "f3_word_chars")
        if (maxChars > 0) {
            t = t.replace(Regex("\\b[A-Za-z]{" + (maxChars + 1) + ",}\\b")) { m ->
                spellWord(v, m.value)
            }
        } else if (on(v, "f3_latin_spell")) {
            t = t.replace(Regex("\\b[A-Za-z]{18,}\\b")) { m -> spellWord(v, m.value) }
        }
        // Huruf arab dibaca namanya.
        if (on(v, "f3_arabic_on")) {
            val arab = mapOf(
                'ا' to " alif ", 'ب' to " ba ", 'ت' to " ta ", 'ث' to " tsa ",
                'ج' to " jim ", 'ح' to " ha ", 'خ' to " kha ", 'د' to " dal ",
                'ذ' to " dzal ", 'ر' to " ra ", 'ز' to " za ", 'س' to " sin ",
                'ش' to " syin ", 'ص' to " shad ", 'ض' to " dhad ", 'ط' to " tha ",
                'ظ' to " zha ", 'ع' to " ain ", 'غ' to " ghain ", 'ف' to " fa ",
                'ق' to " qaf ", 'ك' to " kaf ", 'ل' to " lam ", 'م' to " mim ",
                'ن' to " nun ", 'ه' to " ha ", 'و' to " waw ", 'ي' to " ya ",
            )
            val sb = StringBuilder()
            for (c in t) sb.append(arab[c] ?: c.toString())
            t = sb.toString()
        }
        // Huruf beraksen.
        if (on(v, "f3_accent_on")) {
            val acc = mapOf(
                'é' to "e aksen akut", 'è' to "e aksen berat", 'ê' to "e topi",
                'ñ' to "n tilde", 'ü' to "u titik dua", 'ö' to "o titik dua",
                'ä' to "a titik dua", 'ç' to "c ekor", 'ß' to "es set",
            )
            val sb = StringBuilder()
            for (c in t) sb.append(acc[c] ?: c.toString())
            t = sb.toString()
        }
        // Emoji nama lengkap + nada kulit.
        if (on(v, "f3_emoji_full")) {
            t = nameEmojiFull(t)
        }
        t = if (on(v, "f3_emoji_tone")) {
            t.replace("\uD83C\uDFFB", " nada kulit terang ")
                .replace("\uD83C\uDFFC", " nada kulit sedang terang ")
                .replace("\uD83C\uDFFD", " nada kulit sedang ")
                .replace("\uD83C\uDFFE", " nada kulit sedang gelap ")
                .replace("\uD83C\uDFFF", " nada kulit gelap ")
        } else {
            t.replace(Regex("\uD83C[\uDFFB-\uDFFF]"), "")
        }
        // Kata sama berurutan dibaca sekali.
        if (on(v, "f3_repeat_word")) {
            t = t.replace(Regex("(?i)\\b(\\w+)(\\s+\\1\\b)+"), "$1")
        }
        // Batas kalimat.
        val sMax = intVal(v, "f3_sentence_max")
        if (sMax > 0) {
            val parts = t.split(Regex("(?<=[.!?])\\s+")).filter { it.isNotBlank() }
            if (parts.size > sMax) t = parts.take(sMax).joinToString(" ")
        }
        // Cari di teks fokus: lompat ke kata, tandai kata.
        val query = strVal(v, "f3_search_last")
        if (query.isNotBlank()) {
            val idx = t.lowercase().indexOf(query.lowercase())
            if (idx >= 0 && on(v, "f3_search_jump")) {
                t = t.substring(idx)
            }
            if (on(v, "f3_word_highlight")) {
                t = t.replace(Regex("(?i)" + Regex.escape(query)), "tanda $query tanda")
            }
        }
        // Jeda.
        val commaPause = intVal(v, "f3_pause_comma")
        if (commaPause > 0) t = t.replace(", ", ", " + ". ".repeat(commaPause))
        val periodPause = intVal(v, "f3_pause_period") + intVal(v, "f3_elem_pause")
        if (periodPause > 0) t = t.replace(". ", ". " + ". ".repeat(periodPause))
        val linePause = intVal(v, "f3_pause_line")
        t = if (linePause > 0) {
            t.replace("\n", " " + ". ".repeat(linePause))
        } else {
            t.replace("\n", " ")
        }
        // Nama bahasa diumumkan.
        if (on(v, "f3_lang_caps")) {
            val label = when (lang) {
                "id" -> "Bahasa Indonesia. "
                "en" -> "Bahasa Inggris. "
                "mixed" -> "Bahasa campuran. "
                else -> ""
            }
            if (label.isNotEmpty()) t = label + t
        }
        return t.replace(Regex(" +"), " ").trim()
    }
    fun nameEmojiFull(t: String): String = t
        .replace("\uD83D\uDE00", " wajah tersenyum lebar ")
        .replace("\uD83D\uDE02", " wajah tertawa sampai menangis ")
        .replace("\uD83D\uDE0A", " wajah tersenyum malu ")
        .replace("\uD83D\uDE0D", " wajah tersenyum dengan mata hati ")
        .replace("\uD83D\uDE22", " wajah menangis ")
        .replace("\uD83D\uDE2D", " wajah menangis keras ")
        .replace("\uD83D\uDE31", " wajah terkejut ")
        .replace("\uD83D\uDE4F", " tangan berdoa ")
        .replace("\uD83D\uDC4D", " jempol ke atas ")
        .replace("\uD83D\uDC4E", " jempol ke bawah ")
        .replace("\uD83D\uDC4B", " tangan melambai ")
        .replace("\uD83D\uDC49", " tangan menunjuk ke kanan ")
        .replace("\u2764\uFE0F", " hati merah ").replace("\u2764", " hati merah ")
        .replace("\uD83D\uDD25", " api ")
        .replace("\u2B50", " bintang ")
        .replace("\u2705", " tanda centang hijau ")
        .replace("\u274C", " tanda silang merah ")
        .replace("\u26A0\uFE0F", " tanda peringatan ").replace("\u26A0", " tanda peringatan ")
        .replace("\uD83C\uDF89", " pesta confetti ")
        .replace("\uD83D\uDCCC", " pin penanda ")
        .replace("\uD83D\uDCF1", " telepon genggam ")
        .replace("\uD83D\uDCB0", " kantong uang ")
        .replace("\uD83D\uDE97", " mobil ")
        .replace("\uD83C\uDFE0", " rumah ")
        .replace("\uD83C\uDF7D\uFE0F", " piring dan garpu ").replace("\u2615", " kopi ")

    // ---------- hitung + cari ----------
    fun countWords(text: String): Int =
        text.split(Regex("\\s+")).filter { it.isNotBlank() }.size
    fun countChars(text: String): Int = text.length
    fun findInText(text: String, query: String): Int =
        if (query.isBlank()) -1 else text.lowercase().indexOf(query.lowercase())
    fun withCount(v: Map<String, Any>, text: String): String =
        if (on(v, "f3_last_count_on") && text.isNotBlank()) {
            text + " . " + countWords(text) + " kata"
        } else {
            text
        }
    fun describeSuffix(v: Map<String, Any>, pos: Int, count: Int, text: String): String {
        val parts = mutableListOf<String>()
        if (count > 0 && pos >= 0) {
            val pct = (pos + 1) * 100 / count
            when (strVal(v, "f3_pos_format")) {
                "persen" -> parts.add("Posisi $pct persen")
                "keduanya" -> {
                    parts.add("Item ${pos + 1} dari $count")
                    parts.add("Posisi $pct persen")
                }
                else -> parts.add("Item ${pos + 1} dari $count")
            }
        }
        if (on(v, "f3_count_focus") && text.isNotBlank()) {
            parts.add(countWords(text).toString() + " kata")
            parts.add(countChars(text).toString() + " karakter")
        }
        return parts.joinToString(", ")
    }

    // ---------- navigasi ----------
    fun scrollLines(v: Map<String, Any>): Int = intVal(v, "f3_scroll_lines").coerceIn(1, 10)
    fun scrollSpeedMs(v: Map<String, Any>): Int = intVal(v, "f3_scroll_speed").coerceIn(100, 1000)
    fun scrollSmooth(v: Map<String, Any>): Boolean = on(v, "f3_scroll_smooth")
    fun firstFocusMode(v: Map<String, Any>): String = strVal(v, "f3_first_focus")
    fun skipAds(v: Map<String, Any>): Boolean = on(v, "f3_skip_ads")
    fun skipImages(v: Map<String, Any>): Boolean = on(v, "f3_skip_images")
    fun readHidden(v: Map<String, Any>): Boolean = on(v, "f3_read_hidden")
    fun repeatLine(v: Map<String, Any>): Boolean = on(v, "f3_repeat_line")
    fun readFromFocus(v: Map<String, Any>): Boolean = on(v, "f3_read_from_focus")
    fun stopAtLink(v: Map<String, Any>): Boolean = on(v, "f3_stop_at_link")
    fun listCompact(v: Map<String, Any>): Boolean = on(v, "f3_list_compact")
    fun listMax(v: Map<String, Any>): Int = intVal(v, "f3_list_max").coerceIn(5, 100)
    fun articleMode(v: Map<String, Any>): Boolean = on(v, "f3_article_mode")
    fun tableMode(v: Map<String, Any>): String = strVal(v, "f3_table_mode")
    fun tableHeader(v: Map<String, Any>): Boolean = on(v, "f3_table_header")
    fun readCode(v: Map<String, Any>): Boolean = on(v, "f3_read_code")
    fun readDir(v: Map<String, Any>): String = strVal(v, "f3_read_dir")
    fun readOrder(v: Map<String, Any>): String = strVal(v, "f3_read_order")
    fun autoRepeatOn(v: Map<String, Any>): Boolean = on(v, "f3_auto_repeat_focus")
    fun autoRepeatSec(v: Map<String, Any>): Int = intVal(v, "f3_auto_repeat_sec").coerceIn(2, 30)

    // ---------- baterai + perangkat ----------
    fun batteryMessage(v: Map<String, Any>, level: Int, charging: Boolean): String? {
        if (charging && on(v, "f3_full_remind_on") &&
            level >= intVal(v, "f3_full_threshold")
        ) {
            return "Baterai penuh, $level persen. Charger bisa dicabut."
        }
        if (!charging && on(v, "f3_batt_remind_on") &&
            level in 0..intVal(v, "f3_batt_threshold")
        ) {
            return "Baterai tinggal $level persen."
        }
        return null
    }
    fun battRepeatMin(v: Map<String, Any>): Int = intVal(v, "f3_batt_repeat_min").coerceIn(1, 60)
    fun pocketMuted(v: Map<String, Any>, near: Boolean, screenOn: Boolean): Boolean {
        if (pocketEngaged(v, near, screenOn)) return true
        if (!screenOn && on(v, "f3_screen_off_mute")) return true
        return false
    }
    /** Keadaan saku tersendiri (#98/#99): mode saku hidup DAN pemicunya
     * aktif — sensor kedekatan membaca dekat (bila sensor dipakai),
     * atau layar mati sebagai penanda saku (bila sensor dimatikan). */
    fun pocketEngaged(v: Map<String, Any>, near: Boolean, screenOn: Boolean): Boolean {
        if (!on(v, "f3_pocket_mode")) return false
        return if (on(v, "f3_pocket_sensor")) near else !screenOn
    }
    fun pocketSensorActive(v: Map<String, Any>): Boolean =
        on(v, "f3_pocket_mode") && on(v, "f3_pocket_sensor")
    fun gestureLocked(v: Map<String, Any>): Boolean = on(v, "f3_gesture_lock")
    fun unlockOk(v: Map<String, Any>, attempt: String): Boolean {
        val code = strVal(v, "f3_gesture_code")
        return code.isEmpty() || code == attempt
    }
    fun announceEnabled(v: Map<String, Any>, event: String): Boolean =
        when (event) {
            "volume" -> on(v, "f3_announce_volume")
            "ringer" -> on(v, "f3_announce_ringer")
            "rotate" -> on(v, "f3_announce_rotate")
            "network" -> on(v, "f3_announce_network")
            "headset" -> on(v, "f3_announce_headset")
            else -> true
        }

    // ---------- posisi baca + riwayat ----------
    fun bookmarkEnabled(v: Map<String, Any>): Boolean = on(v, "f3_bookmark_on")
    fun bookmarkAuto(v: Map<String, Any>): Boolean = on(v, "f3_bookmark_auto")
    fun bookmarkRestore(v: Map<String, Any>): Boolean = on(v, "f3_bookmark_restore")
    fun resumeEnabled(v: Map<String, Any>): Boolean = on(v, "f3_resume_on")
    fun bookmarkStamp(v: Map<String, Any>, hour: Int, minute: Int): String =
        if (on(v, "f3_bookmark_time")) formatTime(v, hour, minute) else ""
    fun historyEnabled(v: Map<String, Any>): Boolean = on(v, "f3_history_on")
    fun historyCopyLast(v: Map<String, Any>): Boolean = on(v, "f3_history_copy_last")
    fun addToHistory(list: List<String>, text: String, v: Map<String, Any>): List<String> {
        if (!historyEnabled(v) || text.isBlank()) return list
        val max = intVal(v, "f3_history_max").coerceIn(5, 100)
        return (listOf(text) + list).distinct().take(max)
    }
    fun searchHistory(list: List<String>, v: Map<String, Any>): List<String> {
        val q = strVal(v, "f3_history_search")
        if (q.isBlank()) return list
        return list.filter { it.contains(q, ignoreCase = true) }
    }
    /** Riwayat notifikasi aktif selama batas riwayatnya (#145) > 0. */
    fun notifHistoryEnabled(v: Map<String, Any>): Boolean =
        intVal(v, "f3_notif_history_max") > 0
    fun notifRepeatGesture(v: Map<String, Any>): Boolean = on(v, "f3_notif_repeat_gesture")
    fun addToNotifHistory(list: List<String>, text: String, v: Map<String, Any>): List<String> {
        if (!notifHistoryEnabled(v) || text.isBlank()) return list
        val max = intVal(v, "f3_notif_history_max").coerceIn(3, 50)
        return (listOf(text) + list).distinct().take(max)
    }
    fun dailySummary(v: Map<String, Any>, spoken: Int, notif: Int): String {
        if (!on(v, "f3_daily_summary")) return ""
        return "Ringkasan harian. $spoken ucapan. $notif notifikasi."
    }

    // ---------- pemicu berkala + perangkat (ronde 3B) ----------
    /** Teks ringkasan notifikasi berkala (#17). */
    fun summaryText(notifCount: Int, lastText: String): String {
        if (notifCount <= 0) return ""
        var s = "Ringkasan notifikasi. $notifCount notifikasi masuk " +
            "sejak ringkasan terakhir."
        if (lastText.isNotBlank()) s += " Terakhir: $lastText"
        return s
    }
    /** Teks jadwal baca ringkasan berkala (#118). */
    fun scheduleText(spoken: Int, notif: Int): String =
        "Ringkasan berkala. $spoken ucapan dan $notif notifikasi " +
            "sejak layanan mulai."
    /** Jam berbunyi (#146 baru): teks pengumuman jam tepat. */
    fun hourlyText(v: Map<String, Any>, hour: Int): String =
        "Sekarang " + formatTime(v, hour, 0) + "."
    /** Petakan aksi siaran perangkat ke kunci pengumuman (#102-106). */
    fun announceEventFor(action: String): String? = when (action) {
        "android.media.VOLUME_CHANGED_ACTION",
        "android.media.EXTRA_VOLUME_STREAM_TYPE" -> "volume"
        "android.media.RINGER_MODE_CHANGED" -> "ringer"
        "android.intent.action.HEADSET_PLUG",
        "android.bluetooth.device.action.ACL_CONNECTED" -> "headset"
        "android.net.conn.CONNECTIVITY_CHANGE" -> "network"
        else -> null
    }
    /** Peringkat urutan baca: 0 untuk golongan yang didahulukan. */
    fun orderRank(order: String, kind: String): Int = when (order) {
        "judul" -> if (kind == "judul") 0 else 1
        "tombol" -> if (kind == "tombol") 0 else 1
        "tautan" -> if (kind == "tautan") 0 else 1
        "teks" -> if (kind == "teks") 0 else 1
        else -> 0
    }
    /** Urutan efektif: urutan per aplikasi (#12) menang atas urutan
     * baca umum (#69) bila bukan "biasa". */
    fun effectiveOrder(v: Map<String, Any>, pkg: String): String {
        val perApp = orderForPackage(v, pkg)
        return if (perApp != "biasa") perApp else readOrder(v)
    }
    /** Indeks fokus awal (#76) dari daftar golongan elemen. */
    fun firstFocusIndex(mode: String, kinds: List<String>): Int {
        if (kinds.isEmpty()) return -1
        return when (mode) {
            "terakhir" -> kinds.size - 1
            "judul" -> kinds.indexOf("judul").takeIf { it >= 0 } ?: 0
            "tombol" -> kinds.indexOf("tombol").takeIf { it >= 0 } ?: 0
            else -> 0
        }
    }
    /** Elemen mirip iklan (#77): kelas tampilan iklan atau teks yang
     * diawali kata iklan. */
    fun isAdLike(className: String, text: String): Boolean {
        val c = className.lowercase()
        if (c.contains("adview") || c.contains("ads.") ||
            c.contains("advert") || c.contains("bannerad")
        ) {
            return true
        }
        val t = text.trim().lowercase()
        return t.startsWith("iklan") || t == "ad" || t.startsWith("sponsored")
    }
    /** Teks kode (#86): simbol program dibaca namanya. */
    fun codeText(text: String): String {
        val names = mapOf(
            '{' to " kurung kurawal buka ", '}' to " kurung kurawal tutup ",
            '(' to " kurung buka ", ')' to " kurung tutup ",
            '[' to " kurung siku buka ", ']' to " kurung siku tutup ",
            ';' to " titik koma ", '=' to " sama dengan ",
            '<' to " lebih kecil ", '>' to " lebih besar ",
            '#' to " pagar ", '@' to " at ",
            '_' to " garis bawah ", '\\' to " garis miring balik ",
            '|' to " pipa ", '~' to " gelombang ",
        )
        val sb = StringBuilder()
        for (c in text) sb.append(names[c] ?: c.toString())
        return sb.toString().replace(Regex(" +"), " ").trim()
    }
    /** Ucapan satu sel tabel dengan kepala kolomnya (#71/#72). */
    fun tableCellSpeech(header: String, cell: String): String =
        if (header.isBlank()) cell else "$header: $cell"
}
