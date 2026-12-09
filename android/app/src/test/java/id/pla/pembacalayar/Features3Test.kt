package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** Uji ronde 3: mesin 150 fitur (logika murni). */
class Features3Test {
    private fun v(vararg pairs: Pair<String, Any>): Map<String, Any> {
        val base = mutableMapOf<String, Any>()
        for ((k, d) in Features3.boolDefaults) base[k] = d
        for ((k, d) in Features3.intDefaults) base[k] = d
        for ((k, d) in Features3.stringDefaults) base[k] = d
        for ((k, x) in pairs) base[k] = x
        return base
    }

    @Test fun jumlahKunci150() {
        val total = Features3.boolDefaults.size + Features3.intDefaults.size +
            Features3.stringDefaults.size
        assertEquals(150, total)
    }
    @Test fun terbilangDasar() {
        assertEquals("nol", Features3.terbilang(0))
        assertEquals("tujuh", Features3.terbilang(7))
        assertEquals("sebelas", Features3.terbilang(11))
        assertEquals("dua puluh lima", Features3.terbilang(25))
        assertEquals("seratus", Features3.terbilang(100))
        assertEquals("seribu", Features3.terbilang(1000))
        assertEquals("satu juta lima ratus ribu", Features3.terbilang(1_500_000))
    }
    @Test fun uangPenuh() {
        val out = Features3.processText("Harga Rp1.500.000 hari ini", v())
        assertTrue(out, out.contains("satu juta lima ratus ribu rupiah"))
    }
    @Test fun uangSingkat() {
        val out = Features3.processText("Harga Rp25.000", v("f3_money_format" to "singkat"))
        assertTrue(out, out.contains("Rp 25.000"))
    }
    @Test fun persenDesimal() {
        val out = Features3.processText("Naik 12,5%", v())
        assertTrue(out, out.contains("12 koma 5 persen"))
        val bulat = Features3.processText("Naik 12,5%", v("f3_percent_decimal" to false))
        assertTrue(bulat, bulat.contains("12 persen"))
    }
    @Test fun angkaBesarKata() {
        val out = Features3.processText("Total 2500 orang", v())
        assertTrue(out, out.contains("dua ribu lima ratus"))
    }
    @Test fun desimalKoma() {
        val out = Features3.processText("Hasil 3,14 bagus", v())
        assertTrue(out, out.contains("3 koma satu empat"))
    }
    @Test fun otpTerdeteksi() {
        assertEquals("482913", Features3.extractOtp("Kode verifikasi Anda 482913 berlaku 5 menit"))
        assertNull(Features3.extractOtp("Halo apa kabar hari ini"))
    }
    @Test fun otpUcapPerDigitDiulang() {
        val s = Features3.otpSpeech(v("f3_otp_repeat" to 2), "Kode OTP 123456 untuk masuk")
        assertEquals("Kode verifikasi 1 2 3 4 5 6. Kode verifikasi 1 2 3 4 5 6", s)
        assertNull(Features3.otpSpeech(v("f3_otp_on" to false), "Kode OTP 123456"))
    }
    @Test fun fonetik() {
        assertEquals("alfa bravo carli", Features3.spellWord(v("f3_phonetic_on" to true), "abc"))
        assertEquals("kapital alfa", Features3.spellWord(v("f3_phonetic_on" to true), "A"))
        assertEquals("a b", Features3.spellWord(v(), "ab"))
    }
    @Test fun singkatanLuas() {
        val out = Features3.processText("Kpd sdr Budi tgl 5", v())
        assertTrue(out, out.contains("saudara"))
        assertTrue(out, out.contains("tanggal"))
    }
    @Test fun singkatanTambah() {
        val out = Features3.processText("Hadirin yth", v("f3_abbrev_extra" to "hadirin|para hadirin"))
        assertTrue(out, out.contains("para hadirin"))
    }
    @Test fun romawi() {
        val out = Features3.processText("Bab XII selesai", v())
        assertTrue(out, out.contains("Bab 12"))
    }
    @Test fun pecahanDanPangkat() {
        val out = Features3.processText("Isi 1/2 gelas, luas 3^2", v())
        assertTrue(out, out.contains("1 per 2"))
        assertTrue(out, out.contains("3 pangkat 2"))
    }
    @Test fun satuan() {
        val out = Features3.processText("Jarak 5km berat 2kg", v())
        assertTrue(out, out.contains("5 kilometer"))
        assertTrue(out, out.contains("2 kilogram"))
    }
    @Test fun waktuFormat12() {
        val out = Features3.processText("Pukul 13:05 mulai", v("f3_time_format" to "12"))
        assertTrue(out, out.contains("1 05 siang"))
    }
    @Test fun tanggalKata() {
        val out = Features3.processText("Tgl lahir 17/08/1945", v())
        assertTrue(out, out.contains("17 agustus 1945"))
    }
    @Test fun hariDariTanggal() {
        // 17 Agustus 1945 adalah hari Jumat.
        assertEquals("jumat", Features3.dayOfWeekName(17, 8, 1945))
    }
    @Test fun teleponGrup() {
        assertEquals("0812 3456 7890", Features3.groupDigits("081234567890", 4))
    }
    @Test fun tautanDomain() {
        val out = Features3.processText("Buka https://contoh.id/berita/1 sekarang", v())
        assertTrue(out, out.contains("contoh.id"))
        val skip = Features3.processText("Buka https://contoh.id/x sekarang", v("f3_skip_links" to true))
        assertTrue(skip, !skip.contains("contoh"))
    }
    @Test fun profilAplikasi() {
        val vv = v("f3_app_rules" to "com.contoh.chat|150|120|ringkas")
        assertEquals(1.5f, Features3.factorForPackage(vv, "com.contoh.chat", "rate"), 0.001f)
        assertEquals(1.2f, Features3.factorForPackage(vv, "com.contoh.chat", "pitch"), 0.001f)
        assertEquals(1.0f, Features3.factorForPackage(vv, "com.lain", "rate"), 0.001f)
        assertEquals("ringkas", Features3.profileForPackage(vv, "com.contoh.chat")["mode"])
    }
    @Test fun kecualiAplikasi() {
        val vv = v("f3_app_exclude" to "com.bisu.app")
        assertTrue(Features3.excluded(vv, "com.bisu.app"))
        assertEquals("lewati", Features3.notifDecision(vv, "com.bisu.app", "halo", 10, 3))
    }
    @Test fun aturanNotif() {
        val vv = v("f3_notif_rules" to "com.iklan|diam;com.penting|baca")
        assertEquals("diam", Features3.notifDecision(vv, "com.iklan", "promo", 10, 3))
        assertEquals("baca", Features3.notifDecision(vv, "com.penting", "halo", 10, 3))
        assertEquals("baca", Features3.notifDecision(vv, "com.lain", "halo", 10, 3))
    }
    @Test fun dndMenahan() {
        val vv = v("f3_dnd_on" to true, "f3_dnd_start" to 22, "f3_dnd_end" to 6)
        assertEquals("diam", Features3.notifDecision(vv, "com.x", "halo", 23, 3))
        assertEquals("baca", Features3.notifDecision(vv, "com.x", "halo", 10, 3))
        val allow = v("f3_dnd_on" to true, "f3_dnd_allow" to "com.x")
        assertEquals("baca", Features3.notifDecision(allow, "com.x", "halo", 23, 3))
    }
    @Test fun kataKunciNotif() {
        val vv = v("f3_notif_keywords" to "bank, rapat")
        assertEquals("lewati", Features3.notifDecision(vv, "com.x", "promo besar", 10, 3))
        assertEquals("baca", Features3.notifDecision(vv, "com.x", "rapat besok", 10, 3))
    }
    @Test fun notifTeksBatas() {
        val out = Features3.notifText(v("f3_notif_max" to 40), "Judul", "Isi yang sangat panjang sekali melebihi batas")
        assertTrue(out.length <= 40 + " dan seterusnya".length)
        val judul = Features3.notifText(v("f3_notif_title_only" to true), "Judul Saja", "Isi")
        assertEquals("Judul Saja", judul)
    }
    @Test fun deteksiBahasa() {
        assertEquals("id", Features3.detectLang("Saya tidak tahu apa yang terjadi hari ini"))
        assertEquals("en", Features3.detectLang("This is the day that you will not forget"))
        assertEquals("mixed", Features3.detectLang("Saya and you dan the rest"))
    }
    @Test fun faktorBahasa() {
        val vv = v("f3_rate_en" to 50, "f3_rate_id" to 150)
        assertEquals(0.5f, Features3.languageFactor(vv, "This is the one for you", "rate"), 0.001f)
        assertEquals(1.5f, Features3.languageFactor(vv, "Saya yang tidak tahu", "rate"), 0.001f)
    }
    @Test fun bateraiPesan() {
        assertTrue(Features3.batteryMessage(v(), 15, false)!!.contains("15 persen"))
        assertTrue(Features3.batteryMessage(v(), 100, true)!!.contains("penuh"))
        assertNull(Features3.batteryMessage(v(), 50, false))
        assertNull(Features3.batteryMessage(v("f3_batt_remind_on" to false), 10, false))
    }
    @Test fun profilJamFaktor() {
        val vv = v("f3_profile_time_on" to true, "f3_profile_start" to 22, "f3_profile_end" to 6, "f3_profile_rate" to 80)
        assertEquals(0.8f, Features3.profileFactor(vv, 23, "rate"), 0.001f)
        assertEquals(1.0f, Features3.profileFactor(vv, 12, "rate"), 0.001f)
        assertTrue(Features3.inWindow(3, 22, 6))
        assertTrue(!Features3.inWindow(12, 22, 6))
    }
    @Test fun posisiDanHitung() {
        val s = Features3.describeSuffix(v(), 0, 4, "satu dua tiga")
        assertTrue(s, s.contains("Item 1 dari 4"))
        val s2 = Features3.describeSuffix(v("f3_pos_format" to "persen", "f3_count_focus" to true), 1, 4, "satu dua")
        assertTrue(s2, s2.contains("50 persen"))
        assertTrue(s2, s2.contains("2 kata"))
    }
    @Test fun riwayatBatas() {
        var h = emptyList<String>()
        val vv = v("f3_history_max" to 5)
        for (i in 1..8) h = Features3.addToHistory(h, "ucapan $i", vv)
        assertEquals(5, h.size)
        assertEquals("ucapan 8", h.first())
    }
    @Test fun cariTeks() {
        assertEquals(5, Features3.findInText("Halo Dunia", "dunia"))
        assertEquals(-1, Features3.findInText("Halo", "xyz"))
        assertEquals(3, Features3.countWords("satu dua tiga"))
    }
    @Test fun jedaKomaTitik() {
        val out = Features3.processText("Satu, dua. Tiga", v("f3_pause_comma" to 2, "f3_pause_period" to 0, "f3_elem_pause" to 0))
        assertTrue(out, out.contains(", . . dua"))
    }
    @Test fun emojiLengkap() {
        val out = Features3.processText("Hebat \uD83D\uDC4D sekali", v())
        assertTrue(out, out.contains("jempol ke atas"))
    }
    @Test fun kamusAplikasi() {
        val vv = v("f3_app_dict" to "com.chat|lol|tertawa keras")
        val out = Features3.processText("dia lol tadi", vv, "com.chat")
        assertTrue(out, out.contains("tertawa keras"))
        val out2 = Features3.processText("dia lol tadi", vv, "com.lain")
        assertTrue(out2, !out2.contains("tertawa keras"))
    }
    @Test fun gulirDanRingkasan() {
        assertEquals(3, Features3.scrollLines(v()))
        assertEquals(7, Features3.scrollLines(v("f3_scroll_lines" to 7)))
        assertEquals("", Features3.dailySummary(v(), 3, 2))
        assertTrue(Features3.dailySummary(v("f3_daily_summary" to true), 3, 2).contains("3 ucapan"))
    }
}
