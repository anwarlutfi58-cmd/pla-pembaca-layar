package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * Uji ronde 6 (keamanan): kunci peka tidak ikut cadangan berkas,
 * endpoint model AI wajib HTTPS.
 */
class SecurityPolicyTest {

    @Test
    fun kunciPekaDikenali() {
        assertTrue(SecurityPolicy.isSensitivePrefKey("ai_api_key"))
        assertTrue(SecurityPolicy.isSensitivePrefKey("clip_history"))
        assertTrue(SecurityPolicy.isSensitivePrefKey("f3_speech_history"))
        assertTrue(SecurityPolicy.isSensitivePrefKey("f3_notif_history"))
    }

    @Test
    fun kunciBiasaBukanPeka() {
        assertFalse(SecurityPolicy.isSensitivePrefKey("speech_rate"))
        assertFalse(SecurityPolicy.isSensitivePrefKey("dictionary"))
        assertFalse(SecurityPolicy.isSensitivePrefKey("ai_endpoint"))
        assertFalse(SecurityPolicy.isSensitivePrefKey("ai_model"))
        assertEquals(4, SecurityPolicy.SENSITIVE_PREF_KEYS.size)
    }

    @Test
    fun endpointHttpsBoleh() {
        assertNull(
            SecurityPolicy.aiEndpointError(
                "https://api.contoh.com/v1/chat/completions",
            ),
        )
        assertNull(
            SecurityPolicy.aiEndpointError("  https://api.contoh.com  "),
        )
        assertNull(
            SecurityPolicy.aiEndpointError("HTTPS://api.contoh.com/v1"),
        )
    }

    @Test
    fun endpointHttpDitolak() {
        val err = SecurityPolicy.aiEndpointError(
            "http://api.contoh.com/v1/chat/completions",
        )
        assertNotNull(err)
        assertTrue(err!!.contains("https"))
    }

    @Test
    fun endpointTanpaSkemaDitolak() {
        assertNotNull(SecurityPolicy.aiEndpointError("api.contoh.com/v1"))
        assertNotNull(SecurityPolicy.aiEndpointError(""))
        assertNotNull(SecurityPolicy.aiEndpointError("https://"))
        assertNotNull(SecurityPolicy.aiEndpointError("ftp://api.contoh.com"))
    }
}
