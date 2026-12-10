package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** Uji korpus emoji Ronde 4: semua kelompok menghasilkan sebutan
 * bermakna Bahasa Indonesia, tidak ada karakter emoji mentah
 * yang tersisa, tidak ada keluaran berupa kode/nomor mentah. */
class EmojiTextTest {
    private fun assertNamed(input: String) {
        val out = EmojiText.nameAll(input)
        assertTrue("kosong untuk $input", out.isNotBlank())
        // Tidak ada sisa emoji mentah di keluaran.
        for (ch in out) {
            val cp = ch.code
            assertFalse(
                "sisa mentah U+${cp.toString(16)} di '$out'",
                cp in 0x1F000..0x1FAFF || cp in 0x2600..0x27BF ||
                    cp == 0x200D || cp == 0xFE0F || cp == 0x20E3,
            )
        }
        // Keluaran bermakna: bukan kode, bukan "tidak dikenal".
        assertFalse(out.contains("U+"))
        assertFalse(out.lowercase().contains("tidak dikenal"))
        assertFalse(out.lowercase().contains("unknown"))
    }

    @Test fun korpusSemuaKelompok() {
        val corpus = listOf(
            "😀", // wajah
            "👍🏽", // tangan + warna kulit
            "👨‍👩‍👧‍👦", // keluarga ZWJ
            "👩🏽‍💻", // profesi ZWJ + warna kulit
            "🐶", // hewan
            "🍕", // makanan
            "🚗", // kendaraan
            "⭐", // simbol
            "❤️", // hati + pemilih variasi
            "🇮🇩", // bendera
            "1️⃣", // keycap angka
            "#️⃣", // keycap pagar
            "🏳️‍🌈", // bendera ZWJ (susunan)
            "🧑‍🧑‍🧒", // keluarga baru ZWJ
            "🦄", // hewan fantasi
            "🤲🏿", // tangan warna kulit gelap
        )
        for (e in corpus) {
            assertNamed(e)
        }
    }

    @Test fun zwjSatuSebutanUtuh() {
        val out = EmojiText.nameAll("👨‍👩‍👧‍👦")
        assertEquals("keluarga: pria, wanita, anak perempuan, anak laki-laki", out)
    }

    @Test fun benderaNamaNegara() {
        assertEquals("bendera: Indonesia", EmojiText.nameAll("🇮🇩"))
    }

    @Test fun keycapBenar() {
        assertEquals("tombol: 1", EmojiText.nameAll("1️⃣"))
        assertEquals("tombol: pagar", EmojiText.nameAll("#️⃣"))
        assertEquals("tombol: 10", EmojiText.nameAll("🔟"))
    }

    @Test fun warnaKulitDisebutkan() {
        val out = EmojiText.nameAll("👍🏽")
        assertTrue(out.contains("jempol ke atas"))
        assertTrue(out.contains("warna kulit sedang"))
    }

    @Test fun teksCampuranUtuh() {
        val out = EmojiText.nameAll("Halo 😀 apa kabar")
        assertTrue(out.startsWith("Halo"))
        assertTrue(out.contains("wajah"))
        assertTrue(out.endsWith("apa kabar"))
    }

    @Test fun emojiBelumBernamaDapatNamaDeskriptif() {
        // Kode poin piktograf yang tidak ada di tabel CLDR id:
        // tetap disebut deskriptif menurut kelompok gambarnya.
        val out = EmojiText.nameAll("🫩") // wajah Unicode baru
        assertTrue(out.isNotBlank())
        assertFalse(out.contains("U+"))
        assertTrue(out.contains("wajah") || out.contains("emoji"))
    }

    @Test fun tabelBesarDariCldr() {
        assertTrue(EmojiNames.NAMES.size >= 4000)
        assertEquals("wajah gembira", EmojiNames.NAMES["😀"])
    }
}
