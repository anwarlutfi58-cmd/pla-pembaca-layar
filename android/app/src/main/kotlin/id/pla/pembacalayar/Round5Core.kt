package id.pla.pembacalayar

import android.accessibilityservice.AccessibilityService
import android.view.accessibility.AccessibilityEvent

/** Inti murni Ronde 5: perilaku dasar pembaca layar menurut
 * rujukan di REFERENCES5.md. Semua objek di berkas ini murni dan
 * diuji unit berlapis (Round5DirectionTest, Round5ServiceTest). */

/** Urutan baca VISUAL (cacat 1): TalkBack melintasi elemen
 * mengikuti urutan visual layar — atas ke bawah, dan di dalam
 * satu baris kiri ke kanan — bukan urutan mentah hierarki
 * tampilan. Pengumpulan DFS hierarki bisa menaruh elemen bawah
 * layar (mis. bilah navigasi) atau elemen kanan lebih dulu,
 * sehingga usap kanan terasa berjalan mundur. */
object ReadingOrder {
    data class Box(val top: Int, val left: Int, val bottom: Int, val right: Int)

    /** Indeks [boxes] sesudah diurutkan visual. Kotak kosong
     * (null) mempertahankan slot relatifnya: hanya elemen
     * berkotak yang ditata ulang di antara slot berkotak. */
    fun sortedIndices(boxes: List<Box?>): List<Int> {
        val boxed = boxes.indices.filter { boxes[it] != null }
        val sortedBoxed = boxed.sortedWith { a, b ->
            compareVisual(boxes[a]!!, boxes[b]!!)
        }
        val result = boxes.indices.toMutableList()
        for ((slot, src) in boxed.zip(sortedBoxed)) {
            result[slot] = src
        }
        return result
    }

    /** Banding visual dua kotak: yang barisnya lebih atas dulu;
     * dua kotak satu baris bila rentang tegaknya bertumpuk lebih
     * dari separuh tinggi kotak yang lebih pendek. Di dalam satu
     * baris, yang lebih kiri dulu. */
    fun compareVisual(a: Box, b: Box): Int {
        val overlap = minOf(a.bottom, b.bottom) - maxOf(a.top, b.top)
        val minHeight = minOf(a.bottom - a.top, b.bottom - b.top)
        val sameRow = minHeight > 0 && overlap * 2 > minHeight
        if (sameRow) {
            if (a.left != b.left) return a.left - b.left
            return a.top - b.top
        }
        return a.top - b.top
    }
}

/** Aritmetika gerak fokus (cacat 1, lapisan gerak): delta positif
 * SELALU menaikkan indeks (berikutnya), delta negatif SELALU
 * menurunkannya (sebelumnya). Satu-satunya tempat tanda arah
 * indeks ditentukan untuk jalur usap, D-pad, panel, dan headset. */
object FocusMovement {
    /** Indeks berikut dari [current] sejauh [step] di daftar
     * sebesar [size]. [loop] membungkus ke ujung lain; tanpa loop
     * indeks dijepit di tepi. current < 0 (belum ada fokus):
     * maju -> elemen pertama, mundur -> elemen terakhir. */
    fun nextIndex(current: Int, step: Int, size: Int, loop: Boolean): Int {
        if (size <= 0) return -1
        if (current < 0) return if (step >= 0) 0 else size - 1
        val raw = current + step
        if (raw in 0 until size) return raw
        if (loop) return if (raw < 0) size - 1 else 0
        return raw.coerceIn(0, size - 1)
    }

    /** Apakah gerak dari [current] sejauh [step] keluar daftar
     * (dipakai jalur gulir-otomatis di tepi halaman). */
    fun wouldExit(current: Int, step: Int, size: Int): Boolean {
        if (size <= 0 || current < 0) return false
        val raw = current + step
        return raw < 0 || raw >= size
    }
}

/** Pemetaan fungsi -> konstanta aksi global resmi (cacat 4).
 * Nilai harus sama persis dengan konstanta AccessibilityService;
 * diuji terhadap konstanta aslinya di Round5ServiceTest. */
object GlobalActionMap {
    val byFunction: Map<String, Int> = mapOf(
        "back" to AccessibilityService.GLOBAL_ACTION_BACK,
        "home" to AccessibilityService.GLOBAL_ACTION_HOME,
        "recents" to AccessibilityService.GLOBAL_ACTION_RECENTS,
        "notifications" to AccessibilityService.GLOBAL_ACTION_NOTIFICATIONS,
        "quick_settings" to AccessibilityService.GLOBAL_ACTION_QUICK_SETTINGS,
        "power_dialog" to AccessibilityService.GLOBAL_ACTION_POWER_DIALOG,
        "lock_screen" to AccessibilityService.GLOBAL_ACTION_LOCK_SCREEN,
        "screenshot" to AccessibilityService.GLOBAL_ACTION_TAKE_SCREENSHOT,
    )

    fun actionFor(function: String): Int? = byFunction[function]
}

/** Konfigurasi layanan yang wajib (cacat 2): jenis peristiwa dan
 * bendera yang diminta layanan, satu sumber untuk XML dan untuk
 * setServiceInfo() saat tersambung. */
object ServiceConfig5 {
    val eventTypes: Int =
        AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED or
            AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED or
            AccessibilityEvent.TYPE_VIEW_FOCUSED or
            AccessibilityEvent.TYPE_VIEW_CLICKED or
            AccessibilityEvent.TYPE_VIEW_SELECTED or
            AccessibilityEvent.TYPE_VIEW_TEXT_CHANGED or
            AccessibilityEvent.TYPE_VIEW_SCROLLED or
            AccessibilityEvent.TYPE_NOTIFICATION_STATE_CHANGED or
            AccessibilityEvent.TYPE_VIEW_HOVER_ENTER or
            AccessibilityEvent.TYPE_VIEW_HOVER_EXIT or
            AccessibilityEvent.TYPE_VIEW_ACCESSIBILITY_FOCUSED or
            AccessibilityEvent.TYPE_VIEW_ACCESSIBILITY_FOCUS_CLEARED or
            AccessibilityEvent.TYPE_TOUCH_EXPLORATION_GESTURE_START or
            AccessibilityEvent.TYPE_TOUCH_EXPLORATION_GESTURE_END or
            AccessibilityEvent.TYPE_TOUCH_INTERACTION_START or
            AccessibilityEvent.TYPE_TOUCH_INTERACTION_END or
            AccessibilityEvent.TYPE_GESTURE_DETECTION_START or
            AccessibilityEvent.TYPE_GESTURE_DETECTION_END or
            AccessibilityEvent.TYPE_WINDOWS_CHANGED

    const val NOTIFICATION_TIMEOUT_MS = 0
}

/** Pengumuman jendela baru dari PERISTIWA itu sendiri (cacat 3):
 * label fokus awal diambil dari teks peristiwa atau label sumber
 * peristiwa — fungsi ini sengaja TIDAK menerima daftar elemen,
 * jadi pengumuman tidak bisa menunggu pembangunan daftar. */
object WindowAnnouncement {
    fun immediateLabel(eventTexts: List<String>, sourceLabel: String?): String? {
        val fromSource = sourceLabel?.trim().orEmpty()
        if (fromSource.isNotBlank()) return fromSource
        val fromEvent = eventTexts.joinToString(" ").trim()
        return fromEvent.ifBlank { null }
    }
}

/** Target pengaktifan ketuk ganda (cacat 4): elemen yang
 * difokuskan SISTEM menang, lalu elemen terakhir yang dijelajahi
 * jari (hover), terakhir elemen daftar internal. Dulu hanya
 * daftar internal yang diklik, sehingga tombol bilah navigasi
 * (jendela SystemUI, tidak ada di daftar jendela aplikasi) tidak
 * pernah bereaksi. */
object ActivationTarget {
    fun <T> choose(systemFocused: T?, hovered: T?, listed: T?): T? =
        systemFocused ?: hovered ?: listed
}

/** Teks siklus hidup persis ketetapan Lutfi (cacat 5). */
object LifecycleSpeech {
    const val ON_TEXT = "PLA Pembaca Layar aktif"
    const val OFF_TEXT = "PLA Pembaca Layar non aktif"

    /** Apakah kalimat ini persis salah satu teks siklus hidup
     * (dipakai uji pindai jalur nyala: tidak boleh ada ucapan
     * pembuka lain di announceAfterInit). */
    fun isLifecycleText(text: String): Boolean =
        text == ON_TEXT || text == OFF_TEXT
}
