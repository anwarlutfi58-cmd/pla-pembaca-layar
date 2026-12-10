package id.pla.pembacalayar

import java.io.File
import org.junit.Assert.assertTrue
import org.junit.Test

/** Uji potongan ucapan pendek dan urutan berhenti-bicara
 * SEBELUM gerak fokus (Ronde 4, kecepatan respons). */
class SpeechAndOrderTest {
    @Test fun teksPanjangDipecahPendek() {
        val sentence = "Ini kalimat contoh yang cukup panjang untuk diucapkan. "
        val text = sentence.repeat(40)
        val parts = SpeechChunks.split(text)
        assertTrue(parts.size > 3)
        assertTrue(parts.all { it.length <= SpeechChunks.MAX_CHARS })
        assertTrue(parts.joinToString(" ").contains("kalimat contoh"))
    }

    @Test fun teksPendekSatuPotongan() {
        assertTrue(SpeechChunks.split("Halo.").size == 1)
        assertTrue(SpeechChunks.split("   ").isEmpty())
    }

    private fun serviceSource(): String {
        val candidates = listOf(
            File("src/main/kotlin/id/pla/pembacalayar/PlaScreenReaderService.kt"),
            File("app/src/main/kotlin/id/pla/pembacalayar/PlaScreenReaderService.kt"),
            File("android/app/src/main/kotlin/id/pla/pembacalayar/PlaScreenReaderService.kt"),
        )
        val file = candidates.firstOrNull { it.exists() }
        assertTrue("sumber layanan tidak ditemukan", file != null)
        return file!!.readText()
    }

    @Test fun berhentiBicaraSebelumGerakFokus() {
        val src = serviceSource()
        val moveFocusBody = src.substring(
            src.indexOf("fun moveFocus(delta: Int"),
            src.indexOf("fun moveFocus(delta: Int") + 400,
        )
        assertTrue(moveFocusBody.contains("stopSpeechNow()"))
        // stopSpeechNow benar-benar memanggil tts stop.
        val stopBody = src.substring(
            src.indexOf("fun stopSpeechNow()"),
            src.indexOf("fun stopSpeechNow()") + 300,
        )
        assertTrue(stopBody.contains("tts?.stop()"))
        // Jalur horizontal memanggil stop sebelum moveFocus.
        val horiz = src.substring(
            src.indexOf("fun moveHorizontalElement"),
            src.indexOf("fun moveHorizontalElement") + 400,
        )
        assertTrue(
            horiz.indexOf("stopSpeechNow()") <
                horiz.indexOf("moveFocus(delta)"),
        )
        // Jalur vertikal juga berhenti lebih dulu.
        val vert = src.substring(
            src.indexOf("fun moveVerticalByControl"),
            src.indexOf("fun moveVerticalByControl") + 300,
        )
        assertTrue(vert.contains("stopSpeechNow()"))
    }

    @Test fun pembangunanDaftarTidakDibuangOlehThrottle() {
        val src = serviceSource()
        val rebuild = src.substring(
            src.indexOf("private fun rebuildNodesAsync"),
            src.indexOf("private fun rebuildNodesAsync") + 1600,
        )
        // Ada penjadwalan susulan (postDelayed + rebuildScheduled),
        // bukan return diam-diam seperti dulu.
        assertTrue(rebuild.contains("rebuildScheduled"))
        assertTrue(rebuild.contains("postDelayed"))
    }
}
