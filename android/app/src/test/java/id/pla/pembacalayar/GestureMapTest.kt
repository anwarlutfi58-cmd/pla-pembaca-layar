package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class GestureMapTest {
    @Test fun papanKlipDiGesturBawaan() {
        // Perintah Lutfi: L bawah-kiri = papan klip, L bawah-kanan = menu.
        assertEquals("clipboard_menu", GestureMap.defaultTheme["swipe_down_left"])
        assertEquals("main_menu", GestureMap.defaultTheme["swipe_down_right"])
    }
    @Test fun fungsiBaruAda() {
        val values = GestureMap.defaultTheme.values.toSet()
        assertTrue(values.contains("clipboard_menu"))
        assertTrue(GestureMap.defaultTheme.size >= 17)
    }
    @Test fun tidakAdaFungsiHantu() {
        assertTrue(!GestureMap.defaultTheme.values.contains("voice_assistant"))
    }
}
