package id.pla.pembacalayar

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** Uji BERLAPIS arah Ronde 5 (cacat 1). Tiap lapisan mengunci
 * tanda arahnya sendiri, supaya satu lapisan yang membalik tanda
 * tidak bisa tertutup lapisan lain:
 * L1 gestur -> fungsi, L2 fungsi -> delta, L3 delta -> indeks,
 * L4 urutan daftar = urutan baca visual. */
class Round5DirectionTest {

    // ---- L1: gestur kanan -> fungsi next, kiri -> prev ----
    @Test fun lapisan1_gesturKananFungsiNext() {
        assertEquals("item_next", GestureMap.defaultTheme["swipe_right"])
        assertEquals("item_prev", GestureMap.defaultTheme["swipe_left"])
        // Peta menu 200 harus searah juga (jalur override gestur).
        assertEquals(
            "item_next",
            Menu200.strVal(Menu200.stringDefaults, "m200_g_swipe_right"),
        )
        assertEquals(
            "item_prev",
            Menu200.strVal(Menu200.stringDefaults, "m200_g_swipe_left"),
        )
    }

    @Test fun lapisan1_menuTidakMembalikGestur() {
        // Menu200.gestureFor tidak boleh kosong untuk gestur arah:
        // kosong berarti jatuh ke tema, nilai bawaan berarti
        // override — keduanya harus item_next/item_prev.
        val v = emptyMap<String, Any>()
        assertEquals("item_next", Menu200.gestureFor(v, "swipe_right"))
        assertEquals("item_prev", Menu200.gestureFor(v, "swipe_left"))
    }

    // ---- L2: fungsi -> delta (pindai sumber layanan) ----
    @Test fun lapisan2_fungsiNextDeltaPositifSemuaJalur() {
        val candidates = listOf(
            "src/main/kotlin/id/pla/pembacalayar/PlaScreenReaderService.kt",
            "app/src/main/kotlin/id/pla/pembacalayar/PlaScreenReaderService.kt",
            "android/app/src/main/kotlin/id/pla/pembacalayar/PlaScreenReaderService.kt",
        )
        val file = candidates.map { java.io.File(it) }.firstOrNull { it.exists() }
        assertTrue("sumber layanan tidak ditemukan", file != null)
        val src = file!!.readText()
        // Gestur: item_next -> elemen +1, item_prev -> elemen -1
        // (jalur tidak dibalik; sumbu yang ditukar "Balik gerakan"
        // adalah vertikal, tandanya tetap konsisten).
        val nextBody = src.substring(
            src.indexOf("\"item_next\" ->"),
            src.indexOf("\"item_next\" ->") + 320,
        )
        assertTrue(nextBody.contains("moveHorizontalElement(1)"))
        assertTrue(nextBody.contains("moveVerticalByControl(1)"))
        val prevBody = src.substring(
            src.indexOf("\"item_prev\" ->"),
            src.indexOf("\"item_prev\" ->") + 320,
        )
        assertTrue(prevBody.contains("moveHorizontalElement(-1)"))
        assertTrue(prevBody.contains("moveVerticalByControl(-1)"))
        // D-pad / panel / headset (dpadExternal): kanan +1, kiri -1.
        val dpad = src.substring(
            src.indexOf("fun dpadExternal"),
            src.indexOf("fun dpadExternal") + 700,
        )
        assertTrue(dpad.contains("\"right\" -> service.moveHorizontalElement(1)"))
        assertTrue(dpad.contains("\"left\" -> service.moveHorizontalElement(-1)"))
        // Tombol perangkat keras D-pad di onKeyEvent.
        assertTrue(
            src.contains(
                "KeyEvent.KEYCODE_DPAD_RIGHT -> moveHorizontalElement(1)",
            ),
        )
        assertTrue(
            src.contains(
                "KeyEvent.KEYCODE_DPAD_LEFT -> moveHorizontalElement(-1)",
            ),
        )
    }

    // ---- L3: delta positif menaikkan indeks ----
    @Test fun lapisan3_deltaPositifIndeksNaik() {
        assertEquals(3, FocusMovement.nextIndex(2, 1, 10, loop = false))
        assertEquals(1, FocusMovement.nextIndex(2, -1, 10, loop = false))
        assertEquals(5, FocusMovement.nextIndex(4, 1, 10, loop = true))
    }

    @Test fun lapisan3_tepiDanBelumFokus() {
        // Tepi tanpa loop: jepit, bukan lompat mundur.
        assertEquals(9, FocusMovement.nextIndex(9, 1, 10, loop = false))
        assertEquals(0, FocusMovement.nextIndex(0, -1, 10, loop = false))
        // Tepi dengan loop: bungkus ke ujung lain.
        assertEquals(0, FocusMovement.nextIndex(9, 1, 10, loop = true))
        assertEquals(9, FocusMovement.nextIndex(0, -1, 10, loop = true))
        // Belum ada fokus: maju -> pertama, mundur -> terakhir.
        assertEquals(0, FocusMovement.nextIndex(-1, 1, 10, loop = false))
        assertEquals(9, FocusMovement.nextIndex(-1, -1, 10, loop = false))
        // Daftar kosong.
        assertEquals(-1, FocusMovement.nextIndex(0, 1, 0, loop = false))
        assertTrue(FocusMovement.wouldExit(9, 1, 10))
        assertFalse(FocusMovement.wouldExit(5, 1, 10))
    }

    // ---- L4: daftar terurut urutan baca visual ----
    private fun box(top: Int, left: Int, h: Int = 40, w: Int = 100) =
        ReadingOrder.Box(top, left, top + h, left + w)

    @Test fun lapisan4_atasKeBawah() {
        // Hierarki menaruh elemen bawah lebih dulu (kasus bilah
        // navigasi / panel bawah yang muncul awal di hierarki):
        // urutan visual harus membetulkannya.
        val boxes = listOf(box(900, 0), box(100, 0), box(500, 0))
        assertEquals(listOf(1, 2, 0), ReadingOrder.sortedIndices(boxes))
    }

    @Test fun lapisan4_satuBarisKiriKeKanan() {
        val boxes = listOf(box(100, 300), box(110, 0), box(90, 150))
        assertEquals(listOf(1, 2, 0), ReadingOrder.sortedIndices(boxes))
    }

    @Test fun lapisan4_barisBerbedaBukanSatuBaris() {
        // Tumpuk tegak kecil (di bawah separuh tinggi) = baris lain.
        val boxes = listOf(box(130, 0), box(100, 200))
        assertEquals(listOf(1, 0), ReadingOrder.sortedIndices(boxes))
    }

    @Test fun lapisan4_kotakKosongMenetapDiSlotnya() {
        val boxes = listOf(null, box(500, 0), box(100, 0))
        val out = ReadingOrder.sortedIndices(boxes)
        assertEquals(0, out[0])
        assertEquals(listOf(2, 1), out.subList(1, 3))
    }

    @Test fun lapisan4_sudahUrutTidakBerubah() {
        val boxes = listOf(box(0, 0), box(100, 0), box(200, 0))
        assertEquals(listOf(0, 1, 2), ReadingOrder.sortedIndices(boxes))
    }
}
