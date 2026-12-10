package id.pla.pembacalayar

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** Uji kelengkapan baca Ronde 4: elemen layak fokus tidak boleh
 * terbuang hanya karena tidak punya teks. */
class ElementCollectionTest {
    @Test fun tanpaTeksTetapiBerlabelContentDescription() {
        val f = ElementCollection.Facts(hasDescription = true)
        assertTrue(ElementCollection.isFocusableCandidate(f))
    }

    @Test fun saklarTanpaTeks() {
        // Saklar: bisa dicentang + fokusable, tanpa teks/label.
        val f = ElementCollection.Facts(checkable = true, focusable = true)
        assertTrue(ElementCollection.isFocusableCandidate(f))
    }

    @Test fun judulTanpaTeks() {
        val f = ElementCollection.Facts(heading = true)
        assertTrue(ElementCollection.isFocusableCandidate(f))
    }

    @Test fun tombolTanpaTeksTetapiBisaDiklik() {
        val f = ElementCollection.Facts(clickable = true)
        assertTrue(ElementCollection.isFocusableCandidate(f))
    }

    @Test fun elemenDapatDiklikBerlabel() {
        val f = ElementCollection.Facts(
            clickable = true, hasDescription = true,
        )
        assertTrue(ElementCollection.isFocusableCandidate(f))
    }

    @Test fun elemenEditLayak() {
        val f = ElementCollection.Facts(editable = true, focusable = true)
        assertTrue(ElementCollection.isFocusableCandidate(f))
    }

    @Test fun fokusableSajaLayak() {
        // Peran tombol/saklar lewat fokus saja (kasus lama terbuang
        // bila exploreMoreFocus mati).
        val f = ElementCollection.Facts(focusable = true)
        assertTrue(ElementCollection.isFocusableCandidate(f))
    }

    @Test fun wadahPolosTidakLayak() {
        val f = ElementCollection.Facts()
        assertFalse(ElementCollection.isFocusableCandidate(f))
    }

    @Test fun keterlihatanDiLuarLipatanTetapDikumpulkan() {
        // Butir daftar di bawah lipatan: isVisibleToUser = false
        // tetapi berbatas layar -> tetap dikumpulkan.
        assertTrue(
            ElementCollection.visibilityPasses(
                visibleToUser = false,
                hasScreenBounds = true,
                readHidden = false,
            ),
        )
        assertFalse(
            ElementCollection.visibilityPasses(
                visibleToUser = false,
                hasScreenBounds = false,
                readHidden = false,
            ),
        )
        assertTrue(
            ElementCollection.visibilityPasses(
                visibleToUser = false,
                hasScreenBounds = false,
                readHidden = true,
            ),
        )
    }
}
