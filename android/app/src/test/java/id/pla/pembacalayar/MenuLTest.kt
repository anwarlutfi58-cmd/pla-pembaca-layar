package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class MenuLTest {
    @Test fun bawaanSesuaiRonde1() {
        val labels = MenuL.buildLabels("global", null)
        assertEquals("Pengaturan suara", labels.first())
        assertTrue(labels.contains("Baca seluruh layar"))
        assertTrue(labels.contains("Berhenti membaca"))
    }

    @Test fun konfigurasiMengubahUrutanDanIsi() {
        val raw = MenuL.serialize(listOf("back", "read_screen"))
        assertEquals(
            listOf("Kembali", "Baca seluruh layar"),
            MenuL.buildLabels("global", raw),
        )
    }

    @Test fun konfigurasiRusakJatuhKeBawaan() {
        assertEquals(
            MenuL.buildLabels("extra", null),
            MenuL.buildLabels("extra", "bukan json"),
        )
    }

    @Test fun serialisasiRoundTrip() {
        val ids = listOf("ocr", "dictate", "volume_up")
        assertEquals(ids, MenuL.parse("global", MenuL.serialize(ids)))
    }

    @Test fun idTidakDikenalDibuang() {
        val raw = "[\"read_screen\",\"ngawur\",\"back\"]"
        assertEquals(
            listOf("read_screen", "back"),
            MenuL.parse("global", raw),
        )
    }

    @Test fun labelKeId() {
        assertEquals("back", MenuL.idForLabel("Kembali"))
        assertEquals("paste", MenuL.idForLabel("Tempel"))
    }
}
