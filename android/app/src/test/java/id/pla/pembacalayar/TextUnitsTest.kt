package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class TextUnitsTest {
    @Test fun karakter() {
        assertEquals(listOf("a", "b", "c"), TextUnits.split(TextUnits.CHARACTER, "abc"))
    }
    @Test fun kata() {
        assertEquals(listOf("satu", "dua", "tiga"), TextUnits.split(TextUnits.WORD, "satu  dua tiga"))
    }
    @Test fun kalimat() {
        assertEquals(listOf("Halo dunia.", "Apa kabar?", "Baik!"),
            TextUnits.split(TextUnits.SENTENCE, "Halo dunia. Apa kabar? Baik!"))
    }
    @Test fun baris() {
        assertEquals(listOf("satu", "dua"), TextUnits.split(TextUnits.LINE, "satu\ndua"))
    }
    @Test fun paragrafBukanBaris() {
        val teks = "Paragraf satu baris pertama.\nMasih paragraf satu.\n\nParagraf dua."
        val paragraf = TextUnits.split(TextUnits.PARAGRAPH, teks)
        assertEquals(2, paragraf.size)
        assertTrue(paragraf[0].contains("Masih paragraf satu."))
        // Baris pada teks yang sama menghasilkan lebih banyak satuan.
        assertEquals(3, TextUnits.split(TextUnits.LINE, teks).size)
    }
    @Test fun kosong() {
        assertTrue(TextUnits.split(TextUnits.WORD, "  ").isEmpty())
    }
    @Test fun golonganElemen() {
        assertEquals("tombol", ElementKinds.classify("android.widget.Button"))
        assertEquals("daftar", ElementKinds.classify("androidx.recyclerview.widget.RecyclerView"))
        assertEquals("kontrol", ElementKinds.classify("android.widget.EditText"))
        assertEquals("judul", ElementKinds.classify("android.widget.TextView", isHeading = true))
    }
}
