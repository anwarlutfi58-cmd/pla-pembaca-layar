package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** Uji deteksi konteks web dan pemakaian set per konteks. */
class WebContextTest {
    @Test fun pohonWebViewKeHalaman() {
        val classes = listOf(
            "android.widget.FrameLayout",
            "android.webkit.WebView",
            "android.view.View",
        )
        assertTrue(WebContextDetector.isWebTree(classes))
        assertEquals(WebContextDetector.PAGE, WebContextDetector.contextFor(classes))
    }

    @Test fun pohonAplikasiBiasaKeTampilan() {
        val classes = listOf(
            "android.widget.LinearLayout",
            "android.widget.TextView",
            "androidx.appcompat.widget.SwitchCompat",
            "android.widget.Button",
        )
        assertFalse(WebContextDetector.isWebTree(classes))
        assertEquals(WebContextDetector.VIEW, WebContextDetector.contextFor(classes))
    }

    @Test fun browserCampuranKeHalamanUntukIsiWeb() {
        // Bilah alat aplikasi + isi WebView: konteks Halaman.
        val classes = listOf(
            "android.widget.Toolbar",
            "android.widget.ImageButton",
            "android.widget.EditText",
            "android.webkit.WebView",
            "android.view.View",
        )
        assertEquals(WebContextDetector.PAGE, WebContextDetector.contextFor(classes))
    }

    @Test fun setDipakaiSesuaiKonteks() {
        val pageSet = setOf(0, 16)
        val viewSet = setOf(0, 1)
        assertEquals(pageSet, WebContextDetector.checkedSetFor(true, pageSet, viewSet))
        assertEquals(viewSet, WebContextDetector.checkedSetFor(false, pageSet, viewSet))
    }

    @Test fun siklusMemakaiSetKonteks() {
        val pageChecked = setOf(
            ReadingControls.DEFAULT, ReadingControls.TABLE,
        )
        val viewChecked = setOf(
            ReadingControls.DEFAULT, ReadingControls.WORD,
        )
        // Konteks web: siklus dari Default menuju Tabel (set Halaman).
        val webNext = ReadingControls.cycle(
            ReadingControls.DEFAULT,
            WebContextDetector.checkedSetFor(true, pageChecked, viewChecked),
            1, pageContext = true,
        )
        assertEquals(ReadingControls.TABLE, webNext)
        // Konteks aplikasi: siklus menuju Kata (set Tampilan).
        val viewNext = ReadingControls.cycle(
            ReadingControls.DEFAULT,
            WebContextDetector.checkedSetFor(false, pageChecked, viewChecked),
            1, pageContext = false,
        )
        assertEquals(ReadingControls.WORD, viewNext)
    }

    @Test fun pindahKonteksJatuhKeTercentangPertama() {
        // Kontrol aktif Tabel tidak tercentang di set Tampilan:
        // jatuh ke tercentang pertama set Tampilan.
        val resolved = WebContextDetector.reconcileActive(
            ReadingControls.TABLE,
            setOf(ReadingControls.WORD, ReadingControls.DEFAULT),
        )
        assertEquals(ReadingControls.DEFAULT, resolved)
        // Bila masih tercentang, dipertahankan (keepNavType).
        val kept = WebContextDetector.reconcileActive(
            ReadingControls.WORD,
            setOf(ReadingControls.WORD, ReadingControls.DEFAULT),
        )
        assertEquals(ReadingControls.WORD, kept)
    }

    @Test fun penggolongKhususWeb() {
        assertTrue(
            ElementKinds.TABLE in ElementKinds.kindsOf(
                "android.widget.TableLayout",
            ),
        )
        assertTrue(
            ElementKinds.FORM in ElementKinds.kindsOf(
                "android.widget.EditText",
            ),
        )
        assertTrue(
            ElementKinds.FORM in ElementKinds.kindsOf(
                "android.widget.CheckBox",
            ),
        )
        assertTrue(
            ElementKinds.FORM in ElementKinds.kindsOf(
                "android.widget.RadioButton",
            ),
        )
        assertTrue(
            ElementKinds.FORM in ElementKinds.kindsOf(
                "android.widget.Spinner",
            ),
        )
        // Gambar: hanya yang BERLABEL.
        assertTrue(
            ElementKinds.IMAGE in ElementKinds.kindsOf(
                "android.widget.ImageView", hasLabel = true,
            ),
        )
        assertFalse(
            ElementKinds.IMAGE in ElementKinds.kindsOf(
                "android.widget.ImageView", hasLabel = false,
            ),
        )
        // Landmark dari peran/semantik.
        assertEquals(
            "utama",
            ElementKinds.landmarkRole("android.view.View", "main"),
        )
        assertEquals(
            "navigasi",
            ElementKinds.landmarkRole("android.view.View", "navigation"),
        )
        assertEquals(
            "pencarian",
            ElementKinds.landmarkRole("android.view.View", "search"),
        )
        assertEquals(
            "kaki",
            ElementKinds.landmarkRole("android.view.View", "footer"),
        )
        assertTrue(
            ElementKinds.LANDMARK in ElementKinds.kindsOf(
                "android.view.View", landmarkHint = "main",
            ),
        )
    }
}
