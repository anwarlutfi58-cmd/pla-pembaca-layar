package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

/** Uji ronde 3B: logika pemicu baru + pemindaian statis bahwa
 * tiap fungsi Features3 punya pemanggil nyata di layanan. */
class Features3TriggerTest {
    private fun v(vararg pairs: Pair<String, Any>): Map<String, Any> {
        val base = mutableMapOf<String, Any>()
        for ((k, d) in Features3.boolDefaults) base[k] = d
        for ((k, d) in Features3.intDefaults) base[k] = d
        for ((k, d) in Features3.stringDefaults) base[k] = d
        for ((k, x) in pairs) base[k] = x
        return base
    }

    @Test fun ringkasanJatuhTempo() {
        val on = v("f3_notif_summary_on" to true, "f3_notif_summary_min" to 30)
        assertTrue(Features3.summaryDue(on, 30))
        assertFalse(Features3.summaryDue(on, 29))
        assertFalse(Features3.summaryDue(v(), 999))
        val sch = v("f3_schedule_read_on" to true, "f3_schedule_min" to 60)
        assertTrue(Features3.scheduleDue(sch, 61))
        assertFalse(Features3.scheduleDue(sch, 10))
    }

    @Test fun teksRingkasanDanJadwal() {
        assertEquals("", Features3.summaryText(0, "halo"))
        assertTrue(Features3.summaryText(3, "Pesan baru").contains("3 notifikasi"))
        assertTrue(Features3.summaryText(3, "Pesan baru").contains("Pesan baru"))
        assertTrue(Features3.scheduleText(5, 2).contains("5 ucapan"))
        assertTrue(Features3.hourlyText(v(), 7).contains("7"))
        assertTrue(
            Features3.dailySummary(v("f3_daily_summary" to true), 4, 1)
                .contains("4 ucapan"),
        )
    }

    @Test fun petaPeristiwaPerangkat() {
        assertEquals(
            "volume",
            Features3.announceEventFor("android.media.VOLUME_CHANGED_ACTION"),
        )
        assertEquals(
            "ringer",
            Features3.announceEventFor("android.media.RINGER_MODE_CHANGED"),
        )
        assertEquals(
            "headset",
            Features3.announceEventFor("android.intent.action.HEADSET_PLUG"),
        )
        assertEquals(
            "network",
            Features3.announceEventFor("android.net.conn.CONNECTIVITY_CHANGE"),
        )
        assertEquals(null, Features3.announceEventFor("aksi.tidak dikenal"))
        val vv = v("f3_announce_volume" to false)
        assertFalse(Features3.announceEnabled(vv, "volume"))
        assertTrue(Features3.announceEnabled(vv, "headset"))
    }

    @Test fun urutanEfektifDanPeringkat() {
        val vv = v(
            "f3_read_order" to "tombol",
            "f3_app_order" to "biasa",
        )
        assertEquals("tombol", Features3.effectiveOrder(vv, "com.x"))
        val perApp = v(
            "f3_read_order" to "tombol",
            "f3_app_focus" to "com.x|Halo",
            "f3_app_order" to "judul",
        )
        // Urutan per aplikasi berasal dari f3_app_order umum di
        // profil; "judul" menang atas urutan umum.
        assertEquals("judul", Features3.effectiveOrder(perApp, "com.x"))
        assertEquals(0, Features3.orderRank("judul", "judul"))
        assertEquals(1, Features3.orderRank("judul", "tombol"))
        assertEquals(0, Features3.orderRank("biasa", "judul"))
    }

    @Test fun fokusAwalIndeks() {
        val kinds = listOf("teks", "judul", "tombol", "teks")
        assertEquals(0, Features3.firstFocusIndex("pertama", kinds))
        assertEquals(1, Features3.firstFocusIndex("judul", kinds))
        assertEquals(2, Features3.firstFocusIndex("tombol", kinds))
        assertEquals(3, Features3.firstFocusIndex("terakhir", kinds))
        assertEquals(-1, Features3.firstFocusIndex("pertama", emptyList()))
        assertEquals(0, Features3.firstFocusIndex("judul", listOf("teks")))
    }

    @Test fun iklanDanKode() {
        assertTrue(Features3.isAdLike("com.google.android.gms.ads.AdView", ""))
        assertTrue(Features3.isAdLike("TextView", "Iklan: promo"))
        assertFalse(Features3.isAdLike("TextView", "Berita hari ini"))
        val code = Features3.codeText("a={b};")
        assertTrue(code.contains("kurung kurawal buka"))
        assertTrue(code.contains("titik koma"))
        assertEquals("Nama: Budi", Features3.tableCellSpeech("Nama", "Budi"))
        assertEquals("Budi", Features3.tableCellSpeech("", "Budi"))
    }

    @Test fun sakuKeadaanTersendiri() {
        val sensor = v("f3_pocket_mode" to true, "f3_pocket_sensor" to true)
        assertTrue(Features3.pocketEngaged(sensor, near = true, screenOn = true))
        assertFalse(Features3.pocketEngaged(sensor, near = false, screenOn = true))
        val tanpaSensor = v("f3_pocket_mode" to true, "f3_pocket_sensor" to false)
        assertTrue(Features3.pocketEngaged(tanpaSensor, near = false, screenOn = false))
        assertFalse(Features3.pocketEngaged(tanpaSensor, near = true, screenOn = true))
        assertFalse(Features3.pocketEngaged(v(), near = true, screenOn = false))
        assertTrue(Features3.pocketMuted(sensor, near = true, screenOn = true))
    }

    @Test fun kunciGesturKode() {
        val vv = v("f3_gesture_lock" to true, "f3_gesture_code" to "2580")
        assertTrue(Features3.gestureLocked(vv))
        assertTrue(Features3.unlockOk(vv, "2580"))
        assertFalse(Features3.unlockOk(vv, "1234"))
        // Kode kosong: gestur apa pun membuka (tidak terkunci permanen).
        assertTrue(Features3.unlockOk(v("f3_gesture_lock" to true), "apa saja"))
    }

    @Test fun kontakDanRiwayat() {
        val vv = v("f3_contact_voice" to "budi|obrolan;sari|judul")
        assertEquals("obrolan", Features3.contactCtx(vv, "Budi Santoso"))
        assertEquals("notif", Features3.contactCtx(vv, "Orang Lain"))
        val hist = listOf("halo dunia", "selamat pagi", "dunia baru")
        val cari = v("f3_history_search" to "dunia")
        assertEquals(2, Features3.searchHistory(hist, cari).size)
        assertEquals(3, Features3.searchHistory(hist, v()).size)
        assertTrue(Features3.notifHistoryEnabled(v()))
        assertTrue(Features3.notifRepeatGesture(v()))
    }

    @Test fun notifTeksDipakaiHandler() {
        val vv = v("f3_notif_title_only" to true)
        assertEquals("Judul", Features3.notifText(vv, "Judul", "Isi panjang"))
        val grup = v("f3_notif_group_on" to true)
        assertTrue(
            Features3.notifText(grup, "Budi @ GrupKeluarga", "halo")
                .contains("Grup GrupKeluarga"),
        )
    }

    /** Pemindaian statis: fungsi Features3 yang wajib punya
     * pemanggil langsung di PlaScreenReaderService. */
    @Test fun semuaFungsiPemicuPunyaPemanggilDiLayanan() {
        val svc = locateServiceSource()
        val wajib = listOf(
            "load", "processText", "withCount", "factorForPackage",
            "languageFactor", "profileFactor", "contextFor",
            "pocketMuted", "pocketSensorActive", "pocketEngaged",
            "notifDecision", "notifText", "contactCtx", "otpSpeech",
            "summaryDue", "scheduleDue", "summaryText", "scheduleText",
            "dailySummary", "hourlyText", "batteryMessage",
            "battRepeatMin", "describeSuffix", "scrollLines",
            "scrollSpeedMs", "scrollSmooth", "firstFocusMode",
            "firstFocusIndex", "focusLabelForPackage", "effectiveOrder",
            "orderRank", "skipAds", "skipImages", "readHidden",
            "repeatLine", "readFromFocus", "stopAtLink", "listCompact",
            "listMax", "articleMode", "tableMode", "tableHeader",
            "tableCellSpeech", "readCode", "readDir", "autoRepeatOn",
            "autoRepeatSec", "gestureLocked", "unlockOk",
            "announceEnabled", "announceEventFor", "profileLabel",
            "bookmarkEnabled", "bookmarkAuto", "bookmarkRestore",
            "bookmarkStamp", "resumeEnabled", "historyEnabled",
            "historyCopyLast", "addToHistory", "addToNotifHistory",
            "notifHistoryEnabled", "notifRepeatEnabled",
            "notifRepeatGesture", "searchHistory", "findInText",
            "spellWord", "codeText", "isAdLike", "detectLang",
        )
        for (fn in wajib) {
            assertTrue(
                "Features3.$fn tanpa pemanggil di layanan",
                svc.contains("Features3.$fn("),
            )
        }
        // Pemicu nyata harus ada: ticker, penerima perangkat,
        // pendengar preferensi, gerbang gestur, pulih posisi.
        assertTrue(svc.contains("startTicker3()"))
        assertTrue(svc.contains("registerDeviceReceiver3()"))
        assertTrue(svc.contains("registerPrefListener3()"))
        assertTrue(svc.contains("gestureGate3(gestureId)"))
        assertTrue(svc.contains("restoreBookmark3("))
        assertTrue(svc.contains("TtsEngineResolver.decide("))
        assertTrue(svc.contains("applyFirstFocus3()"))
    }

    private fun locateServiceSource(): String {
        val rel = "src/main/kotlin/id/pla/pembacalayar/" +
            "PlaScreenReaderService.kt"
        val candidates = mutableListOf<File>()
        var dir: File? = File(System.getProperty("user.dir"))
        var hops = 0
        while (dir != null && hops < 6) {
            candidates.add(File(dir, rel))
            candidates.add(File(dir, "android/app/$rel"))
            candidates.add(File(dir, "app/$rel"))
            dir = dir.parentFile
            hops++
        }
        val found = candidates.firstOrNull { it.isFile }
        assertTrue(
            "Berkas layanan tidak ditemukan dari ${System.getProperty("user.dir")}",
            found != null,
        )
        return found!!.readText()
    }
}
