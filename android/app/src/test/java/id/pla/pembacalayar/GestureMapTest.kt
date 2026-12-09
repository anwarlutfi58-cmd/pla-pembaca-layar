package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class GestureMapTest {
    @Test fun salinDiGesturBawaan() {
        assertEquals("copy_text", GestureMap.defaultTheme["swipe_down_left"])
    }
    @Test fun fungsiBaruAda() {
        val values = GestureMap.defaultTheme.values.toSet()
        assertTrue(values.contains("copy_text"))
        assertTrue(GestureMap.defaultTheme.size >= 17)
    }
    @Test fun tidakAdaFungsiHantu() {
        assertTrue(!GestureMap.defaultTheme.values.contains("voice_assistant"))
    }
}
