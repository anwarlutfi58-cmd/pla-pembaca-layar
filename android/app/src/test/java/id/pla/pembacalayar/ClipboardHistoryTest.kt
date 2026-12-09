package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class ClipboardHistoryTest {
    @Test fun duaTeksBerbedaKeduanyaAda() {
        var h = ClipboardHistory.add(emptyList(), "halo")
        h = ClipboardHistory.add(h, "dunia")
        assertEquals(listOf("dunia", "halo"), h)
    }

    @Test fun duplikatBerturutTidakDigandakan() {
        var h = ClipboardHistory.add(emptyList(), "sama")
        h = ClipboardHistory.add(h, "sama")
        assertEquals(1, h.size)
    }

    @Test fun pilihSalinanLamaPindahKeAtas() {
        var h = ClipboardHistory.add(emptyList(), "lama")
        h = ClipboardHistory.add(h, "baru")
        h = ClipboardHistory.moveToTop(h, 1)
        assertEquals("lama", h.first())
    }

    @Test fun hapusBekerja() {
        var h = ClipboardHistory.add(emptyList(), "a")
        h = ClipboardHistory.add(h, "b")
        h = ClipboardHistory.removeAt(h, 0)
        assertEquals(listOf("a"), h)
    }

    @Test fun batas50() {
        var h: List<String> = emptyList()
        for (i in 0 until 60) {
            h = ClipboardHistory.add(h, "teks $i")
        }
        assertEquals(ClipboardHistory.MAX_ITEMS, h.size)
        assertEquals("teks 59", h.first())
    }

    @Test fun encodeDecodeRoundTrip() {
        val h = listOf("halo: dunia", "baris1\nbaris2", "3:aneh")
        assertEquals(h, ClipboardHistory.decode(ClipboardHistory.encode(h)))
        assertTrue(ClipboardHistory.decode("rusak").isEmpty())
    }
}
