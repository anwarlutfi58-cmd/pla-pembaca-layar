package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** Uji bug pilihan mesin TTS: rantai nilai tersimpan -> paket
 * konstruktor TextToSpeech -> keputusan buat ulang di layanan. */
class TtsEngineResolverTest {
    private val installed = setOf(
        "com.google.android.tts",
        "es.codefactory.vocalizertts",
        "com.smartvoice.tts",
    )

    @Test fun kosongBerartiBawaanKonstruktorNull() {
        val d = TtsEngineResolver.decide("", installed)
        assertEquals("", d.target)
        assertNull(d.constructorPackage)
        assertTrue(d.storedValid)
    }

    @Test fun paketTerpasangDiteruskanKeKonstruktor() {
        val d = TtsEngineResolver.decide("com.smartvoice.tts", installed)
        assertEquals("com.smartvoice.tts", d.target)
        assertEquals("com.smartvoice.tts", d.constructorPackage)
        assertTrue(d.storedValid)
    }

    @Test fun paketTidakTerpasangTidakDiteruskan() {
        val d = TtsEngineResolver.decide("com.hilang.tts", installed)
        assertEquals("", d.target)
        assertNull(d.constructorPackage)
        assertFalse(d.storedValid)
    }

    @Test fun buatUlangHanyaBilaBedaDariAktif() {
        val sama = TtsEngineResolver.decide("com.smartvoice.tts", installed)
        assertFalse(TtsEngineResolver.needsRebuild("com.smartvoice.tts", sama))
        assertTrue(TtsEngineResolver.needsRebuild("", sama))
        assertTrue(TtsEngineResolver.needsRebuild("com.google.android.tts", sama))
        val bawaan = TtsEngineResolver.decide("", installed)
        assertFalse(TtsEngineResolver.needsRebuild("", bawaan))
        assertTrue(TtsEngineResolver.needsRebuild("com.smartvoice.tts", bawaan))
    }

    @Test fun perubahanPreferensiMemicuPembuatanUlang() {
        // Tersimpan berubah dari bawaan ke Smart Voice, aktif masih
        // bawaan -> "buat". Sesudah dibuat, aktif = target -> "tetap".
        assertEquals(
            "buat",
            TtsEngineResolver.onStoredChanged("com.smartvoice.tts", "", installed),
        )
        assertEquals(
            "tetap",
            TtsEngineResolver.onStoredChanged(
                "com.smartvoice.tts", "com.smartvoice.tts", installed,
            ),
        )
        // Nilai tersimpan dikosongkan saat aktif masih mesin pilihan
        // -> buat ulang ke bawaan.
        assertEquals(
            "buat",
            TtsEngineResolver.onStoredChanged("", "com.smartvoice.tts", installed),
        )
        // Nilai tersimpan menunjuk mesin yang tidak terpasang dan
        // aktif sudah bawaan -> tetap (jatuh ke bawaan sudah benar).
        assertEquals(
            "tetap",
            TtsEngineResolver.onStoredChanged("com.hilang.tts", "", installed),
        )
    }
}
