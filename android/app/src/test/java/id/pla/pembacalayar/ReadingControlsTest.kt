package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** Uji kontrol baca Ronde 4: 16 kontrol bersama dengan nama
 * persis, centang bawaan tepat lima, Salin/Terjemahan tetap
 * terdaftar (tidak tercentang bawaan), siklus hanya melewati
 * yang tercentang, dan set Halaman berisi 16 + 4 khusus web. */
class ReadingControlsTest {
    @Test fun enamBelasKontrolBersama() {
        assertEquals(16, ReadingControls.ALL.size)
        assertEquals(
            listOf(
                "Default", "Karakter", "Kata", "Kalimat", "Baris",
                "Paragraf", "Halaman", "Judul", "Tautan", "Tombol",
                "Daftar", "Kontrol", "Kecepatan", "Volume", "Salin",
                "Terjemahan",
            ),
            ReadingControls.ALL.map { ReadingControls.nameFor(it) },
        )
    }

    @Test fun centangBawaanTepatLima() {
        assertEquals(
            setOf(
                ReadingControls.DEFAULT, ReadingControls.CHARACTER,
                ReadingControls.WORD, ReadingControls.LINE,
                ReadingControls.PARAGRAPH,
            ),
            ReadingControls.DEFAULT_CHECKED,
        )
        assertEquals(5, ReadingControls.DEFAULT_CHECKED.size)
    }

    @Test fun salinTerjemahanTerdaftarTidakTercentangBawaan() {
        assertTrue(ReadingControls.COPY in ReadingControls.ALL)
        assertTrue(ReadingControls.TRANSLATE in ReadingControls.ALL)
        assertFalse(ReadingControls.COPY in ReadingControls.DEFAULT_CHECKED)
        assertFalse(ReadingControls.TRANSLATE in ReadingControls.DEFAULT_CHECKED)
    }

    @Test fun kontrolLainTidakTercentangBawaan() {
        for (id in listOf(
            ReadingControls.SENTENCE, ReadingControls.PAGE,
            ReadingControls.HEADING, ReadingControls.LINK,
            ReadingControls.BUTTON, ReadingControls.LIST,
            ReadingControls.CONTROL, ReadingControls.SPEED,
            ReadingControls.VOLUME,
        )) {
            assertFalse(id in ReadingControls.DEFAULT_CHECKED)
        }
    }

    @Test fun siklusHanyaMelewatiYangTercentang() {
        val checked = ReadingControls.DEFAULT_CHECKED
        var current = ReadingControls.DEFAULT
        val visited = mutableListOf<Int>()
        repeat(checked.size) {
            current = ReadingControls.cycle(current, checked, 1)
            visited.add(current)
        }
        assertEquals(checked, visited.toSet())
        assertEquals(ReadingControls.DEFAULT, current)
        // Mundur juga hanya yang tercentang.
        val prev = ReadingControls.cycle(ReadingControls.DEFAULT, checked, -1)
        assertEquals(ReadingControls.PARAGRAPH, prev)
    }

    @Test fun siklusMenghormatiCentangPengguna() {
        val checked = setOf(
            ReadingControls.DEFAULT, ReadingControls.SPEED,
            ReadingControls.COPY,
        )
        assertEquals(
            ReadingControls.SPEED,
            ReadingControls.cycle(ReadingControls.DEFAULT, checked, 1),
        )
        assertEquals(
            ReadingControls.COPY,
            ReadingControls.cycle(ReadingControls.SPEED, checked, 1),
        )
    }

    @Test fun setHalamanBerisi20Dengan4KhususWebTidakTercentang() {
        assertEquals(20, ReadingControls.PAGE_ALL.size)
        assertEquals(
            listOf("Tabel", "Formulir", "Gambar", "Landmark"),
            ReadingControls.WEB_ONLY.map { ReadingControls.nameFor(it) },
        )
        for (id in ReadingControls.WEB_ONLY) {
            assertTrue(id in ReadingControls.PAGE_ALL)
            assertFalse(id in ReadingControls.ALL)
            assertFalse(id in ReadingControls.DEFAULT_CHECKED)
        }
        // Centang bawaan set Halaman tetap tepat lima yang sama.
        assertEquals(5, ReadingControls.DEFAULT_CHECKED.size)
    }

    @Test fun siklusWebMelewatiKhususWebBilaDicentang() {
        val checked = ReadingControls.DEFAULT_CHECKED +
            ReadingControls.TABLE
        val list = ReadingControls.cycleList(checked, pageContext = true)
        assertTrue(ReadingControls.TABLE in list)
        // Konteks tampilan tidak pernah melewati khusus web.
        val viewList = ReadingControls.cycleList(checked, pageContext = false)
        assertFalse(ReadingControls.TABLE in viewList)
    }

    @Test fun tidakAdaKontrolBermanaTerlarang() {
        val names = ReadingControls.PAGE_ALL.map {
            ReadingControls.nameFor(it)
        }
        assertFalse(names.any { it.contains("Tanda Baca") })
    }
}
