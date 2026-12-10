package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

/** Uji perbaikan bug mode navigasi (laporan uji HP):
 * usap kanan/kiri harus mengikuti jenis yang dipilih pengguna
 * untuk ke-13 jenis, dan jenis aktif adalah pilihan tersimpan
 * pengguna, bukan jenis pertama yang dicentang. */
class NavStrategyTest {
    @Test fun defaultElemen() {
        val p = NavStrategy.planFor(NavStrategy.NAV_DEFAULT)
        assertEquals(NavStrategy.ACTION_ELEMENT, p.action)
    }
    @Test fun salinVertikalMenyalin() {
        // Ronde 4: Salin tetap kontrol (tidak tercentang bawaan);
        // gerak VERTIKAL saat Salin aktif = menyalin teks fokus.
        assertEquals(NavStrategy.ACTION_COPY, NavStrategy.planFor(NavStrategy.NAV_COPY).action)
    }
    @Test fun horizontalSelaluElemenUntukSemuaKontrol() {
        // Kiri/kanan selalu elemen, apa pun kontrol aktifnya.
        for (t in ReadingControls.PAGE_ALL) {
            assertEquals(
                NavStrategy.ACTION_ELEMENT,
                NavStrategy.horizontalPlan().action,
            )
        }
    }
    @Test fun halamanVertikalGulirHalaman() {
        assertEquals(NavStrategy.ACTION_PAGE, NavStrategy.planFor(NavStrategy.NAV_PAGE).action)
    }
    @Test fun kecepatanVolumeVertikalMenyesuaikan() {
        assertEquals(NavStrategy.ACTION_SPEED, NavStrategy.planFor(NavStrategy.NAV_SPEED).action)
        assertEquals(NavStrategy.ACTION_VOLUME, NavStrategy.planFor(NavStrategy.NAV_VOLUME).action)
        // Bawah (delta +1) menaikkan, atas (delta -1) menurunkan.
        assertEquals(1, NavStrategy.adjustSign(1))
        assertEquals(-1, NavStrategy.adjustSign(-1))
    }
    @Test fun webTabelFormulirGambarLandmarkSejenis() {
        assertEquals(ElementKinds.TABLE, NavStrategy.planFor(NavStrategy.NAV_TABLE).kind)
        assertEquals(ElementKinds.FORM, NavStrategy.planFor(NavStrategy.NAV_FORM).kind)
        assertEquals(ElementKinds.IMAGE, NavStrategy.planFor(NavStrategy.NAV_IMAGE).kind)
        assertEquals(ElementKinds.LANDMARK, NavStrategy.planFor(NavStrategy.NAV_LANDMARK).kind)
    }
    @Test fun karakterSatuanHuruf() {
        val p = NavStrategy.planFor(NavStrategy.NAV_CHARACTER)
        assertEquals(NavStrategy.ACTION_TEXT_UNIT, p.action)
        assertEquals(TextUnits.CHARACTER, p.unit)
    }
    @Test fun kataSatuanKata() {
        val p = NavStrategy.planFor(NavStrategy.NAV_WORD)
        assertEquals(NavStrategy.ACTION_TEXT_UNIT, p.action)
        assertEquals(TextUnits.WORD, p.unit)
    }
    @Test fun kalimatSatuanKalimat() {
        // Dulu jatuh ke pindah elemen: cabang Kalimat hilang.
        val p = NavStrategy.planFor(NavStrategy.NAV_SENTENCE)
        assertEquals(NavStrategy.ACTION_TEXT_UNIT, p.action)
        assertEquals(TextUnits.SENTENCE, p.unit)
    }
    @Test fun barisSatuanBaris() {
        // Dulu jatuh ke pindah elemen: cabang Baris hilang.
        val p = NavStrategy.planFor(NavStrategy.NAV_LINE)
        assertEquals(NavStrategy.ACTION_TEXT_UNIT, p.action)
        assertEquals(TextUnits.LINE, p.unit)
    }
    @Test fun paragrafSatuanParagraf() {
        val p = NavStrategy.planFor(NavStrategy.NAV_PARAGRAPH)
        assertEquals(NavStrategy.ACTION_TEXT_UNIT, p.action)
        assertEquals(TextUnits.PARAGRAPH, p.unit)
    }
    @Test fun terjemahanKhusus() {
        assertEquals(NavStrategy.ACTION_TRANSLATED, NavStrategy.planFor(NavStrategy.NAV_TRANSLATE).action)
    }
    @Test fun judulSejenis() {
        val p = NavStrategy.planFor(NavStrategy.NAV_HEADING)
        assertEquals(NavStrategy.ACTION_SAME_KIND, p.action)
        assertEquals(ElementKinds.HEADING, p.kind)
    }
    @Test fun tautanSejenis() {
        val p = NavStrategy.planFor(NavStrategy.NAV_LINK)
        assertEquals(NavStrategy.ACTION_SAME_KIND, p.action)
        assertEquals(ElementKinds.LINK, p.kind)
    }
    @Test fun tombolSejenis() {
        val p = NavStrategy.planFor(NavStrategy.NAV_BUTTON)
        assertEquals(NavStrategy.ACTION_SAME_KIND, p.action)
        assertEquals(ElementKinds.BUTTON, p.kind)
    }
    @Test fun daftarSejenis() {
        val p = NavStrategy.planFor(NavStrategy.NAV_LIST)
        assertEquals(NavStrategy.ACTION_SAME_KIND, p.action)
        assertEquals(ElementKinds.LIST, p.kind)
    }
    @Test fun kontrolSejenis() {
        val p = NavStrategy.planFor(NavStrategy.NAV_CONTROL)
        assertEquals(NavStrategy.ACTION_SAME_KIND, p.action)
        assertEquals(ElementKinds.CONTROL, p.kind)
    }
    @Test fun semuaKontrolPunyaRencanaVertikal() {
        for (t in ReadingControls.PAGE_ALL) {
            val p = NavStrategy.planFor(t)
            assertEquals(true, p.action in 0..7)
        }
    }
    @Test fun aktifPilihanPenggunaMenang() {
        // Dulu: loadPrefs selalu mengambil jenis pertama dicentang.
        assertEquals(8, NavStrategy.resolveActive(8, setOf(0, 1, 2, 3, 6, 7, 8)))
        assertEquals(12, NavStrategy.resolveActive(12, setOf(0, 12)))
        assertEquals(3, NavStrategy.resolveActive(3, setOf(3)))
    }
    @Test fun aktifBelumMemilihIkutCentangPertama() {
        assertEquals(0, NavStrategy.resolveActive(-1, setOf(0, 1, 2, 3, 6, 7)))
        assertEquals(2, NavStrategy.resolveActive(-1, setOf(2, 6)))
    }
    @Test fun aktifPilihanSudahDicabutIkutCentangPertama() {
        assertEquals(0, NavStrategy.resolveActive(9, setOf(0, 1)))
    }
    @Test fun aktifSetKosongDefault() {
        assertEquals(0, NavStrategy.resolveActive(8, emptySet()))
    }
    @Test fun modeBacaMengaktifkanJenis() {
        assertEquals(NavStrategy.NAV_CHARACTER, NavStrategy.navTypeForGranularity(0))
        assertEquals(NavStrategy.NAV_WORD, NavStrategy.navTypeForGranularity(1))
        assertEquals(NavStrategy.NAV_SENTENCE, NavStrategy.navTypeForGranularity(2))
        assertEquals(NavStrategy.NAV_LINE, NavStrategy.navTypeForGranularity(3))
        assertEquals(NavStrategy.NAV_PARAGRAPH, NavStrategy.navTypeForGranularity(4))
    }
    @Test fun golonganKontrolTidakTertukarTombol() {
        assertEquals("kontrol", ElementKinds.classify("android.widget.RadioButton"))
        assertEquals("kontrol", ElementKinds.classify("androidx.appcompat.widget.SwitchCompat"))
        assertEquals("kontrol", ElementKinds.classify("android.widget.ToggleButton"))
        assertEquals("tombol", ElementKinds.classify("android.widget.Button"))
        assertEquals("tombol", ElementKinds.classify("android.widget.ImageButton"))
        assertNull(ElementKinds.classify("android.widget.TextView"))
    }
}
