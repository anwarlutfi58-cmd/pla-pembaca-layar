package id.pla.pembacalayar

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.view.accessibility.AccessibilityEvent
import java.io.File
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** Uji Ronde 5 cacat 2, 3, 4, 5: konfigurasi jelajah sentuh,
 * pengumuman jendela dari peristiwa, aksi global, target
 * pengaktifan, dan teks siklus hidup persis. */
class Round5ServiceTest {

    private fun readFile(vararg candidates: String): String {
        val file = candidates.map { File(it) }.firstOrNull { it.exists() }
        assertNotNull("berkas tidak ditemukan: $candidates", file)
        return file!!.readText()
    }

    private fun serviceSource(): String = readFile(
        "src/main/kotlin/id/pla/pembacalayar/PlaScreenReaderService.kt",
        "app/src/main/kotlin/id/pla/pembacalayar/PlaScreenReaderService.kt",
        "android/app/src/main/kotlin/id/pla/pembacalayar/PlaScreenReaderService.kt",
    )

    private fun configXml(): String = readFile(
        "src/main/res/xml/accessibility_service_config.xml",
        "app/src/main/res/xml/accessibility_service_config.xml",
        "android/app/src/main/res/xml/accessibility_service_config.xml",
    )

    // ---- Cacat 2: jelajah sentuh ----
    @Test fun maskerPeristiwaMemuatHoverDanFokusAksesibilitas() {
        val mask = ServiceConfig5.eventTypes
        assertTrue(mask and AccessibilityEvent.TYPE_VIEW_HOVER_ENTER != 0)
        assertTrue(mask and AccessibilityEvent.TYPE_VIEW_HOVER_EXIT != 0)
        assertTrue(
            mask and AccessibilityEvent.TYPE_VIEW_ACCESSIBILITY_FOCUSED != 0,
        )
        assertTrue(mask and AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED != 0)
        assertTrue(mask and AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED != 0)
        assertEquals(0, ServiceConfig5.NOTIFICATION_TIMEOUT_MS)
    }

    @Test fun xmlMendaftarkanHoverFokusDanJelajahSentuh() {
        val xml = configXml()
        assertTrue(xml.contains("typeViewHoverEnter"))
        assertTrue(xml.contains("typeViewHoverExit"))
        assertTrue(xml.contains("typeViewAccessibilityFocused"))
        assertTrue(xml.contains("flagRequestTouchExplorationMode"))
        assertTrue(xml.contains("flagRetrieveInteractiveWindows"))
        assertTrue(xml.contains("canRequestTouchExplorationMode=\"true\""))
        assertTrue(xml.contains("android:notificationTimeout=\"0\""))
    }

    @Test fun layananMenegaskanKonfigurasiSaatTersambung() {
        val src = serviceSource()
        val body = src.substring(
            src.indexOf("override fun onServiceConnected"),
            src.indexOf("override fun onServiceConnected") + 2200,
        )
        assertTrue(body.contains("FLAG_REQUEST_TOUCH_EXPLORATION_MODE"))
        assertTrue(body.contains("FLAG_RETRIEVE_INTERACTIVE_WINDOWS"))
        assertTrue(body.contains("ServiceConfig5.eventTypes"))
    }

    @Test fun hoverEnterMembacakanDanMenyinkronkanFokus() {
        val src = serviceSource()
        val body = src.substring(
            src.indexOf("TYPE_VIEW_HOVER_ENTER ->"),
            src.indexOf("TYPE_VIEW_HOVER_ENTER ->") + 2600,
        )
        // Inti jelajah sentuh: fokus aksesibilitas diberikan,
        // indeks disinkronkan, lalu elemen dibacakan.
        assertTrue(body.contains("ACTION_ACCESSIBILITY_FOCUS"))
        assertTrue(body.contains("syncFocusIndexTo(node)"))
        assertTrue(body.contains("speakNode(node"))
        // Fokus diberikan + disinkronkan SEBELUM dibacakan.
        assertTrue(
            body.indexOf("syncFocusIndexTo(node)") <
                body.indexOf("speakNode(node"),
        )
    }

    // ---- Cacat 3: pengumuman jendela dari peristiwa ----
    @Test fun labelJendelaDariPeristiwaBukanDaftar() {
        // Sumber peristiwa menang atas teks peristiwa; keduanya
        // tidak butuh daftar elemen sama sekali.
        assertEquals(
            "Tombol Simpan",
            WindowAnnouncement.immediateLabel(
                listOf("Judul Jendela"), "Tombol Simpan",
            ),
        )
        assertEquals(
            "Judul Jendela",
            WindowAnnouncement.immediateLabel(
                listOf("Judul Jendela"), null,
            ),
        )
        assertEquals(
            null,
            WindowAnnouncement.immediateLabel(emptyList(), "  "),
        )
    }

    @Test fun penanganJendelaMengumumkanSebelumBangunDaftar() {
        val src = serviceSource()
        val start = src.indexOf("TYPE_WINDOW_STATE_CHANGED ->")
        val body = src.substring(start, start + 3200)
        // Pengumuman dari sumber peristiwa terjadi SEBELUM
        // rebuildNodesAsync di cabang yang sama.
        val speakAt = body.indexOf("speakNode(srcNode")
        val rebuildAt = body.indexOf("rebuildNodesAsync()")
        assertTrue(speakAt >= 0)
        assertTrue(rebuildAt > speakAt)
        assertTrue(body.contains("WindowAnnouncement.immediateLabel"))
        // Fokus internal disetel ulang untuk jendela baru.
        assertTrue(body.contains("focusIndex = -1"))
    }

    // ---- Cacat 4: aksi global + target pengaktifan ----
    @Test fun petaAksiGlobalSamaDenganKonstantaResmi() {
        assertEquals(
            AccessibilityService.GLOBAL_ACTION_BACK,
            GlobalActionMap.actionFor("back"),
        )
        assertEquals(
            AccessibilityService.GLOBAL_ACTION_HOME,
            GlobalActionMap.actionFor("home"),
        )
        assertEquals(
            AccessibilityService.GLOBAL_ACTION_RECENTS,
            GlobalActionMap.actionFor("recents"),
        )
        assertEquals(
            AccessibilityService.GLOBAL_ACTION_NOTIFICATIONS,
            GlobalActionMap.actionFor("notifications"),
        )
        assertEquals(null, GlobalActionMap.actionFor("tidak_ada"))
    }

    @Test fun targetPengaktifanFokusSistemMenang() {
        assertEquals(
            "sistem",
            ActivationTarget.choose("sistem", "jari", "daftar"),
        )
        assertEquals(
            "jari",
            ActivationTarget.choose<String>(null, "jari", "daftar"),
        )
        assertEquals(
            "daftar",
            ActivationTarget.choose<String>(null, null, "daftar"),
        )
        assertEquals(
            null,
            ActivationTarget.choose<String>(null, null, null),
        )
    }

    @Test fun pengumpulanMemakaiSemuaJendela() {
        val src = serviceSource()
        assertTrue(src.contains("windows.mapNotNull"))
        assertTrue(src.contains("ReadingOrder.sortedIndices"))
    }

    // ---- Cacat 5: teks siklus hidup persis ----
    @Test fun teksNyalaMatiPersisKetetapan() {
        assertEquals("PLA Pembaca Layar aktif", LifecycleSpeech.ON_TEXT)
        assertEquals("PLA Pembaca Layar non aktif", LifecycleSpeech.OFF_TEXT)
    }

    @Test fun jalurNyalaHanyaMengucapkanTeksAktif() {
        val src = serviceSource()
        val body = src.substring(
            src.indexOf("private fun announceAfterInit"),
            src.indexOf("private fun announceAfterInit") + 1200,
        )
        // Tidak ada ucapan lain di jalur nyala: nama mesin dan
        // pesan kegagalan dibuang, bukan diucapkan.
        assertTrue(!body.contains("Mesin TTS:"))
        assertTrue(!body.contains("speak(message"))
        assertTrue(body.contains("announceActivationIfNeeded"))
        // Kalimat mati diucapkan dari onUnbind.
        val unbind = src.substring(
            src.indexOf("override fun onUnbind"),
            src.indexOf("override fun onUnbind") + 1600,
        )
        assertTrue(unbind.contains("LifecycleSpeech.OFF_TEXT"))
    }
}
