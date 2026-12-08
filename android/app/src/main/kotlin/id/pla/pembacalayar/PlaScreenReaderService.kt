package id.pla.pembacalayar

import android.accessibilityservice.AccessibilityService
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioManager
import android.media.ToneGenerator
import android.os.BatteryManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.HandlerThread
import android.os.SystemClock
import android.provider.Settings
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.UUID

/**
 * Inti PLA Pembaca Layar: layanan aksesibilitas Android.
 *
 * CATATAN JUJUR: bagian inilah yang benar-benar membaca layar, dan
 * bagian ini TIDAK BISA ditulis dengan Dart. Dart/Flutter hanya
 * dipakai untuk tampilan aplikasi dan pengaturan; layanan ini ditulis
 * dengan Kotlin dan dihubungkan ke Dart lewat MethodChannel di
 * [MainActivity].
 *
 * Cara kerja, meniru CSR (Commentary Screen Reader / Jieshuo):
 * - Jelajahi layar dengan sentuhan: elemen di bawah jari dibacakan.
 * - Geser bawah = elemen berikut, geser atas = elemen sebelumnya
 *   (skema bawaan CSR; bisa dibalik di Pengaturan).
 * - Ketuk dua kali = mengaktifkan elemen yang difokus.
 * - Geser atas/bawah mengganti mode baca huruf/kata/baris (dalam
 *   skema yang dibalik; dalam skema CSR, mode baca diganti lewat
 *   menu aksi atau Pengaturan).
 * - Geser bawah lalu kanan = menu global, geser atas lalu kanan =
 *   menu aksi elemen.
 * - Ucapan baru SELALU memotong ucapan lama (QUEUE_FLUSH) supaya
 *   respons terasa cepat seperti CSR; ucapan lama tidak menumpuk.
 *
 * Hemat baterai dan memori:
 * - Tidak ada polling: semua kerja dipicu peristiwa aksesibilitas.
 * - Daftar elemen dihitung di benang latar (HandlerThread), bukan
 *   di benang utama, dan dibatasi (kedalaman 20, paling banyak 500
 *   elemen) supaya layar yang sangat besar tidak membuat lambat.
 * - Daftar elemen hanya dibangun ulang saat isi jendela berubah,
 *   dengan jeda paling cepat 250 ms.
 * - Satu mesin TTS dipakai bersama untuk semua ucapan.
 *
 * Perlindungan latar belakang:
 * - Layanan berjalan sebagai layanan latar depan dengan notifikasi
 *   tetap, supaya sistem tidak mudah mematikan prosesnya.
 * - [onTaskRemoved] menjadwalkan pemeriksaan ulang; [PlaBootReceiver]
 *   memeriksa sesudah HP dinyalakan ulang.
 * - Pengecualian optimasi baterai diminta lewat aplikasi (lihat
 *   [MainActivity]) supaya Doze tidak mematikan layanan.
 * - Jujur: siklus hidup AccessibilityService dimiliki sistem.
 *   `START_STICKY` dan alarm di sini hanya lapisan tambahan;
 *   yang benar-benar menjaga layanan tetap hidup adalah notifikasi
 *   latar depan + pengecualian baterai + layanan tetap diaktifkan
 *   di Pengaturan Aksesibilitas.
 */
class PlaScreenReaderService : AccessibilityService() {

    companion object {
        const val PREFS_NAME = "pla_pembaca_layar"
        const val SERVICE_ID = "id.pla.pembacalayar/.PlaScreenReaderService"

        @Volatile
        var instance: PlaScreenReaderService? = null
            private set

        fun isEnabled(context: Context): Boolean {
            val enabled = Settings.Secure.getString(
                context.contentResolver,
                Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
            ) ?: return false
            return enabled.split(":").any { it == SERVICE_ID }
        }

        fun isRunning(): Boolean = instance != null

        fun isReading(): Boolean = instance?.readingEnabled == true

        fun setReading(enabled: Boolean): Boolean {
            val service = instance ?: return false
            service.setReading(enabled)
            return true
        }

        fun speakExternal(text: String) {
            instance?.speak(text, interrupt = true)
        }

        fun stopSpeakingExternal() {
            instance?.tts?.stop()
        }

        fun readCurrentScreenExternal() {
            instance?.readWholeScreen()
        }

        fun readStatusExternal() {
            instance?.readClockAndBattery()
        }

        fun goBackExternal() {
            instance?.performGlobalAction(GLOBAL_ACTION_BACK)
        }

        fun goHomeExternal() {
            instance?.performGlobalAction(GLOBAL_ACTION_HOME)
        }
    }

    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var toneGen: ToneGenerator? = null

    private lateinit var workerThread: HandlerThread
    private lateinit var workerHandler: Handler

    private val nodeLock = Any()
    private var nodeList: List<AccessibilityNodeInfo> = emptyList()
    private var focusIndex = -1
    private var lastRebuildMs = 0L

    // Pengaturan (dimuat dari SharedPreferences "pla_pembaca_layar").
    private var rate = 1.0f
    private var pitch = 1.0f
    private var volume = 1.0f
    private var languageTag = "id-ID"
    private var granularity = 1 // 0 huruf, 1 kata, 2 baris
    private var verbosity = 1 // 0 label saja, 1 label + petunjuk
    private var earcons = true
    private var invertGestures = false
    private var autoReadNotifications = true
    private var notificationVoice = true
    private var readingEnabled = false

    // Keadaan menu lisan (menu global / menu aksi / menu tambahan).
    private enum class MenuKind { NONE, GLOBAL, ACTION, EXTRA }

    private var menuKind = MenuKind.NONE
    private var menuItems: List<String> = emptyList()
    private var menuIndex = 0

    // Keadaan baca teks per satuan (huruf/kata/baris).
    private var currentText = ""
    private var unitIndex = -1

    // ------------------------------------------------------------------
    // Siklus hidup layanan
    // ------------------------------------------------------------------

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        loadPrefs()
        workerThread = HandlerThread("PlaReaderWorker").apply { start() }
        workerHandler = Handler(workerThread.looper)
        tts = TextToSpeech(this) { status ->
            if (status == TextToSpeech.SUCCESS) {
                ttsReady = true
                applyTtsSettings()
                tts?.setOnUtteranceProgressListener(
                    object : UtteranceProgressListener() {
                        override fun onStart(utteranceId: String?) {}
                        override fun onDone(utteranceId: String?) {}
                        @Deprecated("Deprecated in Java")
                        override fun onError(utteranceId: String?) {}
                    },
                )
            }
        }
        startForegroundNotification()
        rebuildNodesAsync()
        if (readingEnabled) {
            speak("PLA Pembaca Layar aktif.", interrupt = true)
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // Lapisan tambahan: minta sistem menghidupkan ulang layanan bila
        // prosesnya mati. Untuk AccessibilityService, yang mengikat
        // layanan adalah sistem sendiri bila layanan masih diaktifkan.
        return START_STICKY
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        super.onTaskRemoved(rootIntent)
        // Jadwalkan pemeriksaan ulang beberapa detik lagi. Bila layanan
        // ternyata mati padahal masih diaktifkan, pengguna diberitahu.
        try {
            val alarm = getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(this, PlaRestartReceiver::class.java)
            val pending = PendingIntent.getBroadcast(
                this,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or
                    PendingIntent.FLAG_IMMUTABLE,
            )
            alarm.setAndAllowWhileIdle(
                AlarmManager.ELAPSED_REALTIME_WAKEUP,
                SystemClock.elapsedRealtime() + 3000,
                pending,
            )
        } catch (_: Exception) {
            // Alarm tidak penting sampai menggagalkan layanan.
        }
    }

    override fun onInterrupt() {
        tts?.stop()
    }

    override fun onDestroy() {
        try {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } catch (_: Exception) {
        }
        tts?.stop()
        tts?.shutdown()
        tts = null
        toneGen?.release()
        toneGen = null
        synchronized(nodeLock) {
            nodeList.forEach { it.recycle() }
            nodeList = emptyList()
        }
        if (::workerThread.isInitialized) {
            workerThread.quitSafely()
        }
        if (instance === this) {
            instance = null
        }
        super.onDestroy()
    }

    // ------------------------------------------------------------------
    // Notifikasi latar depan
    // ------------------------------------------------------------------

    private fun startForegroundNotification() {
        try {
            val notification = PlaNotif.foregroundNotification(this)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(
                    PlaNotif.FOREGROUND_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
                )
            } else {
                @Suppress("DEPRECATION")
                startForeground(PlaNotif.FOREGROUND_ID, notification)
            }
        } catch (_: Exception) {
            // Tanpa notifikasi latar depan, layanan tetap berjalan,
            // hanya lebih mudah dimatikan sistem.
        }
    }

    // ------------------------------------------------------------------
    // Pengaturan
    // ------------------------------------------------------------------

    fun loadPrefs() {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        rate = prefs.getFloat("rate", 1.0f)
        pitch = prefs.getFloat("pitch", 1.0f)
        volume = prefs.getFloat("volume", 1.0f)
        languageTag = prefs.getString("language", "id-ID") ?: "id-ID"
        granularity = prefs.getInt("granularity", 1)
        verbosity = prefs.getInt("verbosity", 1)
        earcons = prefs.getBoolean("earcons", true)
        invertGestures = prefs.getBoolean("invert_gestures", false)
        autoReadNotifications = prefs.getBoolean("auto_read_notifications", true)
        notificationVoice = prefs.getBoolean("notification_voice", true)
        readingEnabled = prefs.getBoolean("reading_enabled", false)
    }

    /** Dipanggil MainActivity sesudah Dart mengubah pengaturan. */
    fun applySettingsFromPrefs() {
        loadPrefs()
        applyTtsSettings()
    }

    private fun applyTtsSettings() {
        val engine = tts ?: return
        if (!ttsReady) {
            return
        }
        val parts = languageTag.split("-", "_")
        val locale = if (parts.size >= 2) {
            Locale(parts[0], parts[1])
        } else {
            Locale(parts[0])
        }
        val available = engine.isLanguageAvailable(locale)
        if (available >= TextToSpeech.LANG_AVAILABLE) {
            engine.language = locale
        }
        engine.setSpeechRate(rate.coerceIn(0.5f, 2.0f))
        engine.setPitch(pitch.coerceIn(0.5f, 2.0f))
        // TextToSpeech tidak punya setVolume: volume diatur lewat
        // parameter ucapan KEY_PARAM_VOLUME saat speak() dipanggil.
    }

    fun setReading(enabled: Boolean) {
        readingEnabled = enabled
        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putBoolean("reading_enabled", enabled)
            .apply()
        if (!enabled) {
            tts?.stop()
            closeMenu(silent = true)
        } else {
            speak("Membaca dimulai.", interrupt = true)
        }
    }

    // ------------------------------------------------------------------
    // Ucapan (TTS): ucapan baru selalu memotong ucapan lama
    // ------------------------------------------------------------------

    fun speak(text: String, interrupt: Boolean = true, useNotificationVoice: Boolean = false) {
        val engine = tts ?: return
        if (!ttsReady || text.isBlank()) {
            return
        }
        if (useNotificationVoice && notificationVoice) {
            engine.setPitch((pitch + 0.4f).coerceAtMost(2.0f))
        } else {
            engine.setPitch(pitch.coerceIn(0.5f, 2.0f))
        }
        val mode = if (interrupt) {
            TextToSpeech.QUEUE_FLUSH
        } else {
            TextToSpeech.QUEUE_ADD
        }
        val params = Bundle().apply {
            putFloat(
                TextToSpeech.Engine.KEY_PARAM_VOLUME,
                volume.coerceIn(0.1f, 1.0f),
            )
        }
        engine.speak(
            text,
            mode,
            params,
            "pla-" + UUID.randomUUID().toString(),
        )
    }

    private fun beep() {
        if (!earcons) {
            return
        }
        try {
            if (toneGen == null) {
                toneGen = ToneGenerator(AudioManager.STREAM_MUSIC, 50)
            }
            toneGen?.startTone(ToneGenerator.TONE_PROP_BEEP, 60)
        } catch (_: Exception) {
        }
    }

    // ------------------------------------------------------------------
    // Peristiwa aksesibilitas
    // ------------------------------------------------------------------

    override fun onAccessibilityEvent(event: AccessibilityEvent) {
        if (!readingEnabled) {
            return
        }
        when (event.eventType) {
            AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED -> {
                rebuildNodesAsync()
                val title = event.text.joinToString(" ").trim()
                if (title.isNotBlank()) {
                    speak("Layar $title.", interrupt = true)
                }
            }
            AccessibilityEvent.TYPE_VIEW_FOCUSED,
            AccessibilityEvent.TYPE_VIEW_SELECTED,
            AccessibilityEvent.TYPE_VIEW_CLICKED -> {
                val node = event.source ?: return
                speakNode(node, interrupt = true)
            }
            AccessibilityEvent.TYPE_VIEW_TEXT_CHANGED -> {
                val node = event.source ?: return
                val text = node.text?.toString()?.trim().orEmpty()
                if (text.isNotEmpty()) {
                    speak(text, interrupt = true)
                }
            }
            AccessibilityEvent.TYPE_NOTIFICATION_STATE_CHANGED -> {
                if (!autoReadNotifications) {
                    return
                }
                val text = event.text.joinToString(" ").trim()
                if (text.isNotEmpty()) {
                    speak(
                        "Notifikasi. $text",
                        interrupt = false,
                        useNotificationVoice = true,
                    )
                }
            }
            AccessibilityEvent.TYPE_VIEW_SCROLLED,
            AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED -> {
                rebuildNodesAsync()
            }
        }
    }

    // ------------------------------------------------------------------
    // Daftar elemen (dihitung di benang latar)
    // ------------------------------------------------------------------

    private fun rebuildNodesAsync() {
        if (!::workerHandler.isInitialized) {
            return
        }
        val now = SystemClock.uptimeMillis()
        if (now - lastRebuildMs < 250) {
            return
        }
        lastRebuildMs = now
        workerHandler.post {
            val fresh = mutableListOf<AccessibilityNodeInfo>()
            try {
                collectNodes(rootInActiveWindow, 0, fresh)
            } catch (_: Exception) {
            }
            synchronized(nodeLock) {
                nodeList.forEach { it.recycle() }
                nodeList = fresh
                if (focusIndex >= fresh.size) {
                    focusIndex = fresh.size - 1
                }
            }
        }
    }

    private fun collectNodes(
        node: AccessibilityNodeInfo?,
        depth: Int,
        out: MutableList<AccessibilityNodeInfo>,
    ) {
        if (node == null || depth > 20 || out.size >= 500) {
            node?.recycle()
            return
        }
        val keep = node.isVisibleToUser &&
            (node.text != null ||
                node.contentDescription != null ||
                node.isClickable ||
                node.isCheckable)
        if (keep) {
            out.add(node)
        }
        for (i in 0 until node.childCount) {
            collectNodes(node.getChild(i), depth + 1, out)
        }
        if (!keep) {
            node.recycle()
        }
    }

    private fun nodeText(node: AccessibilityNodeInfo): String? {
        val label = node.contentDescription?.toString()?.trim()
            ?.takeIf { it.isNotBlank() }
            ?: node.text?.toString()?.trim()?.takeIf { it.isNotBlank() }
        if (label == null) {
            return null
        }
        if (verbosity == 0) {
            return label
        }
        val hint = when {
            node.isCheckable -> if (node.isChecked) {
                "Kotak centang, sudah dicentang."
            } else {
                "Kotak centang, belum dicentang."
            }
            node.isClickable -> "Tombol. Ketuk dua kali untuk mengaktifkan."
            node.isEditable -> "Kolom tulisan. Ketuk dua kali untuk menulis."
            node.isScrollable -> "Dapat digulir."
            else -> ""
        }
        return if (hint.isEmpty()) label else "$label. $hint"
    }

    private fun speakNode(node: AccessibilityNodeInfo, interrupt: Boolean) {
        val text = nodeText(node) ?: return
        currentText = node.text?.toString().orEmpty()
        unitIndex = -1
        speak(text, interrupt = interrupt)
    }

    // ------------------------------------------------------------------
    // Navigasi fokus
    // ------------------------------------------------------------------

    private fun moveFocus(delta: Int, jump: Int = 1) {
        val nodes = synchronized(nodeLock) { nodeList.toList() }
        if (nodes.isEmpty()) {
            speak("Tidak ada elemen di layar ini.", interrupt = true)
            return
        }
        val step = delta * jump
        val next = if (focusIndex < 0) {
            if (step > 0) 0 else nodes.size - 1
        } else {
            (focusIndex + step).coerceIn(0, nodes.size - 1)
        }
        focusIndex = next
        val node = nodes[next]
        try {
            node.performAction(AccessibilityNodeInfo.ACTION_ACCESSIBILITY_FOCUS)
        } catch (_: Exception) {
        }
        beep()
        speakNode(node, interrupt = true)
    }

    private fun activateFocused() {
        val node = synchronized(nodeLock) {
            nodeList.getOrNull(focusIndex)
        } ?: run {
            speak("Belum ada elemen yang difokus.", interrupt = true)
            return
        }
        val clicked = try {
            node.performAction(AccessibilityNodeInfo.ACTION_CLICK)
        } catch (_: Exception) {
            false
        }
        if (clicked) {
            beep()
            speak("Diaktifkan.", interrupt = true)
        } else {
            speak("Elemen ini tidak bisa diaktifkan.", interrupt = true)
        }
    }

    private fun moveByUnit(delta: Int) {
        if (currentText.isBlank()) {
            moveFocus(delta, jump = 10)
            return
        }
        val units: List<String> = when (granularity) {
            0 -> currentText.map { it.toString() }
            2 -> currentText.split("\n").filter { it.isNotBlank() }
            else -> currentText.split("\\s+".toRegex())
                .filter { it.isNotBlank() }
        }
        if (units.isEmpty()) {
            return
        }
        val next = if (unitIndex < 0) {
            if (delta > 0) 0 else units.size - 1
        } else {
            (unitIndex + delta).coerceIn(0, units.size - 1)
        }
        unitIndex = next
        val unit = units[next]
        val spoken = when (granularity) {
            0 -> "Huruf $unit"
            2 -> "Baris $unit"
            else -> unit
        }
        speak(spoken, interrupt = true)
    }

    private fun cycleGranularity(delta: Int) {
        val names = arrayOf("Huruf", "Kata", "Baris")
        granularity = (granularity + delta).mod(3)
        unitIndex = -1
        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putInt("granularity", granularity)
            .apply()
        speak("Mode baca: ${names[granularity]}.", interrupt = true)
    }

    // ------------------------------------------------------------------
    // Baca seluruh layar, jam, dan baterai
    // ------------------------------------------------------------------

    fun readWholeScreen() {
        val nodes = synchronized(nodeLock) { nodeList.toList() }
        if (nodes.isEmpty()) {
            rebuildNodesAsync()
            speak("Layar masih dibaca, coba lagi sebentar lagi.", interrupt = true)
            return
        }
        val text = nodes.mapNotNull { nodeText(it) }
            .joinToString(". ")
            .trim()
        if (text.isBlank()) {
            speak("Tidak ada teks di layar ini.", interrupt = true)
            return
        }
        // TTS membatasi panjang satu ucapan; potong per 900 karakter
        // dan antrekan sisanya supaya seluruh layar terbaca.
        var first = true
        text.chunked(900).forEach { part ->
            speak(part, interrupt = first)
            first = false
        }
    }

    fun readClockAndBattery() {
        val time = SimpleDateFormat("HH.mm", Locale("id", "ID"))
            .format(Date())
        val batteryManager =
            getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        val level = batteryManager.getIntProperty(
            BatteryManager.BATTERY_PROPERTY_CAPACITY,
        )
        val batteryText = if (level >= 0) {
            "Baterai $level persen."
        } else {
            "Baterai tidak diketahui."
        }
        speak("Sekarang pukul $time. $batteryText", interrupt = true)
    }

    // ------------------------------------------------------------------
    // Menu lisan (menu global dan menu aksi, ala CSR)
    // ------------------------------------------------------------------

    private fun openMenu(kind: MenuKind, items: List<String>, title: String) {
        menuKind = kind
        menuItems = items
        menuIndex = 0
        speak(
            "$title. ${items[0]}. Geser kanan untuk pindah, ketuk dua kali untuk memilih.",
            interrupt = true,
        )
    }

    private fun openGlobalMenu() {
        openMenu(
            MenuKind.GLOBAL,
            listOf(
                "Pengaturan suara",
                "Pengaturan aplikasi",
                "Baca seluruh layar",
                "Baca jam dan baterai",
                "Gulir ke bawah",
                "Gulir ke atas",
                "Kembali",
                "Beranda",
                "Berhenti membaca",
                "Tutup menu",
            ),
            "Menu global",
        )
    }

    private fun openActionMenu() {
        val node = synchronized(nodeLock) {
            nodeList.getOrNull(focusIndex)
        }
        if (node == null) {
            speak("Belum ada elemen yang difokus.", interrupt = true)
            return
        }
        openMenu(
            MenuKind.ACTION,
            listOf(
                "Aktifkan",
                "Salin teks elemen",
                "Baca teks elemen",
                "Baca huruf per huruf",
                "Tutup menu",
            ),
            "Menu aksi",
        )
    }

    private fun openExtraMenu() {
        openMenu(
            MenuKind.EXTRA,
            listOf(
                "Baca jam dan baterai",
                "Baca seluruh layar",
                "Tutup menu",
            ),
            "Menu tambahan",
        )
    }

    private fun closeMenu(silent: Boolean = false) {
        if (menuKind == MenuKind.NONE) {
            return
        }
        menuKind = MenuKind.NONE
        menuItems = emptyList()
        if (!silent) {
            speak("Menu ditutup.", interrupt = true)
        }
    }

    private fun cycleMenu(delta: Int) {
        if (menuItems.isEmpty()) {
            return
        }
        menuIndex = (menuIndex + delta).mod(menuItems.size)
        speak(menuItems[menuIndex], interrupt = true)
    }

    private fun activateMenuItem() {
        if (menuKind == MenuKind.NONE || menuItems.isEmpty()) {
            return
        }
        val choice = menuItems[menuIndex]
        val kind = menuKind
        closeMenu(silent = true)
        when (kind) {
            MenuKind.GLOBAL -> when (choice) {
                "Pengaturan suara", "Pengaturan aplikasi" -> openApp()
                "Baca seluruh layar" -> readWholeScreen()
                "Baca jam dan baterai" -> readClockAndBattery()
                "Gulir ke bawah" -> scrollScreen(forward = true)
                "Gulir ke atas" -> scrollScreen(forward = false)
                "Kembali" -> performGlobalAction(GLOBAL_ACTION_BACK)
                "Beranda" -> performGlobalAction(GLOBAL_ACTION_HOME)
                "Berhenti membaca" -> setReading(false)
                else -> speak("Menu ditutup.", interrupt = true)
            }
            MenuKind.ACTION -> when (choice) {
                "Aktifkan" -> activateFocused()
                "Salin teks elemen" -> copyFocusedText()
                "Baca teks elemen" -> {
                    val node = synchronized(nodeLock) {
                        nodeList.getOrNull(focusIndex)
                    }
                    val text = node?.text?.toString().orEmpty()
                    if (text.isBlank()) {
                        speak("Elemen ini tidak punya teks.", interrupt = true)
                    } else {
                        speak(text, interrupt = true)
                    }
                }
                "Baca huruf per huruf" -> {
                    granularity = 0
                    unitIndex = -1
                    getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                        .edit()
                        .putInt("granularity", 0)
                        .apply()
                    speak(
                        "Mode baca huruf. Geser kiri atau kanan untuk "
                            + "pindah huruf.",
                        interrupt = true,
                    )
                }
                else -> speak("Menu ditutup.", interrupt = true)
            }
            MenuKind.EXTRA -> when (choice) {
                "Baca jam dan baterai" -> readClockAndBattery()
                "Baca seluruh layar" -> readWholeScreen()
                else -> speak("Menu ditutup.", interrupt = true)
            }
            MenuKind.NONE -> Unit
        }
    }

    private fun copyFocusedText() {
        val node = synchronized(nodeLock) {
            nodeList.getOrNull(focusIndex)
        }
        val text = node?.text?.toString().orEmpty()
        if (text.isBlank()) {
            speak("Elemen ini tidak punya teks untuk disalin.", interrupt = true)
            return
        }
        try {
            val clipboard =
                getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
            clipboard.setPrimaryClip(ClipData.newPlainText("PLA", text))
            speak("Teks disalin.", interrupt = true)
        } catch (_: Exception) {
            speak("Teks gagal disalin.", interrupt = true)
        }
    }

    private fun openApp() {
        try {
            val intent = Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            startActivity(intent)
        } catch (_: Exception) {
        }
    }

    // ------------------------------------------------------------------
    // Gerakan (skema bawaan CSR; bisa dibalik di Pengaturan)
    // ------------------------------------------------------------------

    override fun onGesture(gestureId: Int): Boolean {
        if (!readingEnabled) {
            return false
        }
        if (menuKind != MenuKind.NONE) {
            return when (gestureId) {
                GESTURE_SWIPE_RIGHT -> {
                    cycleMenu(1)
                    true
                }
                GESTURE_SWIPE_LEFT -> {
                    cycleMenu(-1)
                    true
                }
                GESTURE_DOUBLE_TAP -> {
                    activateMenuItem()
                    true
                }
                GESTURE_SWIPE_UP -> {
                    closeMenu()
                    true
                }
                else -> false
            }
        }
        return when (gestureId) {
            GESTURE_SWIPE_DOWN -> {
                if (invertGestures) cycleGranularity(1) else moveFocus(1)
                true
            }
            GESTURE_SWIPE_UP -> {
                if (invertGestures) cycleGranularity(-1) else moveFocus(-1)
                true
            }
            GESTURE_SWIPE_RIGHT -> {
                if (invertGestures) moveFocus(1) else moveByUnit(1)
                true
            }
            GESTURE_SWIPE_LEFT -> {
                if (invertGestures) moveFocus(-1) else moveByUnit(-1)
                true
            }
            GESTURE_DOUBLE_TAP -> {
                activateFocused()
                true
            }
            GESTURE_SWIPE_DOWN_AND_RIGHT -> {
                openGlobalMenu()
                true
            }
            GESTURE_SWIPE_UP_AND_RIGHT -> {
                openActionMenu()
                true
            }
            GESTURE_SWIPE_UP_AND_LEFT -> {
                openExtraMenu()
                true
            }
            GESTURE_SWIPE_DOWN_AND_LEFT -> {
                speak(
                    "Asisten suara belum tersedia di versi ini.",
                    interrupt = true,
                )
                true
            }
            GESTURE_SWIPE_LEFT_AND_RIGHT -> {
                performGlobalAction(GLOBAL_ACTION_HOME)
                true
            }
            GESTURE_SWIPE_RIGHT_AND_LEFT -> {
                performGlobalAction(GLOBAL_ACTION_RECENTS)
                true
            }
            GESTURE_SWIPE_UP_AND_DOWN -> {
                val nodes = synchronized(nodeLock) { nodeList.toList() }
                if (nodes.isNotEmpty()) {
                    focusIndex = 0
                    speakNode(nodes[0], interrupt = true)
                }
                true
            }
            GESTURE_SWIPE_DOWN_AND_UP -> {
                val nodes = synchronized(nodeLock) { nodeList.toList() }
                if (nodes.isNotEmpty()) {
                    focusIndex = nodes.size - 1
                    speakNode(nodes[focusIndex], interrupt = true)
                }
                true
            }
            GESTURE_SWIPE_RIGHT_AND_UP -> {
                readWholeScreen()
                true
            }
            else -> false
        }
    }

    /**
     * Menggulir layar lewat node yang bisa digulir.
     *
     * Catatan: konstanta gerakan dua jari (GESTURE_TWO_FINGER_SWIPE_*)
     * tidak tersedia di compileSdk yang dipakai proyek ini, dan tidak
     * ada GLOBAL_ACTION_SCROLL_* di AccessibilityService — menggulir
     * dilakukan dengan ACTION_SCROLL_FORWARD/BACKWARD pada node.
     * Perintah ini dipanggil dari menu global.
     */
    private fun scrollScreen(forward: Boolean) {
        val nodes = synchronized(nodeLock) { nodeList.toList() }
        val action = if (forward) {
            AccessibilityNodeInfo.ACTION_SCROLL_FORWARD
        } else {
            AccessibilityNodeInfo.ACTION_SCROLL_BACKWARD
        }
        for (node in nodes) {
            if (!node.isScrollable) {
                continue
            }
            val scrolled = try {
                node.performAction(action)
            } catch (_: Exception) {
                false
            }
            if (scrolled) {
                rebuildNodesAsync()
                speak(
                    if (forward) "Digulir ke bawah." else "Digulir ke atas.",
                    interrupt = true,
                )
                return
            }
        }
        speak("Tidak ada yang bisa digulir.", interrupt = true)
    }
}
