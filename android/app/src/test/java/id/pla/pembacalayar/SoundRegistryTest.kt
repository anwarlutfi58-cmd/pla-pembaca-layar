package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class SoundRegistryTest {
    @Test fun lebihDari20() {
        assertTrue(SoundRegistry.entries.size > 20)
    }
    @Test fun unik() {
        assertEquals(SoundRegistry.entries.size, SoundRegistry.ids().toSet().size)
    }
    @Test fun bawaanValid() {
        assertTrue(SoundRegistry.isValid("saron"))
        assertTrue(SoundRegistry.isValid("gong"))
        assertTrue(SoundRegistry.isValid("kendang"))
    }
}
