package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class Menu200Test {
    private val empty = emptyMap<String, Any>()

    @Test
    fun defaultsCover200Keys() {
        val total = Menu200.boolDefaults.size +
            Menu200.intDefaults.size + Menu200.stringDefaults.size
        assertEquals(200, total)
    }

    @Test
    fun processTextMoneyPercentHashtag() {
        val v = mapOf<String, Any>(
            "m200_x_money" to true,
            "m200_x_percent" to true,
            "m200_x_hashtag" to true,
        )
        val out = Menu200.processText("Harga Rp150.000 naik 50% #promo", v)
        assertTrue(out.contains("150.000 rupiah"))
        assertTrue(out.contains("50 persen"))
        assertTrue(out.contains("tagar promo"))
    }

    @Test
    fun processTextDigitsAndMax() {
        val v = mapOf<String, Any>(
            "m200_x_digits" to true,
            "m200_x_maxchars" to 0,
        )
        val out = Menu200.processText("Kode 12", v)
        assertTrue(out.contains("satu"))
        assertTrue(out.contains("dua"))
        val v2 = mapOf<String, Any>("m200_x_maxchars" to 5)
        assertEquals(
            "abcde dan seterusnya",
            Menu200.processText("abcdefghij", v2),
        )
    }

    @Test
    fun navAndGestureDefaults() {
        assertTrue(Menu200.navAllowed(empty, 2))
        assertEquals("nav_next", Menu200.gestureFor(empty, "swipe_down"))
        assertEquals(1.0f, Menu200.factor(empty, "rate", "utama"), 0.001f)
    }

    @Test
    fun soundResolutionGroupOverrideCustom() {
        assertEquals(
            "gamelan_up",
            Menu200.resolveSoundFile(empty, "up"),
        )
        val g = mapOf<String, Any>("sound_group" to "ketuk")
        assertEquals("ketuk_up", Menu200.resolveSoundFile(g, "up"))
        val o = mapOf<String, Any>("m200_snd_up" to "gong")
        assertEquals("gong", Menu200.resolveSoundFile(o, "up"))
        val c = mapOf<String, Any>("m200_snd_up" to "custom")
        assertEquals("custom", Menu200.resolveSoundFile(c, "up"))
        assertTrue(Menu200.soundEnabled(empty, "up"))
        val off = mapOf<String, Any>("m200_sndon_up" to false)
        assertFalse(Menu200.soundEnabled(off, "up"))
    }

    @Test
    fun groupsCompleteAndDistinct() {
        assertEquals(4, SoundGroups.groupIds.size)
        assertEquals(28, SoundGroups.events.size)
        for (gid in SoundGroups.groupIds) {
            val insts = SoundGroups.instruments[gid]!!
            assertEquals(28, insts.size)
            assertEquals(28, insts.values.toSet().size)
            for (ev in SoundGroups.events) {
                assertEquals(
                    gid + "_" + ev,
                    SoundGroups.fileFor(gid, ev),
                )
            }
        }
        // Grup berbeda memakai susunan alat berbeda.
        assertFalse(
            SoundGroups.instruments["gamelan"] ==
                SoundGroups.instruments["ketuk"],
        )
    }
}
