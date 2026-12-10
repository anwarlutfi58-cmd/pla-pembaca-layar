package id.pla.pembacalayar

import android.Manifest
import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.GestureDescription
import android.app.AlarmManager
import android.app.PendingIntent
import android.app.KeyguardManager
import android.content.BroadcastReceiver
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.SoundPool
import android.media.ToneGenerator
import android.os.BatteryManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.HandlerThread
import android.os.Looper
import android.os.SystemClock
import android.os.VibrationEffect
import android.os.Vibrator
import android.provider.Settings
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import android.view.KeyEvent
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import org.json.JSONObject
import java.io.File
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
 * - Ucapan baru memotong ucapan lama: gestur navigasi memanggil
 *   tts.stop() SEBELUM bergerak (Ronde 4), lalu ucapan baru memakai
 *   QUEUE_FLUSH. Dulu penghenti satu-satunya adalah QUEUE_FLUSH di
 *   dalam speak(), yang baru berjalan sesudah pemrosesan teks
 *   speak() selesai — itu akar lambat yang diperbaiki Ronde 4.
 *
 * Hemat baterai dan memori:
 * - Tidak ada polling: semua kerja dipicu peristiwa aksesibilitas.
 * - Daftar elemen dihitung di benang latar (HandlerThread), bukan
 *   di benang utama, dan dibatasi (kedalaman 20, paling banyak 500
 *   elemen) supaya layar yang sangat besar tidak membuat lambat.
 * - Daftar elemen hanya dibangun ulang saat isi jendela berubah,
 *   dengan jeda paling cepat 250 ms; permintaan di dalam jeda itu
 *   dijadwalkan sebagai pembangunan susulan (tidak dibuang), dan
 *   gerak fokus selalu memakai daftar terakhir yang tersedia.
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

        // Id jenis navigasi (dipakai halaman dan tampilan).
        const val NAV_DEFAULT = 0
        const val NAV_CHARACTER = 1
        const val NAV_WORD = 2
        const val NAV_PARAGRAPH = 3
        const val NAV_COPY = 4
        const val NAV_TRANSLATE = 5
        const val NAV_SENTENCE = 6
        const val NAV_LINE = 7
        const val NAV_HEADING = 8
        const val NAV_LINK = 9
        const val NAV_BUTTON = 10
        const val NAV_LIST = 11
        const val NAV_CONTROL = 12
        const val NAV_PAGE = 13
        const val NAV_SPEED = 14
        const val NAV_VOLUME = 15
        const val NAV_TABLE = 16
        const val NAV_FORM = 17
        const val NAV_IMAGE = 18
        const val NAV_LANDMARK = 19

        /** Nama persis kontrol baca (Ronde 4): satu sumber di
         * [ReadingControls.NAMES], 16 kontrol termasuk Halaman,
         * Kecepatan, Volume, Salin, Terjemahan. */
        fun navTypeName(type: Int): String = ReadingControls.nameFor(type)

        /** Satuan baca (granularity) untuk satu jenis navigasi.
         * Didelegasikan ke NavStrategy (satu penentu strategi
         * gerak untuk semua jalur: usap, D-pad, panel, eksternal). */
        fun granularityForNavType(type: Int): Int =
            NavStrategy.unitFor(type)

        fun navTypeSetString(types: Set<Int>): String =
            types.sorted().joinToString(",")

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

        fun beepExternal() {
            instance?.beep()
        }

        fun playSoundExternal(kind: String) {
            instance?.playFeedbackSound(kind)
        }

        fun previewSoundExternal(soundId: String) {
            instance?.previewSound(soundId)
        }

        fun previewCustomExternal(event: String) {
            instance?.playCustomSound(event)
        }

        fun setOverlayExternal(enabled: Boolean) {
            instance?.setOverlayEnabled(enabled)
        }

        fun startVoiceAssistantExternal() {
            instance?.startVoiceAssistant()
        }

        fun dpadExternal(direction: String) {
            val service = instance ?: return
            // Pemetaan arah Ronde 4 sama untuk semua jalur:
            // kiri/kanan = elemen, atas/bawah = kontrol baca aktif.
            when (direction) {
                "up" -> service.moveVerticalByControl(-1)
                "down" -> service.moveVerticalByControl(1)
                "left" -> service.moveHorizontalElement(-1)
                "right" -> service.moveHorizontalElement(1)
                "ok" -> service.activateFocused()
            }
        }

        fun moveFocusExternal(delta: Int) {
            instance?.moveFocus(delta)
        }

        fun moveByUnitExternal(delta: Int) {
            // Jalur eksternal satuan teks = gerak vertikal menurut
            // kontrol baca aktif (Ronde 4), bukan strategi lama.
            instance?.moveVerticalByControl(delta)
        }

        fun activateFocusedExternal() {
            instance?.activateFocused()
        }

        fun setTtsEngineExternal(packageName: String, label: String? = null) {
            instance?.setTtsEngine(packageName, label)
        }

        fun setNotificationTtsEngineExternal(
            packageName: String,
            label: String? = null,
        ) {
            instance?.setNotificationTtsEngine(packageName, label)
        }

        /** Paket mesin notifikasi yang benar-benar dipakai. */
        fun getActiveNotificationEngineExternal(): String =
            instance?.getActiveNotificationEngine().orEmpty()

        /** Paket mesin TTS yang benar-benar dipakai layanan saat ini. */
        fun getActiveTtsEngineExternal(): String =
            instance?.getActiveTtsEngine().orEmpty()

        /** Status mesin TTS untuk aplikasi: layanan berjalan atau
         * tidak, paket yang AKTIF dipakai, paket yang diminta. */
        fun getTtsEngineStatusExternal(): Map<String, Any> =
            instance?.ttsEngineStatus3()
                ?: mapOf(
                    "running" to false,
                    "active" to "",
                    "requested" to "",
                )

        /** Simpan set jenis navigasi halaman (string "0,1,2,3"). */
        fun setPageNavTypesExternal(types: String) {
            val service = instance ?: return
            service.setPageNavTypes(types)
        }

        /** Simpan set jenis navigasi tampilan (string "0,1,2,3,4"). */
        fun setViewNavTypesExternal(types: String) {
            val service = instance ?: return
            service.setViewNavTypes(types)
        }

        fun readCurrentScreenExternal() {
            instance?.readWholeScreen()
        }

        fun readStatusExternal() {
            instance?.readClockAndBattery()
        }

        fun goBackExternal() {
            instance?.playFeedbackSound("back")
            instance?.doGlobalAction("back")
        }

        fun goHomeExternal() {
            instance?.doGlobalAction("home")
        }
    }

    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var toneGen: ToneGenerator? = null

    // Keadaan awal TTS dan suara awal: percobaan init TTS, apakah
    // mesin cadangan sudah dicoba, apakah pengumuman "aktif" sudah
    // diucapkan, dan apakah berkas suara gamelan sudah selesai
    // dimuat. Semuanya dipakai supaya layanan tidak pernah diam
    // saat pertama dinyalakan.
    private var ttsInitAttempts = 0
    private var ttsFallbackTried = false
    private var activationAnnounced = false
    private var pendingStartupSound = false
    private var soundsToLoad = 0
    private var soundsLoadedCount = 0
    private var soundsLoaded = false
    private val mainHandler = Handler(Looper.getMainLooper())

    private lateinit var workerThread: HandlerThread
    private lateinit var workerHandler: Handler

    private val nodeLock = Any()
    private var nodeList: List<AccessibilityNodeInfo> = emptyList()
    // Konteks baca saat ini: false = TAMPILAN (aplikasi),
    // true = HALAMAN (konten web). Ditentukan WebContextDetector
    // dari pohon simpul terakhir (Ronde 4, dua set kontrol).
    @Volatile
    private var webContext = false
    private var focusIndex = -1
    private var lastRebuildMs = 0L

    // Pengaturan (dimuat dari SharedPreferences "pla_pembaca_layar").
    private var rate = 1.0f
    private var pitch = 1.0f
    private var volume = 1.0f
    private var languageTag = "id-ID"
    private var granularity = 1 // TextUnits: 0 huruf, 1 kata, 2 kalimat, 3 baris, 4 paragraf
    private var speechPauseMs = 0
    private var verbosity = 1 // 0 label saja, 1 label + petunjuk
    private var earcons = true
    private var invertGestures = false
    private var autoReadNotifications = true
    private var notificationVoice = true
    private var readingEnabled = false

    // Pengaturan TTS lanjutan (layar "Teks ke ucapan utama").
    private var ttsEngine = "" // paket mesin TTS, kosong = bawaan sistem
    // Mesin teks ke ucapan NOTIFIKASI (Ronde 4): mesin kedua yang
    // khusus membacakan notifikasi. Kosong = ikut mesin utama.
    private var notifTtsEngine = ""
    private var notifTts: TextToSpeech? = null
    private var notifTtsReady = false
    private var notifEngineLabel: String? = null
    private var notifFallbackAnnounced = false
    // Mesin yang BENAR-BENAR dipakai layanan (paket yang berhasil
    // di-init), supaya layar "Teks ke ucapan utama" menampilkan
    // mesin aktif yang sebenarnya, bukan hanya pilihan tersimpan.
    private var activeTtsEngine = ""
    // Nama mesin yang baru dipilih pengguna, diumumkan dengan suara
    // ("Mesin TTS: SmartVoice.") sesudah mesin baru itu berhasil
    // dipakai — bukti suaranya memang dari mesin yang dipilih.
    private var pendingEngineLabel: String? = null
    // Pesan kegagalan mesin yang diucapkan sesudah mesin bawaan
    // berhasil dipakai (tidak bisa bicara tanpa TTS yang siap).
    private var pendingFallbackMessage: String? = null
    private var secondaryLanguageTag = "en-US"
    private var singleTtsEngine = true
    private var duckAudio = false
    private var accessibilityVolume = false
    private var proximitySensor = false
    private var touchToStop = false
    private var emojiMode = 0 // 0 apa adanya, 1 kata "emoji", 2 lewati
    private var readCustomLabels = false
    private var readListItems = false

    // Sensor kedekatan dan fokus audio (dipakai bila pengaturannya hidup).
    private var sensorManager: SensorManager? = null
    private var proximityListener: SensorEventListener? = null
    private var audioManager: AudioManager? = null
    private var duckFocusHeld = false
    private val audioFocusListener = AudioManager.OnAudioFocusChangeListener {}

    // Umpan balik suara gamelan dan getaran.
    private var soundTheme = "Gamelan"
    private var soundMove = "saron"
    private var soundSelect = "gong"
    private var soundError = "kendang"
    private val soundIds = mutableMapOf<String, Int>()
    private val loadedSampleIds = mutableSetOf<Int>()
    private var soundThemeVolume = 60
    private var vibrationFeedback = false
    private var vibrationIntensity = 0 // 0 Kecil, 1 Sedang, 2 Besar
    private var soundPool: SoundPool? = null
    private var vibrator: Vibrator? = null

    // Pengaturan gerakan lanjutan.
    // Jenis navigasi — MULTI-PILIH seperti CSR: semua jenis yang
    // dicentang bisa dipakai, usap atas/bawah mengganti jenisnya
    // saat membaca. Id jenis: 0 Default, 1 Karakter, 2 Kata,
    // 3 Paragraf, 4 Salin (hanya tampilan), 5 Terjemahan.
    // `currentNavType` adalah jenis halaman yang sedang aktif.
    private var pageNavTypes: MutableSet<Int> =
        ReadingControls.DEFAULT_CHECKED.toMutableSet()
    private var viewNavTypes: MutableSet<Int> =
        ReadingControls.DEFAULT_CHECKED.toMutableSet()
    private var currentNavType = 0
    private var translationMissingAnnounced = false
    private var keepNavTypeOnWindowChange = false
    private var multipartGestures = true
    private var scrollAnnounce = true
    private var autoReadChat = false

    // Tema gerakan kustom (peta kunci gerakan ke id fungsi). Kosong
    // berarti memakai tema bawaan.
    private var gestureTheme: Map<String, String> = emptyMap()
    private var menu200: Map<String, Any> = emptyMap()
    private var features3: Map<String, Any> = emptyMap()
    private var lastEventPkg3: String = ""
    private var proximityNear3: Boolean = false
    private var lastBattAnnounce3: Long = 0L
    // Keadaan pemicu ronde 3B: ticker berkala, ringkasan, saku,
    // kunci gestur, baca-ulang otomatis, posisi baca, profil.
    private var tickerStarted3: Boolean = false
    private var lastSummaryMs3: Long = 0L
    private var lastScheduleMs3: Long = 0L
    private var notifSinceSummary3: Int = 0
    private var spokenTotal3: Int = 0
    private var notifTotal3: Int = 0
    private var lastDailyStamp3: String = ""
    private var lastHourChime3: Int = -1
    private var pocketEngaged3: Boolean = false
    private var gestureSessionUnlocked3: Boolean = false
    private var unlockDigit3: Int = 0
    private var unlockBuffer3: String = ""
    private var deviceReceiver: BroadcastReceiver? = null
    private var prefListener3: SharedPreferences.OnSharedPreferenceChangeListener? = null
    private var activeCtorEngine3: String = ""
    private var lastProfileLabel3: String = ""
    private var lastNodeText3: String = ""
    private var lastNodeIndex3: Int = -2
    private var autoRepeatRunnable3: Runnable? = null
    private var currentWindowPkg3: String = ""
    private var speechHistory3: List<String> = emptyList()
    private var notifHistory3: List<String> = emptyList()
    private var clipHistory: List<String> = emptyList()
    private var menuClipSnapshot: List<String> = emptyList()
    private var showFocusActions = false
    private var expandedFunctions = false
    private var overlayView: android.view.View? = null
    private var powerReceiver: BroadcastReceiver? = null
    private var mediaPlayer: MediaPlayer? = null

    // Pengaturan lanjutan.
    private var exploreMoreFocus = false
    private var speedMode = false
    private var loopNavigation = true
    private var emptyPromptBeforeLoop = false
    private var newWebNavigation = true
    private var autoScrollPage = false
    private var autoWindowSwitch = false
    private var objectExploreMode = false
    private var listItemNavigation = false

    // Pengaturan tindakan ketuk.
    private var singleTapActivate = false
    private var liftToActivate = false
    private var liftWaitSound = false
    private var directTouch = true
    private var exploreLiftActivate = true
    private var longPressActionMenu = true
    private var showUnavailableActions = true
    private var longPressDelay = 1 // 0 Cepat, 1 Medium, 2 Lambat
    private var liftToActivateMenuOption = false
    private var liftToActivateNavButton = true
    private var lastHoveredNode: AccessibilityNodeInfo? = null
    private var lastHoverTimeMs = 0L

    // Pelacakan tombol fisik (volume, headset, panah). Waktu tekan
    // volume dicatat di bagian "Pengaturan tombol pintasan" di bawah.
    private var volumeBothConsumed = false
    private var suspendedByBoth = false
    private var headsetDownMs = 0L
    private var longTextPaused = false

    // Pengaturan tombol pintasan.
    private var volumeShortcut = true
    private var showVolumePanel = true
    private var volumeDuringLongText = 0
    private var volumeUpShort = 0
    private var volumeDownShort = 0
    private var volumeBothPause = false
    private var headsetButton = false
    private var arrowKeysToMove = true
    private var volumeUpDownMs = 0L
    private var volumeDownDownMs = 0L
    private var speakingLongText = false

    // Pengaturan pengucapan label.
    private var announceFocusedControl = true
    private var readPageElementTypes = true
    private var guessUnlabeledLabel = true
    private var readUnlabeledIndex = false
    private var readEditHint = false
    private var readStatusFirst = true

    // Pengaturan pengucapan konten.
    private var announceChangedContent = false
    private var autoReadScreen = false
    private var announceWindowTitle = true
    private var announceCaller = false
    private var dictionary: Map<String, String> = emptyMap()
    private var filterWords: List<String> = emptyList()
    private var focusContentMode = 0 // 0 Normal, 1 Hanya teks fokus

    // Pola getaran per kejadian: 0 Halus, 1 Pendek, 2 Panjang,
    // 3 Ganda, 4 Panjang-Halus.
    private var vibrationPatternMove = 0
    private var vibrationPatternActivate = 1
    private var vibrationPatternBack = 0
    private var vibrationPatternError = 2
    private var vibrationPatternNotification = 3

    // Dikte suara (SpeechRecognizer sistem).
    private var speechRecognizer: SpeechRecognizer? = null

    // Aplikasi pesan, untuk "Membaca pesan obrolan otomatis".
    private val chatPackages = setOf(
        "com.whatsapp",
        "com.whatsapp.w4b",
        "org.telegram.messenger",
        "org.telegram.plus",
        "com.facebook.orca",
        "com.google.android.apps.messaging",
        "com.samsung.android.messaging",
        "com.tencent.mm",
        "com.viber.voip",
        "com.skype.raider",
        "org.thoughtcrime.securesms",
        "com.discord",
    )

    // Keadaan menu lisan (menu global / menu aksi / menu tambahan /
    // menu papan klip).
    private enum class MenuKind { NONE, GLOBAL, ACTION, EXTRA, CLIPBOARD }

    private var menuKind = MenuKind.NONE
    private var menuItems: List<String> = emptyList()
    private var menuIndex = 0

    // Keadaan baca teks per satuan (huruf/kata/baris).
    private var currentText = ""
    private var unitIndex = -1
    private var lastSpokenText = ""

    // ------------------------------------------------------------------
    // Siklus hidup layanan
    // ------------------------------------------------------------------

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        // Ronde 5 (cacat 2): tegaskan konfigurasi layanan secara
        // program — jenis peristiwa hover + fokus aksesibilitas
        // dan bendera jelajah sentuh + ambil semua jendela —
        // supaya tidak bergantung hanya pada XML. Pola rujukan:
        // dokumentasi AccessibilityServiceInfo (lihat
        // REFERENCES5.md). Nilai maskernya satu sumber di
        // ServiceConfig5 dan diuji di Round5ServiceTest.
        try {
            val info = serviceInfo
            info.eventTypes = ServiceConfig5.eventTypes
            info.feedbackType =
                android.accessibilityservice.AccessibilityServiceInfo
                    .FEEDBACK_SPOKEN
            info.notificationTimeout =
                ServiceConfig5.NOTIFICATION_TIMEOUT_MS.toLong()
            info.flags = info.flags or
                android.accessibilityservice.AccessibilityServiceInfo
                    .FLAG_REQUEST_TOUCH_EXPLORATION_MODE or
                android.accessibilityservice.AccessibilityServiceInfo
                    .FLAG_RETRIEVE_INTERACTIVE_WINDOWS or
                android.accessibilityservice.AccessibilityServiceInfo
                    .FLAG_REPORT_VIEW_IDS or
                android.accessibilityservice.AccessibilityServiceInfo
                    .FLAG_INCLUDE_NOT_IMPORTANT_VIEWS or
                android.accessibilityservice.AccessibilityServiceInfo
                    .FLAG_REQUEST_FILTER_KEY_EVENTS
            serviceInfo = info
        } catch (_: Exception) {
        }
        loadPrefs()
        // PERBAIKAN DARURAT: begitu layanan tersambung, membaca
        // langsung NYALA dan disimpan. Jangan pernah biarkan HP dalam
        // keadaan "layanan nyala tapi membaca mati": begitu layanan
        // dinyalakan di Pengaturan sistem, Android langsung
        // mengaktifkan mode jelajah sentuhan, dan bila layanan kita
        // diam, HP terasa macet tanpa suara apa pun. Tombol di
        // aplikasi hanya jeda/lanjutkan, bukan syarat supaya gerakan
        // jalan.
        readingEnabled = true
        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putBoolean("reading_enabled", true)
            .apply()
        workerThread = HandlerThread("PlaReaderWorker").apply { start() }
        workerHandler = Handler(workerThread.looper)
        initTts()
        audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
        applyProximityListener()
        initSoundPool()
        vibrator = getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        startForegroundNotification()
        rebuildNodesAsync()
        // Bunyi gamelan sebagai tanda hidup — langsung terdengar
        // walau TTS belum siap; ucapan "aktif" menyusul sesudah TTS
        // siap (lihat announceActivationIfNeeded).
        playStartupSound()
        registerPowerReceiver()
        registerDeviceReceiver3()
        registerPrefListener3()
        lastSummaryMs3 = System.currentTimeMillis()
        lastScheduleMs3 = System.currentTimeMillis()
        startTicker3()
        // Pulih posisi baca (#149): sesudah daftar elemen pertama
        // siap, kembalikan fokus ke posisi tersimpan terakhir.
        if (Features3.bookmarkRestore(features3) &&
            Features3.bookmarkEnabled(features3)
        ) {
            mainHandler.postDelayed({ restoreBookmark3(announce = false) }, 2500)
        }
    }

    /** Penerima siaran daya/baterai: bunyi kejadian cas masuk, cas
     * cabut, baterai lemah dari tema suara + pengumuman bila menu
     * Cas/Baterai ronde 2 hidup. */
    private fun registerPowerReceiver() {
        if (powerReceiver != null) {
            return
        }
        val receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                when (intent.action) {
                    Intent.ACTION_POWER_CONNECTED -> {
                        playFeedbackSound("charge")
                        if (Menu200.on(menu200, "m200_a_charge")) {
                            speak("Charger tersambung.", interrupt = false)
                        }
                    }
                    Intent.ACTION_POWER_DISCONNECTED -> {
                        playFeedbackSound("uncharge")
                        if (Menu200.on(menu200, "m200_a_charge")) {
                            speak("Charger dicabut.", interrupt = false)
                        }
                    }
                    Intent.ACTION_BATTERY_LOW -> {
                        playFeedbackSound("batterylow")
                        if (Menu200.on(menu200, "m200_a_battery")) {
                            speak("Baterai lemah.", interrupt = false)
                        }
                    }
                    Intent.ACTION_BATTERY_CHANGED -> {
                        // Pengingat ambang baterai + charger penuh
                        // ronde 3, dengan jeda pengulangan.
                        val level3 = intent.getIntExtra(
                            BatteryManager.EXTRA_LEVEL, -1,
                        )
                        val scale3 = intent.getIntExtra(
                            BatteryManager.EXTRA_SCALE, 100,
                        )
                        val status3 = intent.getIntExtra(
                            BatteryManager.EXTRA_STATUS, -1,
                        )
                        if (level3 >= 0 && scale3 > 0) {
                            val pct3 = level3 * 100 / scale3
                            val charging3 = status3 ==
                                BatteryManager.BATTERY_STATUS_CHARGING ||
                                status3 == BatteryManager.BATTERY_STATUS_FULL
                            val msg3 = Features3.batteryMessage(
                                features3, pct3, charging3,
                            )
                            val now3 = System.currentTimeMillis()
                            val cooldown3 = Features3.battRepeatMin(features3) *
                                60_000L
                            if (msg3 != null &&
                                now3 - lastBattAnnounce3 >= cooldown3
                            ) {
                                lastBattAnnounce3 = now3
                                speak(msg3, interrupt = false)
                            }
                        }
                    }
                }
            }
        }
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_POWER_CONNECTED)
            addAction(Intent.ACTION_POWER_DISCONNECTED)
            addAction(Intent.ACTION_BATTERY_LOW)
            addAction(Intent.ACTION_BATTERY_CHANGED)
        }
        try {
            registerReceiver(receiver, filter)
            powerReceiver = receiver
        } catch (_: Exception) {
        }
    }

    /** Buat mesin TTS. Bila gagal, coba lagi sampai 3 kali; bila mesin
     * yang dipilih tetap tidak merespons, coba sekali dengan mesin
     * bawaan sistem supaya pengguna tidak dibiarkan tanpa suara.
     * Pilihan mesin yang tersimpan DIKEMBALIKAN ke bawaan bila mesin
     * pilihan gagal — jangan diam-diam menyimpan mesin yang rusak.
     * Sesudah mesin baru berhasil dipakai, terapkan ulang bahasa,
     * kecepatan, dan nada, lalu ucapkan nama mesinnya sebagai bukti
     * suara yang keluar memang dari mesin yang dipilih. */
    // ------------------------------------------------------------------
    // Pemicu ronde 3B: ticker berkala, penerima perangkat, kunci
    // gestur, posisi baca, eja/cari/ulang notif, mesin TTS
    // ------------------------------------------------------------------

    /** Ticker 30 detik: ringkasan notif (#17), jadwal baca (#118),
     * ringkasan harian (#150), jam berbicara (#146), pengumuman
     * nama profil saat berganti (#120), keadaan saku (#98). */
    private fun startTicker3() {
        if (tickerStarted3) return
        tickerStarted3 = true
        val tick = object : Runnable {
            override fun run() {
                try {
                    tick3()
                } catch (_: Exception) {
                }
                mainHandler.postDelayed(this, 30_000L)
            }
        }
        mainHandler.postDelayed(tick, 30_000L)
    }

    private fun tick3() {
        if (!readingEnabled) return
        val now = System.currentTimeMillis()
        val cal = java.util.Calendar.getInstance()
        val hour = cal.get(java.util.Calendar.HOUR_OF_DAY)
        val minute = cal.get(java.util.Calendar.MINUTE)
        // Ringkasan notifikasi berkala.
        val sinceSummaryMin = ((now - lastSummaryMs3) / 60_000L).toInt()
        if (Features3.summaryDue(features3, sinceSummaryMin)) {
            val text = Features3.summaryText(
                notifSinceSummary3,
                notifHistory3.firstOrNull().orEmpty(),
            )
            lastSummaryMs3 = now
            notifSinceSummary3 = 0
            if (text.isNotBlank()) {
                speak(text, interrupt = false, useNotificationVoice = true)
            }
        }
        // Jadwal baca ringkasan berkala.
        val sinceScheduleMin = ((now - lastScheduleMs3) / 60_000L).toInt()
        if (Features3.scheduleDue(features3, sinceScheduleMin)) {
            lastScheduleMs3 = now
            speak(
                Features3.scheduleText(spokenTotal3, notifTotal3),
                interrupt = false,
            )
        }
        // Jam berbicara: tepat pada menit 0, sekali per jam.
        if (Features3.on(features3, "f3_hourly_on") && minute == 0 &&
            lastHourChime3 != hour
        ) {
            lastHourChime3 = hour
            speak(Features3.hourlyText(features3, hour), interrupt = false)
        }
        // Ringkasan harian: diucapkan sekali saat hari berganti,
        // berisi hitungan hari yang baru selesai.
        val stamp = cal.get(java.util.Calendar.YEAR).toString() + "-" +
            cal.get(java.util.Calendar.DAY_OF_YEAR).toString()
        if (lastDailyStamp3.isEmpty()) {
            lastDailyStamp3 = stamp
        } else if (lastDailyStamp3 != stamp) {
            val daily = Features3.dailySummary(
                features3, spokenTotal3, notifTotal3,
            )
            lastDailyStamp3 = stamp
            spokenTotal3 = 0
            notifTotal3 = 0
            if (daily.isNotBlank()) {
                speak(daily, interrupt = false)
            }
        }
        // Nama profil: umumkan saat label profil berganti.
        val label = Features3.profileLabel(features3, hour)
        if (lastProfileLabel3.isEmpty()) {
            lastProfileLabel3 = label
        } else if (label != lastProfileLabel3) {
            lastProfileLabel3 = label
            if (Features3.strVal(features3, "f3_profile_name").isNotBlank() ||
                Features3.isNightProfile(features3, hour)
            ) {
                speak("Profil aktif: $label.", interrupt = false)
            }
        }
        // Keadaan saku: getar pendek saat masuk/keluar saku (ucapan
        // sedang ditahan saat saku aktif, jadi tandanya getaran).
        val screenOn = (getSystemService(Context.POWER_SERVICE)
            as? android.os.PowerManager)?.isInteractive ?: true
        val engaged = Features3.pocketEngaged(
            features3, proximityNear3, screenOn,
        )
        if (engaged != pocketEngaged3) {
            pocketEngaged3 = engaged
            vibratePattern(if (engaged) 1 else 0)
            if (!engaged && Features3.on(features3, "f3_pocket_mode")) {
                speak("Mode saku mati.", interrupt = false)
            }
        }
    }

    /** Penerima peristiwa perangkat (#102-106): volume, mode dering,
     * headset, jaringan — didaftarkan saat runtime di layanan
     * (siaran implisit modern tidak bisa lewat manifest). Rotasi
     * layar ditangani onConfigurationChanged di bawah. */
    private fun registerDeviceReceiver3() {
        if (deviceReceiver != null) return
        val receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                val action = intent.action ?: return
                val event = Features3.announceEventFor(action) ?: return
                if (!Features3.announceEnabled(features3, event)) return
                when (event) {
                    "volume" -> speak(
                        "Volume berubah.",
                        interrupt = false,
                    )
                    "ringer" -> {
                        val mode = audioManager?.ringerMode
                        val name = when (mode) {
                            AudioManager.RINGER_MODE_SILENT -> "hening"
                            AudioManager.RINGER_MODE_VIBRATE -> "getar"
                            else -> "dering"
                        }
                        speak("Mode suara $name.", interrupt = false)
                    }
                    "headset" -> {
                        val state = intent.getIntExtra("state", -1)
                        if (state == 1) {
                            speak("Headset tersambung.", interrupt = false)
                        } else if (state == 0) {
                            speak("Headset dicabut.", interrupt = false)
                        }
                    }
                    "network" -> {
                        val cm = getSystemService(
                            Context.CONNECTIVITY_SERVICE,
                        ) as? android.net.ConnectivityManager
                        @Suppress("DEPRECATION")
                        val connected = try {
                            cm?.activeNetworkInfo?.isConnected == true
                        } catch (_: Exception) {
                            false
                        }
                        speak(
                            if (connected) {
                                "Jaringan tersambung."
                            } else {
                                "Jaringan terputus."
                            },
                            interrupt = false,
                        )
                    }
                }
            }
        }
        val filter = IntentFilter().apply {
            addAction("android.media.VOLUME_CHANGED_ACTION")
            addAction(AudioManager.RINGER_MODE_CHANGED_ACTION)
            addAction(Intent.ACTION_HEADSET_PLUG)
            @Suppress("DEPRECATION")
            addAction(android.net.ConnectivityManager.CONNECTIVITY_ACTION)
        }
        try {
            registerReceiver(receiver, filter)
            deviceReceiver = receiver
        } catch (_: Exception) {
        }
    }

    /** Rotasi layar (#104): layanan menerima perubahan konfigurasi. */
    override fun onConfigurationChanged(newConfig: android.content.res.Configuration) {
        super.onConfigurationChanged(newConfig)
        if (Features3.announceEnabled(features3, "rotate")) {
            val name = if (
                newConfig.orientation ==
                android.content.res.Configuration.ORIENTATION_LANDSCAPE
            ) {
                "mendatar"
            } else {
                "tegak"
            }
            speak("Layar diputar $name.", interrupt = false)
        }
    }

    /** Pendengar perubahan preferensi: perubahan nilai tersimpan
     * tts_engine (dari aplikasi atau penulis mana pun) memicu
     * pembuatan ulang mesin di layanan saat itu juga — inilah
     * rantai yang sebelumnya putus pada bug pilihan mesin TTS. */
    private fun registerPrefListener3() {
        if (prefListener3 != null) return
        val listener = SharedPreferences.OnSharedPreferenceChangeListener {
            prefs, key ->
            if (key == "tts_engine") {
                val stored = prefs.getString("tts_engine", "") ?: ""
                val label = prefs.getString("tts_engine_label", null)
                applyEngineFromStored3(stored, label)
            }
            if (key == "notification_tts_engine") {
                val stored =
                    prefs.getString("notification_tts_engine", "") ?: ""
                if (stored != notifTtsEngine) {
                    notifTtsEngine = stored
                    initNotifTts()
                }
            }
            if (key != null && key.startsWith("f3_")) {
                loadPrefs()
            }
        }
        try {
            getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .registerOnSharedPreferenceChangeListener(listener)
            prefListener3 = listener
        } catch (_: Exception) {
        }
    }

    /** Daftar paket mesin TTS yang benar-benar terpasang. */
    private fun installedEnginePackages3(): Set<String> {
        val out = mutableSetOf<String>()
        try {
            val intent = Intent(TextToSpeech.Engine.INTENT_ACTION_TTS_SERVICE)
            @Suppress("DEPRECATION")
            val services = packageManager.queryIntentServices(intent, 0)
            for (info in services) {
                out.add(info.serviceInfo.packageName)
            }
        } catch (_: Exception) {
        }
        return out
    }

    /** Terapkan nilai mesin tersimpan: putuskan paket konstruktor
     * lewat TtsEngineResolver; buat ulang hanya bila beda dari
     * mesin aktif; umumkan dengan jujur bila nilai tersimpan
     * menunjuk mesin yang tidak terpasang. */
    fun applyEngineFromStored3(stored: String, label: String?) {
        val decision = TtsEngineResolver.decide(
            stored, installedEnginePackages3(),
        )
        if (!decision.storedValid) {
            pendingFallbackMessage =
                "Mesin ${label ?: stored} tidak terpasang. " +
                    "Yang dipakai mesin bawaan sistem."
            getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit().putString("tts_engine", "").apply()
            if (activeCtorEngine3.isNotEmpty()) {
                ttsEngine = ""
                ttsInitAttempts = 0
                ttsFallbackTried = false
                initTts()
            } else if (ttsReady) {
                announceAfterInit()
            }
            return
        }
        if (!TtsEngineResolver.needsRebuild(activeCtorEngine3, decision)) {
            return
        }
        setTtsEngine(decision.target, label)
    }

    /** Status mesin untuk aplikasi: yang diminta vs yang AKTIF. */
    fun ttsEngineStatus3(): Map<String, Any> {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return mapOf(
            "running" to true,
            "active" to activeCtorEngine3,
            "requested" to (prefs.getString("tts_engine", "") ?: ""),
        )
    }

    // ---------- posisi baca (#63-65, #142, #148, #149) ----------

    private fun saveBookmark3(announce: Boolean) {
        if (!Features3.bookmarkEnabled(features3)) {
            if (announce) {
                speak("Tandai posisi sedang mati.", interrupt = true)
            }
            return
        }
        val cal = java.util.Calendar.getInstance()
        val stamp = Features3.bookmarkStamp(
            features3,
            cal.get(java.util.Calendar.HOUR_OF_DAY),
            cal.get(java.util.Calendar.MINUTE),
        )
        try {
            getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).edit()
                .putString("f3_bookmark_pkg", currentWindowPkg3)
                .putInt("f3_bookmark_index", focusIndex)
                .putString("f3_bookmark_text", lastSpokenText)
                .putString("f3_bookmark_stamp", stamp)
                .apply()
        } catch (_: Exception) {
        }
        if (announce) {
            speak(
                "Posisi ditandai." +
                    if (stamp.isNotBlank()) " $stamp." else "",
                interrupt = true,
            )
        }
    }

    private fun restoreBookmark3(announce: Boolean) {
        if (!Features3.resumeEnabled(features3) &&
            !Features3.bookmarkRestore(features3)
        ) {
            if (announce) {
                speak("Lanjut posisi sedang mati.", interrupt = true)
            }
            return
        }
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val pkg = prefs.getString("f3_bookmark_pkg", "") ?: ""
        val text = prefs.getString("f3_bookmark_text", "") ?: ""
        val stamp = prefs.getString("f3_bookmark_stamp", "") ?: ""
        val nodes = synchronized(nodeLock) { nodeList.toList() }
        if (nodes.isEmpty()) {
            if (announce) {
                speak("Belum ada posisi tersimpan.", interrupt = true)
            }
            return
        }
        var idx = -1
        if (text.isNotBlank()) {
            idx = nodes.indexOfFirst { node ->
                val t = node.text?.toString()
                    ?: node.contentDescription?.toString().orEmpty()
                t.isNotBlank() && text.contains(t.take(40))
            }
        }
        if (idx < 0) {
            idx = prefs.getInt("f3_bookmark_index", -1)
        }
        if (idx < 0 || idx >= nodes.size) {
            if (announce) {
                speak("Posisi tersimpan tidak ditemukan di layar ini.", interrupt = true)
            }
            return
        }
        if (pkg.isNotBlank() && currentWindowPkg3.isNotBlank() &&
            pkg != currentWindowPkg3 && announce
        ) {
            speak("Posisi tersimpan dari aplikasi lain.", interrupt = false)
        }
        focusIndex = idx
        val node = nodes[idx]
        try {
            node.performAction(
                AccessibilityNodeInfo.ACTION_ACCESSIBILITY_FOCUS,
            )
        } catch (_: Exception) {
        }
        if (announce && stamp.isNotBlank()) {
            speak("Melanjutkan posisi $stamp.", interrupt = false)
        }
        speakNode(node, interrupt = true)
    }

    // ---------- fungsi gestur/menu ronde 3B ----------

    /** Eja teks fokus (#31/#32): per kata memakai spellWord —
     * fonetik + sebutan kapital mengikuti pengaturannya. */
    private fun spellFocused3() {
        val text = currentText.ifBlank { lastSpokenText }
        if (text.isBlank()) {
            speak("Tidak ada teks fokus untuk dieja.", interrupt = true)
            return
        }
        val english = Features3.detectLang(text) == "en"
        val spelled = text.split(Regex("\\s+"))
            .filter { it.isNotBlank() }
            .take(12)
            .joinToString(". ") { w ->
                "$w: " + Features3.spellWord(features3, w, english)
            }
        speak(spelled, interrupt = true)
    }

    /** Cari di layar (#65): lompat ke elemen pertama yang memuat
     * kata cari tersimpan (f3_search_last). */
    private fun findOnScreen3() {
        val query = Features3.strVal(features3, "f3_search_last")
        if (query.isBlank()) {
            speak(
                "Kata cari kosong. Isi dulu di fitur CariLayar.",
                interrupt = true,
            )
            return
        }
        val nodes = synchronized(nodeLock) { nodeList.toList() }
        val idx = nodes.indexOfFirst { node ->
            val t = node.text?.toString()
                ?: node.contentDescription?.toString().orEmpty()
            Features3.findInText(t, query) >= 0
        }
        if (idx < 0) {
            speak("$query tidak ditemukan di layar ini.", interrupt = true)
            return
        }
        focusIndex = idx
        try {
            nodes[idx].performAction(
                AccessibilityNodeInfo.ACTION_ACCESSIBILITY_FOCUS,
            )
        } catch (_: Exception) {
        }
        speakNode(nodes[idx], interrupt = true)
    }

    /** Baca ulang notifikasi terakhir (#147, gerbang #27). */
    private fun repeatLastNotif3() {
        if (!Features3.notifRepeatGesture(features3) ||
            !Features3.notifRepeatEnabled(features3)
        ) {
            speak("Baca ulang notifikasi sedang mati.", interrupt = true)
            return
        }
        val last = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getString("f3_last_notif", "") ?: ""
        if (last.isBlank()) {
            speak("Belum ada notifikasi tersimpan.", interrupt = true)
            return
        }
        speak(
            "Notifikasi terakhir. $last",
            interrupt = true,
            useNotificationVoice = true,
        )
    }

    /** Fokus awal saat jendela berganti: cari label fokus per
     * aplikasi (#11); bila tidak ada/tidak ketemu, pakai mode
     * fokus awal (#76: pertama/judul/tombol/terakhir). */
    private fun applyFirstFocus3() {
        val nodes = synchronized(nodeLock) { nodeList.toList() }
        if (nodes.isEmpty()) return
        val label = Features3.focusLabelForPackage(
            features3, currentWindowPkg3,
        )
        var idx = -1
        if (label.isNotBlank()) {
            idx = nodes.indexOfFirst { node ->
                val t = node.text?.toString()
                    ?: node.contentDescription?.toString().orEmpty()
                t.contains(label, ignoreCase = true)
            }
        }
        if (idx < 0) {
            val kinds = nodes.map { node ->
                val heading = try {
                    Build.VERSION.SDK_INT >= 28 && node.isHeading
                } catch (_: Exception) {
                    false
                }
                ElementKinds.classify(
                    node.className?.toString().orEmpty(), heading,
                ) ?: "lain"
            }
            idx = Features3.firstFocusIndex(
                Features3.firstFocusMode(features3), kinds,
            )
        }
        if (idx < 0 || idx >= nodes.size) return
        // Hanya pindahkan fokus bila pengguna belum berpindah
        // sendiri ke elemen lain.
        if (focusIndex in nodes.indices && focusIndex != idx &&
            lastNodeIndex3 == focusIndex
        ) {
            return
        }
        focusIndex = idx
        try {
            nodes[idx].performAction(
                AccessibilityNodeInfo.ACTION_ACCESSIBILITY_FOCUS,
            )
        } catch (_: Exception) {
        }
        speakNode(nodes[idx], interrupt = false)
    }

    /** Cari di riwayat ucapan (#143). */
    private fun searchHistory3() {
        val hits = Features3.searchHistory(speechHistory3, features3)
        val query = Features3.strVal(features3, "f3_history_search")
        if (query.isBlank()) {
            speak(
                "Kata cari riwayat kosong. Isi dulu di fitur CariRiwayat.",
                interrupt = true,
            )
            return
        }
        if (hits.isEmpty()) {
            speak(
                "Tidak ada riwayat yang memuat $query.",
                interrupt = true,
            )
            return
        }
        speak(
            "${hits.size} riwayat memuat $query. Pertama: ${hits.first()}",
            interrupt = true,
        )
    }

    /** Gerbang kunci gestur (#100/#101): saat terkunci, gestur
     * hanya untuk memasukkan kode — geser kanan menaikkan angka,
     * ketuk dua kali memilih angka, geser kiri menghapus, geser
     * bawah mengirim kode. Jalan keluar lain: matikan KunciGestur
     * dari aplikasi (nilai preferensi dibaca ulang tiap gestur). */
    private fun gestureGate3(gestureId: Int): Boolean {
        if (!Features3.gestureLocked(features3) || gestureSessionUnlocked3) {
            return false
        }
        when (gestureId) {
            GESTURE_SWIPE_RIGHT -> {
                unlockDigit3 = (unlockDigit3 + 1) % 10
                speak(unlockDigit3.toString(), interrupt = true)
            }
            GESTURE_SWIPE_LEFT -> {
                unlockBuffer3 = unlockBuffer3.dropLast(1)
                speak(
                    if (unlockBuffer3.isEmpty()) {
                        "Kode kosong."
                    } else {
                        "${unlockBuffer3.length} angka."
                    },
                    interrupt = true,
                )
            }
            GESTURE_DOUBLE_TAP -> {
                unlockBuffer3 += unlockDigit3.toString()
                speak("Angka dipilih.", interrupt = true)
            }
            GESTURE_SWIPE_DOWN -> {
                if (Features3.unlockOk(features3, unlockBuffer3)) {
                    gestureSessionUnlocked3 = true
                    unlockBuffer3 = ""
                    speak("Kunci gestur dibuka.", interrupt = true)
                } else {
                    unlockBuffer3 = ""
                    playFeedbackSound("error")
                    speak("Kode salah. Gestur masih terkunci.", interrupt = true)
                }
            }
            else -> {
                speak("Gestur terkunci.", interrupt = true)
            }
        }
        return true
    }

    private fun initTts() {
        if (instance !== this) {
            return
        }
        ttsInitAttempts++
        try {
            tts?.shutdown()
        } catch (_: Exception) {
        }
        // Paket konstruktor diputuskan TtsEngineResolver dari nilai
        // tersimpan + daftar mesin terpasang: nilai yang menunjuk
        // mesin tidak terpasang TIDAK diteruskan ke konstruktor —
        // layanan memakai bawaan dan mengumumkannya dengan jujur.
        val decision3 = TtsEngineResolver.decide(
            ttsEngine, installedEnginePackages3(),
        )
        if (!decision3.storedValid && ttsEngine.isNotBlank()) {
            pendingFallbackMessage =
                "Mesin $ttsEngine tidak terpasang. " +
                    "Yang dipakai mesin bawaan sistem."
            ttsEngine = ""
            getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit().putString("tts_engine", "").apply()
        }
        activeCtorEngine3 = decision3.target
        val ctorPkg3 = decision3.constructorPackage
        tts = TextToSpeech(this, { status ->
            if (status == TextToSpeech.SUCCESS) {
                ttsReady = true
                ttsInitAttempts = 0
                ttsFallbackTried = false
                activeTtsEngine = ttsEngine
                applyTtsSettings()
                tts?.setOnUtteranceProgressListener(
                    object : UtteranceProgressListener() {
                        override fun onStart(utteranceId: String?) {}
                        override fun onDone(utteranceId: String?) {
                            abandonDuckFocus()
                        }
                        @Deprecated("Deprecated in Java")
                        override fun onError(utteranceId: String?) {
                            abandonDuckFocus()
                        }
                    },
                )
                // Mesin pilihan tidak mendukung bahasa yang dipakai:
                // beri tahu dengan suara dan kembali ke mesin bawaan.
                if (ttsEngine.isNotEmpty() &&
                    !isCurrentLanguageAvailable()
                ) {
                    val failedLabel = pendingEngineLabel ?: ttsEngine
                    pendingEngineLabel = null
                    ttsEngine = ""
                    activeTtsEngine = ""
                    getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                        .edit()
                        .putString("tts_engine", "")
                        .apply()
                    pendingFallbackMessage =
                        "Mesin $failedLabel tidak mendukung bahasa " +
                            "$languageTag. Kembali ke mesin bawaan sistem."
                    ttsFallbackTried = true
                    ttsInitAttempts = 0
                    initTts()
                    return@TextToSpeech
                }
                if (notifTtsEngine.isNotBlank() && notifTts == null) {
                    initNotifTts()
                }
                announceAfterInit()
            } else {
                ttsReady = false
                if (ttsInitAttempts < 3) {
                    mainHandler.postDelayed({ initTts() }, 2000)
                } else if (!ttsFallbackTried && ttsEngine.isNotEmpty()) {
                    val failedLabel = pendingEngineLabel ?: ttsEngine
                    pendingEngineLabel = null
                    ttsFallbackTried = true
                    ttsInitAttempts = 0
                    ttsEngine = ""
                    activeTtsEngine = ""
                    getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                        .edit()
                        .putString("tts_engine", "")
                        .apply()
                    pendingFallbackMessage =
                        "Mesin $failedLabel tidak bisa dipakai. " +
                            "Kembali ke mesin bawaan sistem."
                    initTts()
                } else {
                    playFeedbackSound("error")
                }
            }
        }, ctorPkg3)
    }

    /** Apakah bahasa baca saat ini didukung mesin TTS yang aktif. */
    private fun isCurrentLanguageAvailable(): Boolean {
        val engine = tts ?: return false
        if (!ttsReady) {
            return false
        }
        return try {
            engine.isLanguageAvailable(currentLocale()) >=
                TextToSpeech.LANG_AVAILABLE
        } catch (_: Exception) {
            false
        }
    }

    private fun currentLocale(): Locale {
        val parts = languageTag.split("-", "_")
        return if (parts.size >= 2) {
            Locale(parts[0], parts[1])
        } else {
            Locale(parts[0])
        }
    }

    /**
     * Ucapan sesudah TTS siap (Ronde 5, cacat 5): ketetapan Lutfi
     * adalah HANYA satu kalimat — "PLA Pembaca Layar aktif".
     * Pesan kegagalan mesin dan nama mesin TIDAK lagi diucapkan di
     * jalur nyala ini (dulu keduanya ikut terucap sebelum kalimat
     * aktif); keduanya dibuang diam-diam di sini dan tetap
     * diucapkan hanya bila pengguna sendiri mengganti mesin lewat
     * Pengaturan (jalur setTtsEngine).
     */
    private fun announceAfterInit() {
        pendingFallbackMessage = null
        pendingEngineLabel = null
        announceActivationIfNeeded(interrupt = true)
    }

    /** Ucapkan teks nyala persis sekali saja, sesudah TTS siap.
     * Bila dipanggil sebelum TTS siap, tidak ada yang diucapkan —
     * pemanggil dari initTts hanya berjalan sesudah TTS siap, jadi
     * layanan tidak pernah hidup tanpa suara. */
    private fun announceActivationIfNeeded(interrupt: Boolean = true) {
        if (activationAnnounced || !ttsReady) {
            return
        }
        activationAnnounced = true
        speak(LifecycleSpeech.ON_TEXT, interrupt = interrupt)
    }

    /** Pengumuman mati (Ronde 5, cacat 5): diucapkan dari
     * onUnbind — jalur terakhir yang masih hidup sebelum
     * onDestroy, saat sistem melepas layanan karena pengguna
     * mematikannya di Pengaturan (pola siklus hidup resmi
     * AccessibilityService, lihat REFERENCES5.md). Mesin TTS
     * adalah milik layanan sendiri, jadi di onUnbind ia masih
     * tersambung; onDestroy menunda pematiannya sesaat supaya
     * kalimat ini selesai terucap (lihat deactivationAnnounced). */
    private var deactivationAnnounced = false

    override fun onUnbind(intent: Intent?): Boolean {
        if (!deactivationAnnounced) {
            deactivationAnnounced = true
            try {
                speak(LifecycleSpeech.OFF_TEXT, interrupt = true)
            } catch (_: Exception) {
            }
        }
        return super.onUnbind(intent)
    }

    /** Bunyi gamelan sekali sebagai tanda layanan hidup, dipakai
     * saat layanan tersambung. Bila berkas suara belum selesai
     * dimuat, bunyi ditunda sampai muatan selesai; bila muatan
     * tidak selesai dalam 3 detik, dipakai bip sistem supaya
     * tetap ada tanda hidup. */
    private fun playStartupSound() {
        if (!earcons) {
            return
        }
        if (soundTheme == "Gamelan" && !soundsLoaded) {
            pendingStartupSound = true
            mainHandler.postDelayed({
                if (pendingStartupSound) {
                    pendingStartupSound = false
                    beep()
                }
            }, 3000)
            return
        }
        playFeedbackSound("select")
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
            powerReceiver?.let { unregisterReceiver(it) }
        } catch (_: Exception) {
        }
        powerReceiver = null
        try {
            deviceReceiver?.let { unregisterReceiver(it) }
        } catch (_: Exception) {
        }
        deviceReceiver = null
        try {
            prefListener3?.let {
                getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                    .unregisterOnSharedPreferenceChangeListener(it)
            }
        } catch (_: Exception) {
        }
        prefListener3 = null
        try {
            mediaPlayer?.release()
        } catch (_: Exception) {
        }
        mediaPlayer = null
        mainHandler.removeCallbacksAndMessages(null)
        try {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } catch (_: Exception) {
        }
        cancelLongPress()
        if (deactivationAnnounced) {
            // Ronde 5 (cacat 5): kalimat "non aktif" yang diucapkan
            // di onUnbind tidak boleh terpotong pematian mesin di
            // sini — tunda pematian mesin 2,5 detik lewat Handler
            // BARU (mainHandler di atas sudah dibersihkan
            // panggil-baliknya). Mesin TTS adalah sambungan ke
            // layanan mesin ucapan, bukan milik proses ini, jadi
            // ucapan yang sudah dikirim tetap diputar sistem walau
            // layanan aksesibilitas ini berhenti.
            val engine = tts
            tts = null
            if (engine != null) {
                Handler(Looper.getMainLooper()).postDelayed({
                    try {
                        engine.shutdown()
                    } catch (_: Exception) {
                    }
                }, 2500)
            }
        } else {
            tts?.stop()
            tts?.shutdown()
            tts = null
        }
        toneGen?.release()
        toneGen = null
        try {
            soundPool?.release()
        } catch (_: Exception) {
        }
        soundPool = null
        try {
            speechRecognizer?.destroy()
        } catch (_: Exception) {
        }
        speechRecognizer = null
        proximityListener?.let { sensorManager?.unregisterListener(it) }
        proximityListener = null
        abandonDuckFocus()
        try {
            lastHoveredNode?.recycle()
        } catch (_: Exception) {
        }
        lastHoveredNode = null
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

    /**
     * Baca satu set jenis navigasi dari prefs (disimpan sebagai
     * string "0,1,2,3"). Bila kunci baru belum ada, migrasi dari
     * kunci int lama: set berisi Default plus jenis lama itu.
     */
    private fun loadNavTypeSet(
        prefs: SharedPreferences,
        newKey: String,
        oldKey: String,
        defaultSet: Set<Int>,
    ): MutableSet<Int> {
        val saved = prefs.getString(newKey, null)
        if (saved != null) {
            // Ronde 4: saring ke kontrol yang SAH (16 kontrol,
            // id 0..15). Dulu tersaring `it in 0..5` sehingga
            // Kalimat/Baris/Judul/dst. terbuang saat dimuat.
            val parsed = saved.split(",")
                .mapNotNull { it.trim().toIntOrNull() }
                .filter { ReadingControls.isKnownControl(it) }
                .toSet()
            if (parsed.isNotEmpty()) {
                return parsed.toMutableSet()
            }
        }
        if (prefs.contains(oldKey)) {
            val old = prefs.getInt(oldKey, 0)
            return if (old == 0) {
                mutableSetOf(0)
            } else {
                mutableSetOf(0, old)
            }
        }
        return defaultSet.toMutableSet()
    }

    fun loadPrefs() {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        rate = prefs.getFloat("rate", 1.0f)
        pitch = prefs.getFloat("pitch", 1.0f)
        volume = prefs.getFloat("volume", 1.0f)
        languageTag = prefs.getString("language", "id-ID") ?: "id-ID"
        granularity = prefs.getInt("granularity", 1)
        speechPauseMs = prefs.getInt("speech_pause_ms", 0)
        verbosity = prefs.getInt("verbosity", 1)
        earcons = prefs.getBoolean("earcons", true)
        invertGestures = prefs.getBoolean("invert_gestures", false)
        autoReadNotifications = prefs.getBoolean("auto_read_notifications", true)
        notificationVoice = prefs.getBoolean("notification_voice", true)
        readingEnabled = prefs.getBoolean("reading_enabled", false)
        ttsEngine = prefs.getString("tts_engine", "") ?: ""
        notifTtsEngine =
            prefs.getString("notification_tts_engine", "") ?: ""
        secondaryLanguageTag = prefs.getString("secondary_language", "en-US") ?: "en-US"
        singleTtsEngine = prefs.getBoolean("single_tts_engine", true)
        duckAudio = prefs.getBoolean("duck_audio", false)
        accessibilityVolume = prefs.getBoolean("accessibility_volume", false)
        proximitySensor = prefs.getBoolean("proximity_sensor", false)
        touchToStop = prefs.getBoolean("touch_to_stop", false)
        emojiMode = prefs.getInt("emoji_mode", 0)
        readCustomLabels = prefs.getBoolean("read_custom_labels", false)
        readListItems = prefs.getBoolean("read_list_items", false)
        soundTheme = prefs.getString("sound_theme", "Gamelan") ?: "Gamelan"
        soundMove = prefs.getString("sound_move", "saron") ?: "saron"
        soundSelect = prefs.getString("sound_select", "gong") ?: "gong"
        soundError = prefs.getString("sound_error", "kendang") ?: "kendang"
        soundThemeVolume = prefs.getInt("sound_theme_volume", 60)
        vibrationFeedback = prefs.getBoolean("vibration_feedback", false)
        vibrationIntensity = prefs.getInt("vibration_intensity", 0)
        pageNavTypes = loadNavTypeSet(
            prefs,
            "page_nav_types",
            "page_nav_type",
            defaultSet = ReadingControls.DEFAULT_CHECKED,
        )
        viewNavTypes = loadNavTypeSet(
            prefs,
            "view_nav_types",
            "view_nav_type",
            defaultSet = ReadingControls.DEFAULT_CHECKED,
        )
        // Jenis halaman yang sedang aktif: yang pertama dicentang.
        // Jenis aktif = pilihan tersimpan pengguna
        // (active_nav_type) selama masih dicentang; BUKAN selalu
        // jenis pertama yang dicentang.
        // Konteks awal selalu TAMPILAN; konteks HALAMAN dikenali
        // dari pohon simpul saat daftar pertama dibangun.
        currentNavType = NavStrategy.resolveActive(
            prefs.getInt("active_nav_type", -1), viewNavTypes,
        )
        keepNavTypeOnWindowChange =
            prefs.getBoolean("keep_nav_type", false)
        multipartGestures = prefs.getBoolean("multipart_gestures", true)
        scrollAnnounce = prefs.getBoolean("scroll_announce", true)
        autoReadChat = prefs.getBoolean("auto_read_chat", false)
        gestureTheme = parseGestureTheme(
            prefs.getString("gesture_theme", "") ?: "",
        )
        // Jenis navigasi halaman mengatur mode baca bawaan.
        granularity = granularityForNavType(currentNavType)
        exploreMoreFocus = prefs.getBoolean("explore_more_focus", false)
        speedMode = prefs.getBoolean("speed_mode", false)
        loopNavigation = prefs.getBoolean("loop_navigation", true)
        emptyPromptBeforeLoop =
            prefs.getBoolean("empty_prompt_before_loop", false)
        newWebNavigation = prefs.getBoolean("new_web_navigation", true)
        autoScrollPage = prefs.getBoolean("auto_scroll_page", false)
        autoWindowSwitch = prefs.getBoolean("auto_window_switch", false)
        objectExploreMode = prefs.getBoolean("object_explore_mode", false)
        listItemNavigation =
            prefs.getBoolean("list_item_navigation", false)
        singleTapActivate =
            prefs.getBoolean("single_tap_activate", false)
        liftToActivate = prefs.getBoolean("lift_to_activate", false)
        liftWaitSound = prefs.getBoolean("lift_wait_sound", false)
        directTouch = prefs.getBoolean("direct_touch", true)
        exploreLiftActivate =
            prefs.getBoolean("explore_lift_activate", true)
        longPressActionMenu =
            prefs.getBoolean("long_press_action_menu", true)
        showUnavailableActions =
            prefs.getBoolean("show_unavailable_actions", true)
        longPressDelay = prefs.getInt("long_press_delay", 1)
        liftToActivateMenuOption =
            prefs.getBoolean("lift_to_activate_menu_option", false)
        liftToActivateNavButton =
            prefs.getBoolean("lift_to_activate_nav_button", true)
        volumeShortcut = prefs.getBoolean("volume_shortcut", true)
        showVolumePanel = prefs.getBoolean("show_volume_panel", true)
        volumeDuringLongText = prefs.getInt("volume_during_long_text", 0)
        volumeUpShort = prefs.getInt("volume_up_short", 0)
        volumeDownShort = prefs.getInt("volume_down_short", 0)
        volumeBothPause = prefs.getBoolean("volume_both_pause", false)
        headsetButton = prefs.getBoolean("headset_button", false)
        arrowKeysToMove = prefs.getBoolean("arrow_keys_to_move", true)
        announceFocusedControl =
            prefs.getBoolean("announce_focused_control", true)
        readPageElementTypes =
            prefs.getBoolean("read_page_element_types", true)
        guessUnlabeledLabel =
            prefs.getBoolean("guess_unlabeled_label", true)
        readUnlabeledIndex =
            prefs.getBoolean("read_unlabeled_index", false)
        readEditHint = prefs.getBoolean("read_edit_hint", false)
        readStatusFirst = prefs.getBoolean("read_status_first", true)
        announceChangedContent =
            prefs.getBoolean("announce_changed_content", false)
        autoReadScreen = prefs.getBoolean("auto_read_screen", false)
        announceWindowTitle =
            prefs.getBoolean("announce_window_title", true)
        announceCaller = prefs.getBoolean("announce_caller", false)
        dictionary = parseDictionary(
            prefs.getString("dictionary", "") ?: "",
        )
        filterWords = parseFilterWords(
            prefs.getString("filter_words", "") ?: "",
        )
        focusContentMode = prefs.getInt("focus_content_mode", 0)
        menu200 = Menu200.load(prefs)
        features3 = Features3.load(prefs)
        speechHistory3 = (prefs.getString("f3_speech_history", "") ?: "")
            .split("\n").filter { it.isNotBlank() }
        notifHistory3 = (prefs.getString("f3_notif_history", "") ?: "")
            .split("\n").filter { it.isNotBlank() }
        clipHistory = ClipboardHistory.decode(
            prefs.getString(ClipboardHistory.PREF_KEY, "") ?: "",
        )
        showFocusActions = prefs.getBoolean("focus_actions_show", false)
        expandedFunctions = prefs.getBoolean("expanded_functions", false)
        vibrationPatternMove = prefs.getInt("vib_pattern_move", 0)
        vibrationPatternActivate = prefs.getInt("vib_pattern_activate", 1)
        vibrationPatternBack = prefs.getInt("vib_pattern_back", 0)
        vibrationPatternError = prefs.getInt("vib_pattern_error", 2)
        vibrationPatternNotification =
            prefs.getInt("vib_pattern_notification", 3)
    }

    /** Baca kamus pengucapan dari JSON (kata -> dibaca sebagai). */
    private fun parseDictionary(jsonText: String): Map<String, String> {
        if (jsonText.isBlank()) {
            return emptyMap()
        }
        return try {
            val json = JSONObject(jsonText)
            val out = mutableMapOf<String, String>()
            val keys = json.keys()
            while (keys.hasNext()) {
                val key = keys.next()
                out[key] = json.optString(key, "")
            }
            out
        } catch (_: Exception) {
            emptyMap()
        }
    }

    /** Baca daftar kata yang disaring dari JSON (daftar kata). */
    private fun parseFilterWords(jsonText: String): List<String> {
        if (jsonText.isBlank()) {
            return emptyList()
        }
        return try {
            val json = JSONObject(jsonText)
            val out = mutableListOf<String>()
            val arr = json.optJSONArray("words") ?: return emptyList()
            for (i in 0 until arr.length()) {
                out.add(arr.optString(i, ""))
            }
            out.filter { it.isNotBlank() }
        } catch (_: Exception) {
            emptyList()
        }
    }

    /** Baca tema gerakan kustom dari JSON. Kosong berarti tema bawaan. */
    private fun parseGestureTheme(jsonText: String): Map<String, String> {
        if (jsonText.isBlank()) {
            return emptyMap()
        }
        return try {
            val json = JSONObject(jsonText)
            val out = mutableMapOf<String, String>()
            val keys = json.keys()
            while (keys.hasNext()) {
                val key = keys.next()
                out[key] = json.optString(key, "")
            }
            out
        } catch (_: Exception) {
            emptyMap()
        }
    }

    /** Muat suara gamelan (dibuat sendiri, 1-2 detik tiap berkas).
     * Muatan SoundPool berjalan asinkron: dihitung satu-satu lewat
     * OnLoadCompleteListener supaya suara tidak dimainkan sebelum
     * selesai dimuat. Bila hitungan tidak lengkap dalam 2 detik
     * (misalnya ada berkas yang gagal), muatan tetap dianggap selesai
     * — suara yang gagal dimuat punya id 0 dan tidak dimainkan. */
    private fun initSoundPool() {
        try {
            val attributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            soundPool = SoundPool.Builder()
                .setMaxStreams(4)
                .setAudioAttributes(attributes)
                .build()
            soundIds.clear()
            loadedSampleIds.clear()
            soundsLoadedCount = 0
            soundPool?.setOnLoadCompleteListener { _, sampleId, status ->
                if (status == 0) {
                    loadedSampleIds.add(sampleId)
                    soundsLoadedCount++
                    if (soundsLoadedCount >= soundsToLoad) {
                        soundsLoaded = true
                    }
                }
            }
            val registryIds = SoundRegistry.ids()
            val groupFiles = mutableListOf<String>()
            for (gid in SoundGroups.groupIds) {
                for (ev in SoundGroups.events) {
                    groupFiles.add(SoundGroups.fileFor(gid, ev))
                }
            }
            soundsToLoad = registryIds.size + groupFiles.size
            for (sid in registryIds) {
                val resId = resources.getIdentifier(
                    "snd_" + sid, "raw", packageName,
                )
                if (resId != 0) {
                    soundIds[sid] = soundPool?.load(this, resId, 1) ?: 0
                }
            }
            for (base in groupFiles) {
                val resId = resources.getIdentifier(
                    "snd_" + base, "raw", packageName,
                )
                if (resId != 0) {
                    soundIds[base] = soundPool?.load(this, resId, 1) ?: 0
                }
            }
            mainHandler.postDelayed({
                if (!soundsLoaded) {
                    soundsLoaded = true
                    if (pendingStartupSound) {
                        pendingStartupSound = false
                        playFeedbackSound("select")
                    }
                }
            }, 2000)
        } catch (_: Exception) {
            soundPool = null
        }
    }

    /**
     * Mainkan suara umpan balik: "next" (geser ke berikut, nada naik),
     * "prev" (geser ke sebelumnya, nada turun), "select" (gong saat
     * mengaktifkan), "error" (nada rendah saat gagal), "back" (kembali),
     * "notify" (notifikasi masuk). Dihormati pengaturan "Gunakan
     * umpan balik suara": bila mati, tidak ada suara. Tema "Gamelan"
     * memakai berkas wav buatan sendiri; tema "Standar" memakai bip
     * sistem.
     */
    fun playFeedbackSound(kind: String) {
        if (!earcons) {
            return
        }
        val event = when (kind) {
            "activate" -> "select"
            "next", "prev", "select", "error", "back", "notify",
            "up", "down", "left", "right", "focus", "longpress",
            "scrollup", "scrolldown", "pagescroll", "dialog", "copy",
            "paste", "volup", "voldown", "start", "stop", "charge",
            "uncharge", "batterylow", "keyboard", "gesture",
            "translate" -> kind
            else -> "next"
        }
        if (menu200.isNotEmpty()) {
            if (!Menu200.soundEnabled(menu200, event)) {
                return
            }
            val file = Menu200.resolveSoundFile(menu200, event)
            if (file == "custom") {
                playCustomSound(event)
            } else {
                playSoundById(file)
            }
            return
        }
        val chosen = when (kind) {
            "select", "notify" -> soundSelect
            "error" -> soundError
            else -> soundMove
        }
        playSoundById(chosen)
    }

    /** Mainkan berkas suara impor pengguna untuk satu kejadian. */
    fun playCustomSound(event: String) {
        try {
            val f = File(filesDir, "custom_sounds/$event.ogg")
            if (!f.exists()) {
                beep()
                return
            }
            mediaPlayer?.release()
            mediaPlayer = MediaPlayer().apply {
                setDataSource(f.absolutePath)
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build(),
                )
                prepare()
                start()
            }
        } catch (_: Exception) {
            beep()
        }
    }

    /** Mainkan satu suara efek menurut id-nya (pratinjau). */
    fun playSoundById(soundId: String) {
        val pool = soundPool
        val id = soundIds[soundId] ?: 0
        if (pool == null || id == 0) {
            beep()
            return
        }
        val vol = (soundThemeVolume.coerceIn(0, 100) / 100f)
        try {
            val stream = pool.play(id, vol, vol, 1, 0, 1.0f)
            if (stream == 0 && !loadedSampleIds.contains(id)) {
                // Berkas ini belum selesai dimuat SoundPool: coba lagi
                // sesaat lagi, JANGAN jatuh ke bip umum yang sama untuk
                // semua suara (akar bug pratinjau ronde 1).
                mainHandler.postDelayed({
                    try {
                        pool.play(id, vol, vol, 1, 0, 1.0f)
                    } catch (_: Exception) {
                    }
                }, 600)
            }
        } catch (_: Exception) {
            beep()
        }
    }

    fun previewSound(soundId: String) {
        playSoundById(soundId)
    }

    /** Getaran untuk satu kejadian: "move", "activate", "back",
     * "error", atau "notify". Tiap kejadian memakai pola getarannya
     * sendiri (Halus, Pendek, Panjang, Ganda, Panjang-Halus), dan
     * intensitas (Kecil/Sedang/Besar) mengatur kuatnya getaran. */
    fun vibrateForEvent(event: String) {
        if (!vibrationFeedback) {
            return
        }
        if (menu200.containsKey("m200_vib_" + event)) {
            vibratePattern(Menu200.intVal(menu200, "m200_vib_" + event))
            return
        }
        val pattern = when (event) {
            "move" -> vibrationPatternMove
            "activate" -> vibrationPatternActivate
            "back" -> vibrationPatternBack
            "error" -> vibrationPatternError
            "notify" -> vibrationPatternNotification
            else -> 0
        }
        vibratePattern(pattern)
    }

    /** Getaran singkat lama (untuk kompatibilitas pemanggil lama). */
    private fun vibrateFeedback() {
        vibrateForEvent("move")
    }

    /** Mainkan satu pola getaran. Amplitudo mengikuti intensitas:
     * Kecil = lembut, Sedang = sedang, Besar = kuat. */
    private fun vibratePattern(pattern: Int) {
        if (!vibrationFeedback) {
            return
        }
        val amplitude = when (vibrationIntensity) {
            1 -> 160
            2 -> 255
            else -> 80
        }
        try {
            val vibrator = vibrator ?: return
            when (pattern) {
                1 -> vibrator.vibrate(
                    VibrationEffect.createOneShot(40, amplitude),
                )
                2 -> vibrator.vibrate(
                    VibrationEffect.createOneShot(150, amplitude),
                )
                3 -> vibrator.vibrate(
                    VibrationEffect.createWaveform(
                        longArrayOf(0, 40, 60, 40),
                        intArrayOf(0, amplitude, 0, amplitude),
                        -1,
                    ),
                )
                4 -> vibrator.vibrate(
                    VibrationEffect.createOneShot(150, 80),
                )
                else -> vibrator.vibrate(
                    VibrationEffect.createOneShot(20, amplitude),
                )
            }
        } catch (_: Exception) {
            // HP lama tanpa VibrationEffect: getaran biasa.
            try {
                @Suppress("DEPRECATION")
                vibrator?.vibrate(40)
            } catch (_: Exception) {
            }
        }
    }

    /** Dipanggil MainActivity sesudah Dart mengubah pengaturan. */
    fun applySettingsFromPrefs() {
        loadPrefs()
        applyTtsSettings()
        applyProximityListener()
        // Volume bip mengikuti volume tema suara yang baru.
        toneGen?.release()
        toneGen = null
    }

    /** Simpan set jenis navigasi halaman dari aplikasi. */
    fun setPageNavTypes(types: String) {
        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString("page_nav_types", types)
            .apply()
        // loadPrefs mengatur ulang jenis aktif ke yang pertama
        // dicentang dan satuan bacanya.
        loadPrefs()
        unitIndex = -1
    }

    /** Simpan set jenis navigasi tampilan dari aplikasi. */
    fun setViewNavTypes(types: String) {
        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString("view_nav_types", types)
            .apply()
        loadPrefs()
    }

    /**
     * Ganti mesin TTS yang dipakai.
     *
     * JANGAN memakai setEngineByPackageName: menurut dokumentasi
     * Android cara itu sudah usang sejak API 14 dan TIDAK menjamin
     * mesin yang diminta benar-benar dimuat — bila mesin tidak
     * terpasang atau dimatikan, sistem diam-diam memakai mesin
     * bawaan. Itu sebabnya pengguna memilih SmartVoice tapi suara
     * yang keluar mesin lain. Cara yang benar: buat ulang
     * TextToSpeech dengan paket mesin itu lewat konstruktor
     * (initTts), lalu terapkan ulang bahasa, kecepatan, dan nada,
     * lalu ucapkan "Mesin TTS: <nama>." dengan mesin baru itu
     * sebagai bukti.
     */
    /** Buat (ulang) mesin teks ke ucapan notifikasi dari pilihan
     * tersimpan. Mesin dibuat dengan paketnya lewat konstruktor —
     * cara yang sama dengan mesin utama (bukan setEngineByPackageName
     * yang tidak menjamin). Kegagalan diumumkan dengan jujur lewat
     * mesin utama, sekali per keadaan gagal. */
    private fun initNotifTts() {
        try {
            notifTts?.shutdown()
        } catch (_: Exception) {
        }
        notifTts = null
        notifTtsReady = false
        if (notifTtsEngine.isBlank()) {
            return
        }
        val pkg = notifTtsEngine
        try {
            notifTts = TextToSpeech(
                this,
                { status ->
                    if (status == TextToSpeech.SUCCESS) {
                        notifTtsReady = true
                        notifFallbackAnnounced = false
                        val parts = secondaryLanguageTag.split("-", "_")
                        val locale = if (parts.size >= 2) {
                            Locale(parts[0], parts[1])
                        } else {
                            Locale(parts[0])
                        }
                        try {
                            val avail = notifTts
                                ?.isLanguageAvailable(locale) ?: -1
                            if (avail >= TextToSpeech.LANG_AVAILABLE) {
                                notifTts?.language = locale
                            }
                        } catch (_: Exception) {
                        }
                        val label = notifEngineLabel ?: pkg
                        speak(
                            "Mesin notifikasi: $label.",
                            interrupt = false,
                        )
                    } else {
                        notifTtsReady = false
                        announceNotifFallback(pkg)
                    }
                },
                pkg,
            )
        } catch (_: Exception) {
            notifTtsReady = false
            announceNotifFallback(pkg)
        }
    }

    /** Umumkan sekali bahwa mesin notifikasi tidak bisa dipakai
     * dan notifikasi dibacakan mesin utama. */
    private fun announceNotifFallback(pkg: String) {
        if (notifFallbackAnnounced) {
            return
        }
        notifFallbackAnnounced = true
        speak(
            "Mesin notifikasi $pkg tidak bisa dipakai. " +
                "Notifikasi dibacakan mesin utama.",
            interrupt = false,
        )
    }

    /** Pilih mesin teks ke ucapan notifikasi (dipanggil aplikasi
     * lewat saluran). Tersimpan di kunci notification_tts_engine —
     * tempat yang dibaca layanan ini — dan mesin dibuat ulang
     * saat itu juga. Kosong = ikut mesin utama. */
    fun setNotificationTtsEngine(packageName: String, label: String? = null) {
        if (packageName == notifTtsEngine && notifTts != null) {
            // Pilihan sama dan mesinnya sudah dibuat (mis. sinkron
            // pengaturan umum dari aplikasi): jangan buat ulang
            // dan jangan umumkan lagi.
            return
        }
        notifTtsEngine = packageName
        notifEngineLabel = label?.takeIf { it.isNotBlank() }
            ?: packageName.takeIf { it.isNotBlank() }
        notifFallbackAnnounced = false
        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString("notification_tts_engine", packageName)
            .apply()
        initNotifTts()
        if (packageName.isBlank()) {
            speak(
                "Mesin notifikasi ikut mesin utama.",
                interrupt = false,
            )
        }
    }

    /** Paket mesin notifikasi yang benar-benar aktif (siap pakai),
     * "" bila notifikasi memakai mesin utama. */
    fun getActiveNotificationEngine(): String =
        if (notifTtsReady && notifTtsEngine.isNotBlank()) {
            notifTtsEngine
        } else {
            ""
        }

    fun setTtsEngine(packageName: String, label: String? = null) {
        if (packageName == ttsEngine && ttsReady) {
            // Mesin sudah yang diminta; umumkan sekali supaya
            // pengguna yakin suaranya memang dari mesin itu.
            if (!label.isNullOrBlank()) {
                speak("Mesin TTS: $label.", interrupt = true)
            }
            return
        }
        ttsEngine = packageName
        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString("tts_engine", packageName)
            .apply()
        pendingEngineLabel = label?.takeIf { it.isNotBlank() }
            ?: packageName.takeIf { it.isNotBlank() }
        if (tts == null) {
            // Layanan belum membuat TTS; mesin dipakai saat initTts
            // berikutnya (saat layanan tersambung).
            return
        }
        ttsInitAttempts = 0
        ttsFallbackTried = false
        initTts()
    }

    /** Paket mesin TTS yang BENAR-BENAR dipakai layanan saat ini:
     * paket yang diteruskan ke konstruktor TextToSpeech terakhir
     * (keputusan TtsEngineResolver), "" berarti mesin bawaan. */
    fun getActiveTtsEngine(): String = activeCtorEngine3

    /** Daftarkan atau lepas pendengar sensor kedekatan sesuai pengaturan. */
    private fun applyProximityListener() {
        val manager = sensorManager ?: return
        val old = proximityListener
        if (old != null) {
            manager.unregisterListener(old)
            proximityListener = null
        }
        if (!proximitySensor && !Features3.pocketSensorActive(features3)) {
            return
        }
        val sensor = manager.getDefaultSensor(Sensor.TYPE_PROXIMITY)
            ?: return
        val listener = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent) {
                val distance = event.values.firstOrNull() ?: return
                proximityNear3 = distance < sensor.maximumRange
                if (proximityNear3 && proximitySensor) {
                    tts?.stop()
                }
            }

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
        }
        proximityListener = listener
        manager.registerListener(
            listener,
            sensor,
            SensorManager.SENSOR_DELAY_NORMAL,
        )
    }

    /** Minta fokus audio supaya audio lain mengecil saat berbicara. */
    private fun requestDuckFocus() {
        if (!duckAudio || duckFocusHeld) {
            return
        }
        try {
            val result = audioManager?.requestAudioFocus(
                audioFocusListener,
                AudioManager.STREAM_MUSIC,
                AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK,
            )
            duckFocusHeld =
                result == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
        } catch (_: Exception) {
            duckFocusHeld = false
        }
    }

    private fun abandonDuckFocus() {
        if (!duckFocusHeld) {
            return
        }
        try {
            audioManager?.abandonAudioFocus(audioFocusListener)
        } catch (_: Exception) {
        }
        duckFocusHeld = false
    }

    /** Terapkan kamus pengucapan (kata -> dibaca sebagai) dan saring
     * kata yang diblokir (diganti "disensor"). */
    private fun applyDictionaryAndFilter(text: String): String {
        return ServiceText.applyDictionaryAndFilter(
            text, dictionary, filterWords,
        )
    }

    /** Saring emoji dari teks sesuai mode pembacaan emoji. */
    private fun filterEmoji(text: String): String {
        if (emojiMode == 0) {
            return text
        }
        // Rentang emoji umum: simbol dingbat, piktograf, dan pasangan
        // surrogate (sebagian besar emoji modern). Bentuk \\u di string
        // ini dibaca java.util.regex.Pattern sebagai kode Unicode.
        val emoji = Regex(
            "[\\u2600-\\u27BF\\u2B00-\\u2BFF\\uD83C-\\uDBFF\\uDC00-\\uDFFF]+"        )
        return when (emojiMode) {
            1 -> emoji.replace(text, " emoji ")
            else -> emoji.replace(text, "")
        }.replace(Regex("\\s+"), " ").trim()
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
            playFeedbackSound("stop")
            tts?.stop()
            closeMenu(silent = true)
        } else {
            playFeedbackSound("start")
            speak("Membaca dimulai.", interrupt = true)
        }
    }

    // ------------------------------------------------------------------
    // Ucapan (TTS): ucapan baru selalu memotong ucapan lama
    // ------------------------------------------------------------------

    fun speak(text: String, interrupt: Boolean = true, useNotificationVoice: Boolean = false, context: String = "utama") {
        val engine = tts ?: return
        if (!ttsReady) {
            return
        }
        // Konteks suara: notifikasi memakai konteks "notif" kecuali
        // pemanggil menetapkan konteks sendiri (mis. konteks suara
        // per pengirim #28 dari contactCtx).
        val ctx200 = Features3.contextFor(
            features3, text,
            if (useNotificationVoice && context == "utama") {
                "notif"
            } else {
                context
            },
        )
        val screenOn3 = (getSystemService(Context.POWER_SERVICE)
            as? android.os.PowerManager)?.isInteractive ?: true
        if (Features3.pocketMuted(features3, proximityNear3, screenOn3)) {
            return
        }
        // Prioritas kamus (#127): "aplikasi" = kamus per aplikasi
        // (di dalam Features3.processText) berjalan SEBELUM kamus
        // umum; "umum" = kamus umum dulu seperti sebelumnya.
        val baseText3 = filterEmoji(text)
        val processed3 = if (
            Features3.strVal(features3, "f3_dict_priority") == "aplikasi"
        ) {
            applyDictionaryAndFilter(
                Features3.processText(baseText3, features3, lastEventPkg3),
            )
        } else {
            Features3.processText(
                applyDictionaryAndFilter(baseText3),
                features3, lastEventPkg3,
            )
        }
        val clean = Features3.withCount(
            features3,
            Menu200.processText(processed3, menu200),
        )
        if (clean.isNotBlank()) {
            lastSpokenText = clean
            spokenTotal3++
        }
        if (clean.isNotBlank() && Features3.historyEnabled(features3)) {
            speechHistory3 = Features3.addToHistory(
                speechHistory3, clean, features3,
            )
            try {
                val p3 = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                p3.edit()
                    .putString(
                        "f3_speech_history",
                        speechHistory3.joinToString("\n"),
                    )
                    .apply()
                if (Features3.bookmarkEnabled(features3)) {
                    p3.edit().putString("f3_bookmark_text", clean).apply()
                }
                if (Features3.historyCopyLast(features3)) {
                    clipHistory = ClipboardHistory.add(clipHistory, clean)
                    p3.edit().putString(
                        ClipboardHistory.PREF_KEY,
                        ClipboardHistory.encode(clipHistory),
                    ).apply()
                }
            } catch (_: Exception) {
            }
        }
        if (clean.isBlank()) {
            return
        }
        // Bila mesin TTS tunggal hidup, semua konten memakai TTS utama:
        // notifikasi tidak memakai bahasa dan suara sekunder.
        val useSecondary = useNotificationVoice &&
            notificationVoice &&
            !singleTtsEngine
        if (useSecondary) {
            val parts = secondaryLanguageTag.split("-", "_")
            val locale = if (parts.size >= 2) {
                Locale(parts[0], parts[1])
            } else {
                Locale(parts[0])
            }
            if (engine.isLanguageAvailable(locale) >=
                TextToSpeech.LANG_AVAILABLE
            ) {
                engine.language = locale
            }
            engine.setPitch(((pitch + 0.4f) * Menu200.factor(menu200, "pitch", "notif")).coerceIn(0.5f, 3.0f))
        } else {
            val parts = languageTag.split("-", "_")
            val locale = if (parts.size >= 2) {
                Locale(parts[0], parts[1])
            } else {
                Locale(parts[0])
            }
            if (engine.isLanguageAvailable(locale) >=
                TextToSpeech.LANG_AVAILABLE
            ) {
                engine.language = locale
            }
            engine.setPitch((pitch * Menu200.factor(menu200, "pitch", ctx200) * Features3.factorForPackage(features3, lastEventPkg3, "pitch") * Features3.languageFactor(features3, clean, "pitch")).coerceIn(0.5f, 3.0f))
        }
        try {
            engine.setSpeechRate(
                (rate * Menu200.factor(menu200, "rate", ctx200) * Features3.factorForPackage(features3, lastEventPkg3, "rate") * Features3.languageFactor(features3, clean, "rate") * Features3.profileFactor(features3, java.util.Calendar.getInstance().get(java.util.Calendar.HOUR_OF_DAY), "rate"))
                    .coerceIn(0.25f, 4.0f),
            )
        } catch (_: Exception) {
        }
        requestDuckFocus()
        val mode = if (interrupt) {
            TextToSpeech.QUEUE_FLUSH
        } else {
            TextToSpeech.QUEUE_ADD
        }
        val params = Bundle().apply {
            putFloat(
                TextToSpeech.Engine.KEY_PARAM_VOLUME,
                (volume * Menu200.factor(menu200, "vol", ctx200) * Features3.factorForPackage(features3, lastEventPkg3, "vol") * Features3.profileFactor(features3, java.util.Calendar.getInstance().get(java.util.Calendar.HOUR_OF_DAY), "vol"))
                    .coerceIn(0.05f, 1.0f),
            )
            putInt(
                TextToSpeech.Engine.KEY_PARAM_STREAM,
                if (accessibilityVolume) {
                    AudioManager.STREAM_ACCESSIBILITY
                } else {
                    AudioManager.STREAM_MUSIC
                },
            )
        }
        // Jalur mesin NOTIFIKASI (Ronde 4): ucapan notifikasi yang
        // diminta memakai suara notifikasi dibacakan mesin kedua
        // bila pengguna memilihnya dan mesinnya siap. Bila mesin
        // notifikasi dipilih tetapi belum siap, ucapan jatuh ke
        // mesin utama di bawah (kegagalannya sudah diumumkan lewat
        // announceNotifFallback saat pembuatan mesin).
        if (useNotificationVoice && notificationVoice &&
            notifTtsReady && notifTts != null
        ) {
            val nEngine = notifTts!!
            try {
                nEngine.setPitch(
                    ((pitch + 0.4f) * Menu200.factor(menu200, "pitch", "notif"))
                        .coerceIn(0.5f, 3.0f),
                )
                nEngine.setSpeechRate(
                    (rate * Menu200.factor(menu200, "rate", "notif"))
                        .coerceIn(0.25f, 4.0f),
                )
            } catch (_: Exception) {
            }
            nEngine.speak(
                clean,
                mode,
                params,
                "pla-notif-" + UUID.randomUUID().toString(),
            )
            return
        }
        engine.speak(
            clean,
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
                toneGen = ToneGenerator(
                    AudioManager.STREAM_MUSIC,
                    soundThemeVolume.coerceIn(0, 100),
                )
            }
            toneGen?.startTone(ToneGenerator.TONE_PROP_BEEP, 60)
        } catch (_: Exception) {
        }
    }

    // ------------------------------------------------------------------
    // Peristiwa aksesibilitas
    // ------------------------------------------------------------------

    override fun onAccessibilityEvent(event: AccessibilityEvent) {
        lastEventPkg3 = event.packageName?.toString().orEmpty()
        if (!readingEnabled) {
            return
        }
        when (event.eventType) {
            AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED -> {
                // Ronde 5 (cacat 3): umumkan fokus awal jendela baru
                // DARI PERISTIWA INI SENDIRI, seketika — jangan
                // menunggu pembangunan ulang daftar elemen (daftar
                // dibangun di latar sesudahnya). Sumber peristiwa
                // adalah pintu isi jendela menurut dokumentasi
                // resmi; labelnya diambil lewat
                // WindowAnnouncement.immediateLabel yang memang
                // tidak menerima daftar elemen. Fokus internal
                // disetel ulang untuk jendela baru supaya usap
                // pertama berangkat dari awal urutan baca.
                val srcNode = try {
                    event.source
                } catch (_: Exception) {
                    null
                }
                val srcLabel = srcNode?.let { nodeText(it) }
                val immediate = WindowAnnouncement.immediateLabel(
                    event.text.map { it.toString() }, srcLabel,
                )
                focusIndex = -1
                // Jendela baru: riwayat anti-ulang speakNode juga
                // disetel ulang, supaya elemen pertama jendela baru
                // tidak tertelan penyaring pengulangan jendela lama.
                lastNodeText3 = ""
                lastNodeIndex3 = -1
                if (srcNode != null && srcLabel != null) {
                    try {
                        srcNode.performAction(
                            AccessibilityNodeInfo
                                .ACTION_ACCESSIBILITY_FOCUS,
                        )
                    } catch (_: Exception) {
                    }
                    speakNode(srcNode, interrupt = true)
                    try {
                        srcNode.recycle()
                    } catch (_: Exception) {
                    }
                } else if (immediate != null) {
                    speak(immediate, interrupt = true)
                }
                rebuildNodesAsync()
                val winPkg3 = event.packageName?.toString().orEmpty()
                if (winPkg3.isNotBlank() && winPkg3 != currentWindowPkg3) {
                    currentWindowPkg3 = winPkg3
                    // Fokus awal jendela baru: label fokus per
                    // aplikasi (#11) dulu, lalu mode fokus awal
                    // umum (#76).
                    mainHandler.postDelayed({ applyFirstFocus3() }, 700)
                }
                vibrateForEvent("window")
                val clsName = event.className?.toString().orEmpty()
                if (clsName.contains("Dialog")) {
                    playFeedbackSound("dialog")
                }
                val imePkg = try {
                    Settings.Secure.getString(
                        contentResolver,
                        Settings.Secure.DEFAULT_INPUT_METHOD,
                    )?.substringBefore("/") ?: ""
                } catch (_: Exception) {
                    ""
                }
                if (imePkg.isNotEmpty() &&
                    event.packageName?.toString() == imePkg
                ) {
                    playFeedbackSound("keyboard")
                }
                if (!keepNavTypeOnWindowChange) {
                    // Jenis aktif TIDAK ditimpa diam-diam saat
                    // jendela berubah: pulihkan jenis pilihan
                    // pengguna yang tersimpan (active_nav_type),
                    // diselesaikan terhadap SET KONTEKS saat ini
                    // (Halaman/Tampilan), bukan selalu set halaman.
                    val savedActive = getSharedPreferences(
                        PREFS_NAME, Context.MODE_PRIVATE,
                    ).getInt("active_nav_type", -1)
                    val active = NavStrategy.resolveActive(
                        savedActive, checkedSetForCurrentContext(),
                    )
                    if (currentNavType != active) {
                        currentNavType = active
                        granularity = granularityForNavType(active)
                        unitIndex = -1
                    }
                } else {
                    // keepNavType hidup: kontrol aktif dipertahankan
                    // sejauh tercentang di set konteks baru; bila
                    // tidak tercentang, jatuh ke tercentang pertama
                    // set itu (reconcileActiveForContext).
                    reconcileActiveForContext(announce = false)
                }
                val title = event.text.joinToString(" ").trim()
                // Judul jendela hanya diucapkan bila fokus awal
                // tidak bisa diumumkan dari peristiwa (Ronde 5,
                // cacat 3): judul tidak boleh memotong atau
                // menggantikan pengumuman fokus awal.
                if (immediate == null && announceWindowTitle &&
                    Menu200.on(menu200, "m200_a_window") &&
                    title.isNotBlank()
                ) {
                    speak("Layar $title.", interrupt = true)
                }
                // Pengalihan jendela otomatis: elemen pertama
                // jendela baru — sudah diumumkan dari peristiwa di
                // atas bila sumbernya ada; bila tidak ada, tunggu
                // daftar baru selesai dibangun (bukan daftar basi
                // jendela lama). Baca layar otomatis: bacakan
                // seluruh layar jendela baru.
                if (autoReadScreen) {
                    readWholeScreen()
                } else if (autoWindowSwitch && srcNode == null) {
                    mainHandler.postDelayed({
                        val nodes = synchronized(nodeLock) {
                            nodeList.toList()
                        }
                        if (nodes.isNotEmpty() && readingEnabled) {
                            focusIndex = 0
                            speakNode(nodes[0], interrupt = true)
                        }
                    }, 350)
                }
            }
            AccessibilityEvent.TYPE_VIEW_HOVER_ENTER -> {
                val node = event.source ?: return
                if (Menu200.on(menu200, "m200_a_focus")) {
                    playFeedbackSound("focus")
                    vibrateForEvent("focus")
                }
                lastHoveredNode?.recycle()
                lastHoveredNode = node
                lastHoverTimeMs = SystemClock.uptimeMillis()
                // Ronde 5 (cacat 2): inti jelajah sentuh menurut
                // model TouchExplorer TalkBack — elemen di bawah
                // jari DIBERI fokus aksesibilitas, indeks fokus
                // internal DISINKRONKAN ke elemen itu (tanpa ini
                // usap berikutnya berangkat dari posisi basi dan
                // terasa mundur — cacat 1), lalu elemen itu
                // DIBACAKAN. Dulu cabang ini hanya menyimpan node
                // dan menjadwalkan klik lama: tidak ada satu pun
                // ucapan, jadi layar terasa "nggak mau" disentuh.
                try {
                    node.performAction(
                        AccessibilityNodeInfo.ACTION_ACCESSIBILITY_FOCUS,
                    )
                } catch (_: Exception) {
                }
                syncFocusIndexTo(node)
                if (!singleTapActivate) {
                    speakNode(node, interrupt = true)
                }
                // Ketuk sekali untuk mengaktifkan: sentuhan pertama
                // pada elemen langsung mengaktifkannya.
                if (singleTapActivate) {
                    val clicked = try {
                        node.performAction(
                            AccessibilityNodeInfo.ACTION_CLICK,
                        )
                    } catch (_: Exception) {
                        false
                    }
                    if (clicked) {
                        playFeedbackSound("select")
                        vibrateForEvent("activate")
                    }
                    return
                }
                // Telusuri dan angkat jari untuk mengaktifkan: sentuh
                // tahan pada elemen mensimulasikan klik lama.
                if (exploreLiftActivate) {
                    scheduleLongPress(node)
                }
            }
            AccessibilityEvent.TYPE_VIEW_HOVER_EXIT -> {
                // Jari meninggalkan elemen: batalkan klik lama yang
                // terjadwal untuk elemen itu (Ronde 5, cacat 2).
                cancelLongPress()
            }
            AccessibilityEvent.TYPE_VIEW_ACCESSIBILITY_FOCUSED -> {
                // Fokus aksesibilitas berpindah oleh sistem (dari
                // jelajah sentuh, aplikasi, atau layanan lain):
                // sinkronkan indeks internal lalu bacakan elemen
                // itu (Ronde 5, cacat 1 + 2). Pengulangan ucapan
                // untuk elemen yang sama dicegah speakNode.
                val node = event.source ?: return
                syncFocusIndexTo(node)
                speakNode(node, interrupt = true)
                try {
                    node.recycle()
                } catch (_: Exception) {
                }
            }
            AccessibilityEvent.TYPE_VIEW_ACCESSIBILITY_FOCUS_CLEARED -> {
                // Fokus aksesibilitas hilang: jangan biarkan indeks
                // internal menunjuk elemen yang sudah tidak fokus.
                focusIndex = -1
            }
            AccessibilityEvent.TYPE_TOUCH_EXPLORATION_GESTURE_START -> {
                playFeedbackSound("gesture")
                // Bila "Sentuh layar untuk menghentikan ucapan" hidup,
                // sentuhan pertama menghentikan ucapan yang sedang
                // berjalan; elemen di bawah jari tetap dibacakan sesudahnya.
                if (touchToStop) {
                    tts?.stop()
                }
                cancelLongPress()
                longPressFired = false
            }
            AccessibilityEvent.TYPE_TOUCH_EXPLORATION_GESTURE_END -> {
                cancelLongPress()
                if (longPressFired) {
                    return
                }
                // Angkat jari untuk mengaktifkan opsi menu.
                if (menuKind != MenuKind.NONE && liftToActivateMenuOption) {
                    activateMenuItem()
                    return
                }
                // Angkat jari untuk mengaktifkan tombol navigasi.
                val hovered = lastHoveredNode
                val hoveredPackage = try {
                    hovered?.packageName?.toString().orEmpty()
                } catch (_: Exception) {
                    ""
                }
                if (liftToActivateNavButton &&
                    hoveredPackage == "com.android.systemui" &&
                    hovered != null
                ) {
                    try {
                        hovered.performAction(
                            AccessibilityNodeInfo.ACTION_CLICK,
                        )
                    } catch (_: Exception) {
                    }
                    return
                }
                // Angkat jari dari suatu elemen untuk mengaktifkan.
                if (liftToActivate && hovered != null) {
                    val delayMs = when (longPressDelay) {
                        0 -> 200L
                        2 -> 1000L
                        else -> 500L
                    }
                    if (liftWaitSound) {
                        playFeedbackSound("select")
                    }
                    Handler(mainLooper).postDelayed({
                        try {
                            hovered.performAction(
                                AccessibilityNodeInfo.ACTION_CLICK,
                            )
                            playFeedbackSound("select")
                            vibrateForEvent("activate")
                        } catch (_: Exception) {
                        }
                    }, delayMs)
                }
            }
            AccessibilityEvent.TYPE_VIEW_FOCUSED,
            AccessibilityEvent.TYPE_VIEW_SELECTED,
            AccessibilityEvent.TYPE_VIEW_CLICKED -> {
                if (event.eventType ==
                    AccessibilityEvent.TYPE_VIEW_CLICKED &&
                    Menu200.on(menu200, "m200_a_click")
                ) {
                    playFeedbackSound("select")
                    vibrateForEvent("click")
                }
                val node = event.source ?: return
                syncFocusIndexTo(node)
                speakNode(node, interrupt = true)
            }
            AccessibilityEvent.TYPE_VIEW_TEXT_CHANGED -> {
                if (Menu200.on(menu200, "m200_a_typing")) {
                    playFeedbackSound("focus")
                }
                val node = event.source ?: return
                val text = node.text?.toString()?.trim().orEmpty()
                if (text.isNotEmpty()) {
                    speak(text, interrupt = true)
                }
            }
            AccessibilityEvent.TYPE_NOTIFICATION_STATE_CHANGED -> {
                val text = event.text.joinToString(" ").trim()
                if (text.isEmpty()) {
                    return
                }
                val pkg = event.packageName?.toString().orEmpty()
                if (autoReadChat && chatPackages.contains(pkg) &&
                    Menu200.on(menu200, "m200_a_chat")
                ) {
                    // Pesan obrolan dibacakan sendiri, walau bacaan
                    // notifikasi umum dimatikan.
                    playFeedbackSound("notify")
                    vibrateForEvent("notify")
                    speak(
                        "Pesan obrolan. $text",
                        interrupt = false,
                        useNotificationVoice = true,
                        context = "obrolan",
                    )
                    return
                }
                if (announceCaller && callPackages.contains(pkg) &&
                    Menu200.on(menu200, "m200_a_caller")
                ) {
                    // Panggilan masuk dibacakan sendiri, walau bacaan
                    // notifikasi umum dimatikan.
                    playFeedbackSound("notify")
                    vibrateForEvent("notify")
                    speak(
                        "Panggilan. $text",
                        interrupt = false,
                        useNotificationVoice = true,
                        context = "panggilan",
                    )
                    return
                }
                if (!autoReadNotifications) {
                    return
                }
                val catKey = when {
                    pkg.contains("youtube") || pkg.contains("music") ||
                        pkg.contains("spotify") -> "m200_a_media"
                    pkg.contains("facebook") || pkg.contains("instagram") ||
                        pkg.contains("twitter") || pkg.contains("tiktok") ||
                        pkg.contains("whatsapp") -> "m200_a_social"
                    pkg.contains("tokopedia") || pkg.contains("shopee") ||
                        pkg.contains("lazada") || pkg.contains("bukalapak") -> "m200_a_shop"
                    pkg.contains("bank") || pkg.contains("bca") ||
                        pkg.contains("dana") || pkg.contains("ovo") ||
                        pkg.contains("gopay") -> "m200_a_bank"
                    pkg.contains("news") || pkg.contains("detik") ||
                        pkg.contains("kompas") -> "m200_a_news"
                    pkg.startsWith("com.android") ||
                        pkg.contains("systemui") -> "m200_a_system"
                    pkg.contains("promo") -> "m200_a_promo"
                    else -> ""
                }
                if (catKey.isNotEmpty() && !Menu200.on(menu200, catKey)) {
                    return
                }
                // Judul/isi notifikasi dari ekstra Notification
                // (parcelableData) bila ada — untuk NotifJudulSaja /
                // IsiSaja / Pengirim / Grup / Panjang (#21-25) dan
                // konteks suara per pengirim (#28).
                var title3 = ""
                var body3 = text
                try {
                    val notif3 = event.parcelableData
                        as? android.app.Notification
                    val extras3 = notif3?.extras
                    if (extras3 != null) {
                        title3 = extras3.getCharSequence(
                            android.app.Notification.EXTRA_TITLE,
                        )?.toString().orEmpty()
                        val bodyExtra3 = extras3.getCharSequence(
                            android.app.Notification.EXTRA_BIG_TEXT,
                        )?.toString()
                            ?: extras3.getCharSequence(
                                android.app.Notification.EXTRA_TEXT,
                            )?.toString().orEmpty()
                        if (bodyExtra3.isNotBlank()) body3 = bodyExtra3
                        val sub3 = extras3.getCharSequence(
                            android.app.Notification.EXTRA_SUB_TEXT,
                        )?.toString().orEmpty()
                        if (sub3.isNotBlank() && title3.isNotBlank()) {
                            // Nama grup obrolan menempel pada judul
                            // sebagai "pengirim @ grup" untuk #24.
                            title3 = "$title3 @ $sub3"
                        }
                    }
                } catch (_: Exception) {
                }
                if (title3.isBlank()) {
                    title3 = pkg.substringAfterLast(".")
                }
                // Keputusan ronde 3: lewati / diam (simpan saja) /
                // baca, menurut aturan per aplikasi, jangan ganggu,
                // kata kunci, dan profil malam.
                val cal3 = java.util.Calendar.getInstance()
                val decision3 = Features3.notifDecision(
                    features3, pkg, text,
                    cal3.get(java.util.Calendar.HOUR_OF_DAY),
                    cal3.get(java.util.Calendar.DAY_OF_WEEK),
                )
                if (decision3 == "lewati") {
                    return
                }
                if (Features3.notifHistoryEnabled(features3)) {
                    notifHistory3 = Features3.addToNotifHistory(
                        notifHistory3, text, features3,
                    )
                    try {
                        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                            .edit()
                            .putString(
                                "f3_notif_history",
                                notifHistory3.joinToString("\n"),
                            )
                            .putString("f3_last_notif", text)
                            .apply()
                    } catch (_: Exception) {
                    }
                }
                notifSinceSummary3++
                notifTotal3++
                if (decision3 == "diam") {
                    return
                }
                // Bentuk ucapan notifikasi lewat notifText (#21-25):
                // judul saja / isi saja / pengirim / grup / batas
                // panjang — bukan lagi teks mentah peristiwa.
                val shaped3 = Features3.notifText(features3, title3, body3)
                if (shaped3.isBlank()) {
                    return
                }
                var spokenText = "Notifikasi. $shaped3"
                if (Menu200.on(menu200, "m200_a_package")) {
                    val appName = pkg.substringAfterLast(".")
                    if (appName.isNotBlank()) {
                        spokenText = "Notifikasi $appName. $text"
                    }
                }
                if (Menu200.on(menu200, "m200_a_timeprefix")) {
                    val jam = SimpleDateFormat("HH.mm", Locale("id", "ID"))
                        .format(Date())
                    spokenText = "Pukul $jam. $spokenText"
                }
                playFeedbackSound("notify")
                vibrateForEvent("notify")
                // Konteks suara per pengirim (#28): pengirim yang
                // dikenal memakai konteks suaranya sendiri.
                val ctx3 = Features3.contactCtx(features3, title3)
                speak(
                    spokenText,
                    interrupt = false,
                    useNotificationVoice = true,
                    context = ctx3,
                )
                // Kode verifikasi diucapkan sendiri, per digit,
                // diulang menurut pengaturan ronde 3.
                val otp3 = Features3.otpSpeech(features3, text)
                if (otp3 != null) {
                    speak(otp3, interrupt = false, useNotificationVoice = true)
                }
            }
            AccessibilityEvent.TYPE_VIEW_SCROLLED,
            AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED -> {
                if (event.eventType ==
                    AccessibilityEvent.TYPE_VIEW_SCROLLED &&
                    Menu200.on(menu200, "m200_a_scroll")
                ) {
                    playFeedbackSound("scrolldown")
                    vibrateForEvent("scroll")
                }
                rebuildNodesAsync()
                // Umumkan konten yang berubah, bila pengaturannya hidup.
                if (announceChangedContent &&
                    Menu200.on(menu200, "m200_a_content") &&
                    event.eventType ==
                    AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED
                ) {
                    val changed = event.source?.text?.toString()
                        ?.trim().orEmpty()
                    if (changed.isNotBlank()) {
                        speak(
                            changed.take(200),
                            interrupt = false,
                        )
                    }
                }
            }
        }
    }

    // Paket aplikasi telepon, untuk "Pengaturan Pengucapan Panggilan".
    private val callPackages = setOf(
        "com.android.server.telecom",
        "com.google.android.dialer",
        "com.samsung.android.dialer",
        "com.android.dialer",
    )

    /** Jadwalkan klik lama bila jari tetap menahan elemen. */
    private var longPressRunnable: Runnable? = null
    private var longPressFired = false

    private fun scheduleLongPress(node: AccessibilityNodeInfo) {
        cancelLongPress()
        val delayMs = when (longPressDelay) {
            0 -> 300L
            2 -> 1200L
            else -> 700L
        }
        val target = node
        val runnable = Runnable {
            longPressFired = true
            try {
                val done = target.performAction(
                    AccessibilityNodeInfo.ACTION_LONG_CLICK,
                )
                if (done) {
                    // Bunyi tekan lama digerbang m200_a_longpress
                    // (audit Ronde 4: dulu kunci ini tidak pernah
                    // dibaca sehingga pengaturannya mati).
                    if (Menu200.on(menu200, "m200_a_longpress")) {
                        playFeedbackSound("longpress")
                    }
                    vibrateForEvent("longpress")
                    speak("Klik lama.", interrupt = true)
                }
            } catch (_: Exception) {
            }
        }
        longPressRunnable = runnable
        Handler(mainLooper).postDelayed(runnable, delayMs)
    }

    private fun cancelLongPress() {
        longPressRunnable?.let { Handler(mainLooper).removeCallbacks(it) }
        longPressRunnable = null
    }

    // ------------------------------------------------------------------
    // Daftar elemen (dihitung di benang latar)
    // ------------------------------------------------------------------

    /** Sinkronkan [focusIndex] ke posisi [node] di daftar elemen
     * (Ronde 5, cacat 1). AccessibilityNodeInfo.equals membandingkan
     * jendela + id simpul sumber, jadi salinan simpul yang sama dari
     * peristiwa dan dari pengumpulan daftar bisa dicocokkan.
     * Tanpa sinkron ini, fokus sistem (dari sentuhan/aplikasi)
     * berpindah tetapi indeks internal diam di posisi lama —
     * usap kanan berikutnya lalu melompat ke elemen SEBELUM elemen
     * yang sedang dibaca, terasa sebagai arah terbalik. */
    private fun syncFocusIndexTo(node: AccessibilityNodeInfo) {
        val idx = synchronized(nodeLock) { nodeList.indexOf(node) }
        if (idx >= 0) {
            focusIndex = idx
        }
    }

    private var rebuildScheduled = false

    /** Bangun ulang daftar elemen di benang latar.
     * Ronde 4 (kecepatan respons): permintaan yang datang di dalam
     * jendela throttle TIDAK lagi dibuang — dulu `return` diam-diam
     * membuat daftar basi/tidak pernah diperbarui sesudah jendela
     * berubah. Sekarang dijadwalkan SATU pembangunan susulan tepat
     * sesudah jendela throttle berakhir. Gerak fokus tidak pernah
     * menunggu pembangunan ini: ia memakai daftar terakhir yang
     * tersedia (lihat moveFocus). */
    private fun rebuildNodesAsync(force: Boolean = false) {
        if (!::workerHandler.isInitialized) {
            return
        }
        val now = SystemClock.uptimeMillis()
        // Mode kecepatan: bangun ulang daftar lebih sering.
        val throttleMs = if (speedMode) 100L else 250L
        val elapsed = now - lastRebuildMs
        if (!force && elapsed < throttleMs) {
            if (!rebuildScheduled) {
                rebuildScheduled = true
                workerHandler.postDelayed({
                    rebuildScheduled = false
                    rebuildNodesAsync()
                }, throttleMs - elapsed)
            }
            return
        }
        lastRebuildMs = now
        workerHandler.post {
            val fresh = mutableListOf<AccessibilityNodeInfo>()
            try {
                collectNodes(rootInActiveWindow, 0, fresh)
            } catch (_: Exception) {
            }
            // Ronde 5 (cacat 4): kumpulkan juga jendela LAIN —
            // bilah navigasi (Kembali/Beranda/Aplikasi Terakhir)
            // hidup di jendela SystemUI, bukan di jendela aktif
            // aplikasi. Tanpa ini tombol bawah layar tidak pernah
            // masuk daftar lintasan dan tidak bisa dijelajahi.
            // Bendera FLAG_RETRIEVE_INTERACTIVE_WINDOWS sudah
            // diminta di XML dan di onServiceConnected.
            try {
                val activeRoot = rootInActiveWindow
                val extraRoots = windows.mapNotNull { win ->
                    try {
                        win.root
                    } catch (_: Exception) {
                        null
                    }
                }.filter { root ->
                    // Jendela aktif sudah dikumpulkan di atas:
                    // akarnya sama menurut equals simpul sumber,
                    // walau objek salinannya berbeda.
                    activeRoot == null || root != activeRoot
                }
                for (root in extraRoots) {
                    try {
                        collectNodes(root, 0, fresh)
                    } catch (_: Exception) {
                    }
                }
            } catch (_: Exception) {
            }
            // Ronde 5 (cacat 1): tata daftar menurut URUTAN BACA
            // VISUAL (atas ke bawah, kiri ke kanan dalam satu
            // baris) lewat ReadingOrder — urutan mentah hierarki
            // DFS tidak dijamin sama dengan urutan visual, dan
            // selisihnya terasa sebagai usap kanan yang berjalan
            // mundur. Urutan golongan pilihan pengguna (Features3)
            // tetap diterapkan sesudah ini seperti sebelumnya.
            try {
                if (fresh.size > 1) {
                    val boxes = fresh.map { node ->
                        val r = android.graphics.Rect()
                        val ok = try {
                            node.getBoundsInScreen(r)
                            !r.isEmpty
                        } catch (_: Exception) {
                            false
                        }
                        if (ok) {
                            ReadingOrder.Box(r.top, r.left, r.bottom, r.right)
                        } else {
                            null
                        }
                    }
                    val order = ReadingOrder.sortedIndices(boxes)
                    if (order.indices.any { order[it] != it }) {
                        val reordered = order.map { fresh[it] }
                        fresh.clear()
                        fresh.addAll(reordered)
                    }
                }
            } catch (_: Exception) {
            }
            // Urutan baca (#69 umum / #12 per aplikasi): susun daftar
            // elemen dengan golongan pilihan didahulukan (urut stabil,
            // urutan asli dipertahankan di dalam golongan).
            try {
                val pkgR = fresh.firstOrNull()?.packageName
                    ?.toString().orEmpty()
                if (pkgR.isNotBlank()) currentWindowPkg3 = pkgR
                val orderR = Features3.effectiveOrder(features3, pkgR)
                if (orderR != "biasa" && fresh.size > 1) {
                    val sortedR = fresh.sortedBy { node ->
                        Features3.orderRank(orderR, kindOf3(node))
                    }
                    fresh.clear()
                    fresh.addAll(sortedR)
                }
            } catch (_: Exception) {
            }
            // Deteksi konteks web dari pohon yang baru dikumpulkan
            // (termasuk kelas akar jendela, karena simpul WebView
            // penampung tidak selalu masuk daftar fokus).
            try {
                val rootCls = try {
                    rootInActiveWindow?.className?.toString().orEmpty()
                } catch (_: Exception) {
                    ""
                }
                val classNames = fresh.map {
                    it.className?.toString().orEmpty()
                } + rootCls
                val newWeb = WebContextDetector.isWebTree(classNames)
                if (newWeb != webContext) {
                    webContext = newWeb
                    mainHandler.post {
                        reconcileActiveForContext(announce = true)
                    }
                }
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
        // Penjelajahan web baru: elemen halaman web dikumpulkan lebih dalam.
        val isWeb = node?.className?.toString()
            ?.contains("WebView") == true
        val maxDepth = when {
            isWeb && newWebNavigation -> 30
            exploreMoreFocus -> 30
            else -> 20
        }
        val maxNodes = if (exploreMoreFocus) 1000 else 500
        if (node == null || depth > maxDepth || out.size >= maxNodes) {
            node?.recycle()
            return
        }
        // Kelengkapan baca (Ronde 4): keterlihatan memakai
        // ElementCollection.visibilityPasses — elemen berbatas
        // layar tetap dikumpulkan walau isVisibleToUser = false
        // (butir daftar di bawah lipatan, misalnya daftar
        // Pengaturan Aksesibilitas, dulu terbuang di sini sehingga
        // sebagian isi halaman tidak pernah terbaca). Kelayakan
        // fokus memakai ElementCollection.isFocusableCandidate:
        // teks, label contentDescription, klik, klik-lama,
        // centang, FOKUSABLE (peran tombol/saklar tanpa teks),
        // edit, atau judul — satu saja cukup.
        val bounds = android.graphics.Rect()
        val hasBounds = try {
            node.getBoundsInScreen(bounds)
            !bounds.isEmpty
        } catch (_: Exception) {
            false
        }
        val visibleOk = ElementCollection.visibilityPasses(
            node.isVisibleToUser,
            hasBounds,
            Features3.readHidden(features3),
        )
        val headingNode = try {
            Build.VERSION.SDK_INT >= 28 && node.isHeading
        } catch (_: Exception) {
            false
        }
        var keep = visibleOk && ElementCollection.isFocusableCandidate(
            ElementCollection.Facts(
                hasText = !node.text.isNullOrBlank(),
                hasDescription = !node.contentDescription.isNullOrBlank(),
                clickable = node.isClickable,
                longClickable = node.isLongClickable,
                checkable = node.isCheckable,
                focusable = node.isFocusable,
                editable = node.isEditable,
                heading = headingNode,
            ),
        )
        if (keep) {
            val clsN = node.className?.toString().orEmpty()
            val labelN = node.text?.toString()
                ?: node.contentDescription?.toString().orEmpty()
            // LewatiGambar (#78): gambar tanpa label dilewati.
            if (Features3.skipImages(features3) &&
                (clsN.contains("ImageView") ||
                    clsN.contains("ImageButton")) &&
                labelN.isBlank()
            ) {
                keep = false
            }
            // LewatiIklan (#77): elemen mirip iklan dilewati.
            if (keep && Features3.skipAds(features3) &&
                Features3.isAdLike(clsN, labelN)
            ) {
                keep = false
            }
        }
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

    /** Golongan elemen untuk urutan baca ronde 3. */
    private fun kindOf3(node: AccessibilityNodeInfo): String {
        val heading = try {
            Build.VERSION.SDK_INT >= 28 && node.isHeading
        } catch (_: Exception) {
            false
        }
        val cls = node.className?.toString().orEmpty()
        return ElementKinds.classify(cls, heading)
            ?: if (cls.contains("TextView") || cls.contains("EditText")) {
                "teks"
            } else {
                "lain"
            }
    }

    /** Nama jenis elemen dalam bahasa Indonesia, dari nama kelasnya. */
    private fun elementTypeName(node: AccessibilityNodeInfo): String {
        val cls = node.className?.toString().orEmpty()
        return when {
            cls.endsWith("Button") -> "Tombol"
            cls.endsWith("ImageButton") -> "Tombol gambar"
            cls.endsWith("CheckBox") -> "Kotak centang"
            cls.endsWith("RadioButton") -> "Tombol radio"
            cls.endsWith("Switch") -> "Saklar"
            cls.endsWith("EditText") -> "Kolom tulisan"
            cls.endsWith("TextView") -> "Teks"
            cls.endsWith("ImageView") -> "Gambar"
            cls.endsWith("SeekBar") -> "Penggeser"
            cls.endsWith("Spinner") -> "Daftar pilihan"
            cls.endsWith("ListView") -> "Daftar"
            cls.endsWith("RecyclerView") -> "Daftar"
            cls.endsWith("WebView") -> "Halaman web"
            cls.endsWith("Checkable") -> "Item bisa dicentang"
            else -> cls.substringAfterLast(".").ifEmpty { "Elemen" }
        }
    }

    /** Status elemen: dicentang, dipilih, tidak aktif, dan lainnya. */
    private fun elementStatus(node: AccessibilityNodeInfo): String {
        val parts = mutableListOf<String>()
        if (node.isCheckable) {
            parts.add(if (node.isChecked) "sudah dicentang" else "belum dicentang")
        }
        if (node.isSelected) {
            parts.add("dipilih")
        }
        if (!node.isEnabled) {
            parts.add("tidak aktif")
        }
        if (node.isPassword) {
            parts.add("kata sandi")
        }
        return parts.joinToString(", ")
    }

    private fun nodeText(node: AccessibilityNodeInfo): String? {
        val text = node.text?.toString()?.trim()?.takeIf { it.isNotBlank() }
        val description = node.contentDescription?.toString()?.trim()
            ?.takeIf { it.isNotBlank() }
        // Bila "Baca label buatan" hidup, label buatan (contentDescription)
        // didahulukan; bila mati, teks elemen didahulukan dan label buatan
        // hanya dipakai bila tidak ada teks.
        var label = if (readCustomLabels) {
            description ?: text
        } else {
            text ?: description
        }
        if (label == null) {
            // Menebak label item yang tidak berlabel: ID tampilan
            // tetap dibacakan meskipun tidak memiliki nama.
            if (guessUnlabeledLabel) {
                val viewId = try {
                    node.viewIdResourceName
                } catch (_: Exception) {
                    null
                }?.substringAfterLast("/")
                    ?.replace("_", " ")
                    ?.trim()
                    ?.takeIf { it.isNotBlank() }
                if (viewId != null) {
                    label = viewId
                }
            }
            // Membaca indeks kontrol yang tidak berlabel.
            if (label == null && readUnlabeledIndex) {
                val index = synchronized(nodeLock) {
                    nodeList.indexOf(node)
                }
                if (index >= 0) {
                    label = "Item ke ${index + 1}"
                }
            }
        }
        if (label == null) {
            return null
        }
        // Mode konten fokus "Hanya teks fokus": hanya labelnya.
        if (focusContentMode == 1 || verbosity == 0) {
            return label
        }
        // Jenis elemen: dibacakan bila "Bacakan fokus kontrol saat ini"
        // atau "Baca jenis elemen halaman" atau "Mode penelusuran
        // object" hidup.
        val typeName =
            if (announceFocusedControl || readPageElementTypes ||
                objectExploreMode
            ) {
                elementTypeName(node)
            } else {
                ""
            }
        val status = elementStatus(node)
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
        // Baca teks prompt dari kotak edit.
        var editHint = ""
        if (readEditHint && node.isEditable) {
            val prompt = try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    node.hintText?.toString()?.trim()
                } else {
                    null
                }
            } catch (_: Exception) {
                null
            }
            if (!prompt.isNullOrBlank()) {
                editHint = "Petunjuk: $prompt."
            }
        }
        // Bila "Baca daftar item" hidup, beri tahu bahwa elemen ini
        // adalah butir di dalam daftar.
        var listHint = ""
        if (readListItems) {
            val parent = try {
                node.parent
            } catch (_: Exception) {
                null
            }
            try {
                val parentClass = parent?.className?.toString().orEmpty()
                if (parentClass.contains("ListView") ||
                    parentClass.contains("RecyclerView") ||
                    parentClass.contains("AdapterView")
                ) {
                    listHint = "Item daftar."
                }
            } finally {
                try {
                    parent?.recycle()
                } catch (_: Exception) {
                }
            }
        }
        val after = listOf(hint, editHint, listHint)
            .filter { it.isNotEmpty() }
            .joinToString(" ")
        // Bacakan status item terlebih dahulu, bila pengaturannya hidup.
        return if (readStatusFirst && status.isNotEmpty()) {
            val head = listOf(typeName, "Status: $status.")
                .filter { it.isNotEmpty() }
                .joinToString(" ")
            listOf(head, label, after)
                .filter { it.isNotEmpty() }
                .joinToString(" ")
        } else {
            val head = typeName
            val tail = listOf(status, after)
                .filter { it.isNotEmpty() }
                .joinToString(" ")
            listOf(head, label, tail)
                .filter { it.isNotEmpty() }
                .joinToString(" ")
        }
    }

    /** Info tambahan elemen: didelegasikan ke Menu200Extras. */
    private fun elementExtras200(node: AccessibilityNodeInfo): String {
        val nodes = synchronized(nodeLock) { nodeList.toList() }
        val base = Menu200Extras.extras(
            node, menu200, nodes, showFocusActions,
        )
        // Ronde 3: posisi elemen + hitungan teks fokus menurut
        // format yang dipilih (f3_pos_format / f3_count_focus).
        val idx3 = nodes.indexOf(node)
        val text3 = node.text?.toString()
            ?: node.contentDescription?.toString().orEmpty()
        val suffix3 = Features3.describeSuffix(
            features3, idx3, nodes.size, text3,
        )
        return listOf(base, suffix3).filter { it.isNotBlank() }
            .joinToString(", ")
    }

    private fun speakNode(node: AccessibilityNodeInfo, interrupt: Boolean) {
        var text = nodeText(node) ?: return
        currentText = node.text?.toString()
            ?: node.contentDescription?.toString().orEmpty()
        unitIndex = -1
        // UlangBaris (#80): baris yang sama pada fokus yang sama
        // tidak diulang, kecuali pengaturannya hidup.
        val nodeIdx3 = synchronized(nodeLock) { nodeList.indexOf(node) }
        if (!Features3.repeatLine(features3) &&
            text == lastNodeText3 && nodeIdx3 == lastNodeIndex3 &&
            nodeIdx3 >= 0
        ) {
            return
        }
        lastNodeText3 = text
        lastNodeIndex3 = nodeIdx3
        // BacaKode (#86): teks yang tampak seperti kode dibaca
        // dengan nama simbol.
        if (Features3.readCode(features3) &&
            currentText.any { it in "{}()[];=<>#@" }
        ) {
            text = Features3.codeText(currentText) +
                elementExtras200(node)
            speak(text, interrupt = interrupt)
            afterSpeakNode3()
            return
        }
        // Salin TIDAK lagi otomatis: menyalin hanya lewat tindakan
        // salin yang disengaja (menu aksi, menu papan klip, gestur
        // salin). Jenis tampilan "Terjemahan": bacakan terjemahan.
        if (viewNavTypes.contains(NAV_TRANSLATE) && currentText.isNotBlank()) {
            playFeedbackSound("translate")
            speakNodeTranslated(currentText)
            return
        }
        val ctxNode = when {
            try {
                Build.VERSION.SDK_INT >= 28 && node.isHeading
            } catch (_: Exception) {
                false
            } -> "judul"
            isListItemNode(node) -> "daftar"
            else -> "utama"
        }
        speak(
            text + elementExtras200(node),
            interrupt = interrupt,
            context = ctxNode,
        )
        afterSpeakNode3()
    }

    /** Sesudah elemen dibacakan: simpan posisi otomatis (#148) dan
     * jadwalkan baca-ulang otomatis (#91/#92) — dibatalkan begitu
     * fokus berpindah ke elemen lain. */
    private fun afterSpeakNode3() {
        if (Features3.bookmarkAuto(features3)) {
            saveBookmark3(announce = false)
        }
        autoRepeatRunnable3?.let { mainHandler.removeCallbacks(it) }
        autoRepeatRunnable3 = null
        if (Features3.autoRepeatOn(features3)) {
            val txt = lastSpokenText
            val idx = focusIndex
            if (txt.isNotBlank()) {
                val r = Runnable {
                    if (readingEnabled && focusIndex == idx) {
                        speak(txt, interrupt = false)
                    }
                }
                autoRepeatRunnable3 = r
                mainHandler.postDelayed(
                    r,
                    Features3.autoRepeatSec(features3) * 1000L,
                )
            }
        }
    }

    // ------------------------------------------------------------------
    // Navigasi fokus
    // ------------------------------------------------------------------

    /** Berhenti bicara SEKARANG (Ronde 4, kecepatan respons).
     * Akar lambat lama: satu-satunya penghenti ucapan adalah
     * QUEUE_FLUSH di dalam speak(), yang baru berjalan SESUDAH
     * pemrosesan teks panjang speak() selesai dan ucapan berikutnya
     * dikirim ke mesin — jadi gestur navigasi tidak memotong ucapan
     * yang sedang berjalan sampai ucapan barunya siap. Sekarang
     * setiap gestur navigasi memanggil tts.stop() PERTAMA, sebelum
     * fokus bergerak. Urutan ini diuji di NavOrderTest. */
    fun stopSpeechNow() {
        try {
            tts?.stop()
        } catch (_: Exception) {
        }
    }

    fun moveFocus(delta: Int, jump: Int = 1) {
        stopSpeechNow()
        val all = synchronized(nodeLock) { nodeList.toList() }
        if (all.isEmpty()) {
            playFeedbackSound("error")
            vibrateForEvent("error")
            speak("Tidak ada elemen di layar ini.", interrupt = true)
            return
        }
        // Gunakan item daftar untuk berpindah: hanya antar butir daftar.
        val nodes = if (listItemNavigation) {
            val listed = all.filter { isListItemNode(it) }
            if (listed.isEmpty()) all else listed
        } else {
            all
        }
        val step = delta * jump
        // Ronde 5 (cacat 1): aritmetika indeks SATU sumber di
        // FocusMovement — delta positif selalu menaikkan indeks
        // (berikutnya), negatif selalu menurunkannya. Jalur gulir
        // otomatis di tepi memakai wouldExit, sisanya nextIndex
        // (loop membungkus, tanpa loop menjepit di tepi).
        var wrapped = false
        var next: Int
        if (!loopNavigation && autoScrollPage &&
            FocusMovement.wouldExit(focusIndex, step, nodes.size)
        ) {
            // Gulir halaman otomatis saat mencapai akhir halaman.
            playFeedbackSound("pagescroll")
            scrollScreen(forward = step > 0)
            rebuildNodesAsync()
            next = if (step > 0) 0 else nodes.size - 1
        } else {
            next = FocusMovement.nextIndex(
                focusIndex, step, nodes.size, loopNavigation,
            )
            wrapped = loopNavigation && focusIndex >= 0 &&
                FocusMovement.wouldExit(focusIndex, step, nodes.size)
        }
        // Menambahkan prompt kosong sebelum loop: jeda hening singkat
        // sebelum membacakan elemen pertama sesudah loop.
        if (wrapped && emptyPromptBeforeLoop) {
            try {
                tts?.playSilentUtterance(300, TextToSpeech.QUEUE_FLUSH, "pla-pause")
            } catch (_: Exception) {
            }
        }
        focusIndex = next
        val node = nodes[next]
        try {
            node.performAction(AccessibilityNodeInfo.ACTION_ACCESSIBILITY_FOCUS)
        } catch (_: Exception) {
        }
        playFeedbackSound(if (delta > 0) "next" else "prev")
        vibrateForEvent("move")
        speakNode(node, interrupt = true)
    }

    /** Apakah node ini butir di dalam daftar (ListView/RecyclerView). */
    private fun isListItemNode(node: AccessibilityNodeInfo): Boolean {
        val parent = try {
            node.parent
        } catch (_: Exception) {
            null
        }
        var result = false
        try {
            val parentClass = parent?.className?.toString().orEmpty()
            result = parentClass.contains("ListView") ||
                parentClass.contains("RecyclerView") ||
                parentClass.contains("AdapterView")
        } finally {
            try {
                parent?.recycle()
            } catch (_: Exception) {
            }
        }
        return result
    }

    fun activateFocused() {
        // Ronde 5 (cacat 4): target ketuk ganda menurut
        // ActivationTarget — elemen yang difokuskan SISTEM menang
        // (findFocus aksesibilitas), lalu elemen terakhir yang
        // dijelajahi jari, terakhir elemen daftar internal. Dulu
        // hanya daftar internal yang diklik: tombol bilah navigasi
        // yang dijelajahi jari tidak pernah yang terklik, jadi
        // terasa tidak berfungsi.
        val systemFocused = try {
            findFocus(AccessibilityNodeInfo.FOCUS_ACCESSIBILITY)
        } catch (_: Exception) {
            null
        }
        val listed = synchronized(nodeLock) {
            nodeList.getOrNull(focusIndex)
        }
        val hoveredUsable = lastHoveredNode?.takeIf { h ->
            synchronized(nodeLock) { nodeList.indexOf(h) } < 0
        }
        val node = ActivationTarget.choose(
            systemFocused, hoveredUsable, listed,
        ) ?: run {
            playFeedbackSound("error")
            vibrateForEvent("error")
            speak("Belum ada elemen yang difokus.", interrupt = true)
            return
        }
        val clicked = if (directTouch) {
            // Sentuhan langsung dari perangkat: ketuk titik tengah
            // elemen lewat gerakan sistem, membantu aplikasi yang
            // tidak merespons ACTION_CLICK.
            tapNodeDirectly(node)
        } else {
            try {
                node.performAction(AccessibilityNodeInfo.ACTION_CLICK)
            } catch (_: Exception) {
                false
            }
        }
        if (clicked) {
            playFeedbackSound("select")
            vibrateForEvent("activate")
            speak("Diaktifkan.", interrupt = true)
        } else {
            playFeedbackSound("error")
            vibrateForEvent("error")
            speak("Elemen ini tidak bisa diaktifkan.", interrupt = true)
        }
        // Simpul dari findFocus adalah salinan milik pemanggil:
        // kembalikan. Simpul daftar internal JANGAN dikembalikan
        // di sini (milik nodeList).
        if (node === systemFocused) {
            try {
                node.recycle()
            } catch (_: Exception) {
            }
        }
    }

    /** Ketuk titik tengah elemen dengan gerakan sistem (dispatchGesture). */
    private fun tapNodeDirectly(node: AccessibilityNodeInfo): Boolean {
        return try {
            val rect = android.graphics.Rect()
            node.getBoundsInScreen(rect)
            if (rect.isEmpty) {
                return node.performAction(AccessibilityNodeInfo.ACTION_CLICK)
            }
            val x = (rect.left + rect.right) / 2f
            val y = (rect.top + rect.bottom) / 2f
            val path = android.graphics.Path().apply { moveTo(x, y) }
            val stroke = GestureDescription.StrokeDescription(path, 0, 80)
            val gesture = GestureDescription.Builder()
                .addStroke(stroke)
                .build()
            val dispatched = dispatchGesture(gesture, null, null)
            // Bila gerakan tidak terkirim, pakai ACTION_CLICK biasa.
            if (dispatched) {
                true
            } else {
                node.performAction(AccessibilityNodeInfo.ACTION_CLICK)
            }
        } catch (_: Exception) {
            try {
                node.performAction(AccessibilityNodeInfo.ACTION_CLICK)
            } catch (_: Exception) {
                false
            }
        }
    }

    fun moveByUnit(delta: Int) {
        stopSpeechNow()
        if (currentText.isBlank()) {
            speak("Tidak ada teks.", interrupt = true)
            return
        }
        val units = TextUnits.split(granularity, currentText)
        if (units.isEmpty()) {
            return
        }
        val next = if (unitIndex < 0) {
            if (delta > 0) 0 else units.size - 1
        } else {
            (unitIndex + delta).coerceIn(0, units.size - 1)
        }
        unitIndex = next
        playFeedbackSound(if (delta > 0) "right" else "left")
        vibrateForEvent("move")
        val unit = units[next]
        val spoken = when (granularity) {
            TextUnits.CHARACTER -> "Huruf $unit"
            else -> unit
        }
        speak(spoken, interrupt = true)
    }

    /**
     * Ganti jenis navigasi ke yang BERIKUTNYA/SEBELUMNYA — hanya
     * di antara jenis yang DICENTANG di "Pengaturan Gestur Default"
     * (multi-pilih seperti CSR). Dipanggil usap atas/bawah saat
     * membaca, TANPA membuka aplikasi. Mengumumkan jenis baru
     * dengan suara ("Mode baca: Kata.").
     */
    /** Set centang kontrol untuk konteks saat ini: HALAMAN bila
     * konten web, TAMPILAN bila aplikasi. Kedua set independen —
     * mengubah satu set tidak mengubah set lain. */
    private fun checkedSetForCurrentContext(): Set<Int> =
        WebContextDetector.checkedSetFor(webContext, pageNavTypes, viewNavTypes)

    /** Samakan kontrol aktif dengan set konteks saat ini (dipakai
     * saat konteks berpindah dan saat jendela berubah): kontrol
     * aktif dipertahankan sejauh tercentang di set konteks baru —
     * inilah perilaku keepNavType sesudah pemisahan dua set —
     * bila tidak tercentang, jatuh ke kontrol tercentang pertama
     * di set itu dan (bila [announce]) diumumkan, supaya mode yang
     * diumumkan selalu sama dengan mode yang benar-benar dipakai
     * gerakan berikutnya. */
    private fun reconcileActiveForContext(announce: Boolean) {
        val resolved = WebContextDetector.reconcileActive(
            currentNavType, checkedSetForCurrentContext(),
        )
        if (resolved != currentNavType) {
            currentNavType = resolved
            granularity = granularityForNavType(resolved)
            unitIndex = -1
            getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putInt("granularity", granularity)
                .putInt("active_nav_type", currentNavType)
                .apply()
            if (announce) {
                speak(
                    "Kontrol baca: ${navTypeName(currentNavType)}.",
                    interrupt = true,
                )
            }
        }
    }

    private fun cycleNavType(delta: Int) {
        // Siklus kontrol baca (Ronde 4): hanya melewati kontrol
        // yang TERCENTANG DI SET KONTEKS SAAT INI (Halaman untuk
        // web, Tampilan untuk aplikasi), dalam urutan
        // ReadingControls.ALL, dan tetap dihormati saringan
        // Menu200 bila pengguna memakainya.
        val contextSet = checkedSetForCurrentContext()
        val allowed = contextSet
            .filter { Menu200.navAllowed(menu200, it) }
            .toSet()
            .ifEmpty { contextSet }
        if (allowed.isEmpty()) {
            return
        }
        currentNavType = ReadingControls.cycle(
            currentNavType, allowed, delta, pageContext = webContext,
        )
        granularity = granularityForNavType(currentNavType)
        unitIndex = -1
        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putInt("granularity", granularity)
            .putInt("active_nav_type", currentNavType)
            .apply()
        playFeedbackSound(if (delta > 0) "down" else "up")
        vibrateForEvent("move")
        speak(
            "Kontrol baca: ${navTypeName(currentNavType)}.",
            interrupt = true,
        )
    }

    /**
     * Pindah maju/mundur menurut jenis navigasi yang sedang aktif
     * (dipanggil usap kiri/kanan saat membaca):
     * - Default: pindah antar elemen.
     * - Karakter/Kata/Paragraf: pindah huruf/kata/baris di dalam
     *   teks elemen yang difokus.
     * - Terjemahan: pindah antar elemen, bacakan terjemahannya.
     */
    /** Gerak HORIZONTAL (kiri/kanan) Ronde 4: SELALU pindah
     * elemen (Default) apa pun kontrol baca aktifnya, di semua
     * aplikasi — termasuk Pengaturan/Aksesibilitas sistem. Sesudah
     * pindah, kursor satuan teks disetel ulang ke awal teks elemen
     * baru (unitIndex = -1; speakNode juga menyetelnya). */
    fun moveHorizontalElement(delta: Int) {
        stopSpeechNow()
        unitIndex = -1
        moveFocus(delta)
    }

    /** Gerak VERTIKAL (atas/bawah) Ronde 4: menerapkan kontrol
     * baca aktif lewat NavStrategy.planFor. Bawah (delta +1)
     * menaikkan Kecepatan/Volume; atas (delta -1) menurunkan —
     * konsisten dengan gerak maju kontrol lain. Salin menyalin
     * teks elemen fokus dan mengumumkan tersalin; Terjemahan
     * menerjemahkan dan mengucapkan teks elemen fokus. */
    fun moveVerticalByControl(delta: Int) {
        stopSpeechNow()
        val plan = NavStrategy.planFor(currentNavType)
        when (plan.action) {
            NavStrategy.ACTION_TEXT_UNIT -> {
                granularity = plan.unit
                moveByUnit(delta)
            }
            NavStrategy.ACTION_SAME_KIND -> {
                val kind = plan.kind
                if (kind != null) {
                    moveFocusByKind(delta, kind)
                } else {
                    moveFocus(delta)
                }
            }
            NavStrategy.ACTION_PAGE -> moveByPage(delta)
            NavStrategy.ACTION_SPEED ->
                adjustRate(0.1f * NavStrategy.adjustSign(delta))
            NavStrategy.ACTION_VOLUME ->
                adjustVolume(0.1f * NavStrategy.adjustSign(delta))
            NavStrategy.ACTION_COPY -> copyFocusedText()
            NavStrategy.ACTION_TRANSLATED -> {
                if (currentText.isNotBlank()) {
                    playFeedbackSound("translate")
                    speakNodeTranslated(currentText)
                } else {
                    speak("Tidak ada teks fokus.", interrupt = true)
                }
            }
            else -> moveFocus(delta)
        }
    }

    /** Nama lama dipertahankan sebagai alias gerak vertikal untuk
     * pemanggil lama (menu/eksternal); kanan/kiri TIDAK lagi lewat
     * sini sejak Ronde 4. */
    fun moveByCurrentNavType(delta: Int) {
        moveVerticalByControl(delta)
    }

    /** Kontrol Halaman: gulir satu halaman lalu baca dari posisi
     * hasil gulir (elemen pertama sesudah gulir maju, terakhir
     * sesudah gulir mundur). */
    private fun moveByPage(delta: Int) {
        stopSpeechNow()
        scrollScreen(forward = delta > 0)
        mainHandler.postDelayed({
            rebuildNodesAsync(force = true)
            mainHandler.postDelayed({
                val nodes = synchronized(nodeLock) { nodeList.toList() }
                if (nodes.isEmpty()) {
                    speak("Tidak ada elemen di layar ini.", interrupt = true)
                } else {
                    focusIndex = if (delta > 0) 0 else nodes.size - 1
                    val node = nodes[focusIndex]
                    try {
                        node.performAction(
                            AccessibilityNodeInfo.ACTION_ACCESSIBILITY_FOCUS,
                        )
                    } catch (_: Exception) {
                    }
                    speakNode(node, interrupt = true)
                }
            }, 120)
        }, 350)
    }

    /** Apakah simpul ini termasuk golongan [kind] menurut
     * ElementKinds.kindsOf (multi-golongan), dengan tambahan:
     * Tabel juga menghitung sel tabel (collectionItemInfo dari
     * penggolong tabel ronde 3) dan wadah tabel. */
    private fun nodeMatchesKind(
        node: AccessibilityNodeInfo,
        kind: String,
    ): Boolean {
        val heading = try {
            Build.VERSION.SDK_INT >= 28 && node.isHeading
        } catch (_: Exception) {
            false
        }
        val label = node.text?.toString()
            ?: node.contentDescription?.toString().orEmpty()
        val kinds = ElementKinds.kindsOf(
            node.className?.toString().orEmpty(),
            heading,
            hasLabel = label.isNotBlank(),
            landmarkHint = node.contentDescription?.toString().orEmpty(),
        )
        if (kind in kinds) {
            return true
        }
        if (kind == ElementKinds.TABLE) {
            val hasCellInfo = try {
                node.collectionItemInfo != null ||
                    node.collectionInfo != null
            } catch (_: Exception) {
                false
            }
            if (hasCellInfo) {
                return true
            }
        }
        return false
    }

    /** Pindah fokus hanya antar elemen satu golongan (judul,
     * tautan, tombol, daftar, kontrol, dan golongan khusus web
     * tabel/formulir/gambar/landmark). */
    private fun moveFocusByKind(delta: Int, kind: String) {
        stopSpeechNow()
        val all = synchronized(nodeLock) { nodeList.toList() }
        var matches = all.filter { node -> nodeMatchesKind(node, kind) }
        // Landmark: bila peran/semantik tidak tersedia di pohon
        // ini, jatuh ke judul terdekat (daftar judul) sesuai brief.
        if (matches.isEmpty() && kind == ElementKinds.LANDMARK) {
            matches = all.filter { node ->
                nodeMatchesKind(node, ElementKinds.HEADING)
            }
        }
        if (matches.isEmpty()) {
            playFeedbackSound("error")
            vibrateForEvent("error")
            speak("Tidak ada $kind di layar ini.", interrupt = true)
            return
        }
        val currentPos = matches.indexOfFirst {
            all.indexOf(it) == focusIndex
        }
        val nextPos = if (currentPos < 0) {
            if (delta > 0) 0 else matches.size - 1
        } else {
            (currentPos + delta).coerceIn(0, matches.size - 1)
        }
        focusIndex = all.indexOf(matches[nextPos])
        try {
            matches[nextPos].performAction(
                AccessibilityNodeInfo.ACTION_ACCESSIBILITY_FOCUS,
            )
        } catch (_: Exception) {
        }
        playFeedbackSound(if (delta > 0) "next" else "prev")
        vibrateForEvent("move")
        speakNode(matches[nextPos], interrupt = true)
    }

    /** Pindah elemen lalu bacakan terjemahan teks elemen itu. */
    private fun moveFocusTranslated(delta: Int) {
        val all = synchronized(nodeLock) { nodeList.toList() }
        if (all.isEmpty()) {
            playFeedbackSound("error")
            vibrateForEvent("error")
            speak("Tidak ada elemen di layar ini.", interrupt = true)
            return
        }
        // Pakai pindah fokus tanpa suara — ucapannya diganti
        // terjemahan di bawah.
        moveFocusSilent(delta)
        val node = synchronized(nodeLock) {
            nodeList.getOrNull(focusIndex)
        } ?: return
        val text = nodeText(node) ?: return
        currentText = node.text?.toString().orEmpty()
        unitIndex = -1
        speakNodeTranslated(text)
    }

    /** Pindah fokus tanpa suara (dipakai mode Terjemahan). */
    private fun moveFocusSilent(delta: Int) {
        val all = synchronized(nodeLock) { nodeList.toList() }
        if (all.isEmpty()) {
            return
        }
        val nodes = if (listItemNavigation) {
            val listed = all.filter { isListItemNode(it) }
            if (listed.isEmpty()) all else listed
        } else {
            all
        }
        var next = if (focusIndex < 0) {
            if (delta > 0) 0 else nodes.size - 1
        } else {
            focusIndex + delta
        }
        if (next < 0 || next >= nodes.size) {
            if (loopNavigation) {
                next = if (next < 0) nodes.size - 1 else 0
            } else {
                next = next.coerceIn(0, nodes.size - 1)
            }
        }
        focusIndex = next
        val node = nodes[next]
        try {
            node.performAction(AccessibilityNodeInfo.ACTION_ACCESSIBILITY_FOCUS)
        } catch (_: Exception) {
        }
        playFeedbackSound(if (delta > 0) "next" else "prev")
        vibrateForEvent("move")
    }

    /**
     * Bacakan terjemahan teks satu elemen (mode Terjemahan dan
     * jenis tampilan Terjemahan). Hanya memakai model yang SUDAH
     * diunduh — tidak mengunduh diam-diam saat membaca. Bila model
     * belum diunduh, bacakan teks aslinya dan beri tahu sekali saja.
     */
    private fun speakNodeTranslated(text: String) {
        val from = languageTag.split("-", "_").firstOrNull().orEmpty()
        val to = secondaryLanguageTag.split("-", "_").firstOrNull()
            .orEmpty()
        if (from.isBlank() || to.isBlank() || from == to) {
            speak(text, interrupt = true)
            return
        }
        PlaTranslator.translateIfReady(this, text, from, to) { translated ->
            if (translated.isNullOrBlank()) {
                if (!translationMissingAnnounced) {
                    translationMissingAnnounced = true
                    speak(
                        "Model terjemahan belum diunduh. Buka Unduh " +
                            "fitur tambahan untuk mengunduhnya.",
                        interrupt = true,
                    )
                }
                speak(text, interrupt = true)
            } else {
                speak(translated, interrupt = true)
            }
        }
    }

    // ------------------------------------------------------------------
    // Baca seluruh layar, jam, dan baterai
    // ------------------------------------------------------------------

    fun readWholeScreen() {
        val allNodes = synchronized(nodeLock) { nodeList.toList() }
        if (allNodes.isEmpty()) {
            rebuildNodesAsync()
            speak("Layar masih dibaca, coba lagi sebentar lagi.", interrupt = true)
            return
        }
        // ArahBaca (#89) + BacaDariFokus (#82): mulai dari fokus,
        // arah mundur membaca dari fokus ke awal.
        val mundur3 = Features3.readDir(features3) == "mundur"
        var nodes = allNodes
        if (Features3.readFromFocus(features3) &&
            focusIndex in allNodes.indices
        ) {
            nodes = if (mundur3) {
                allNodes.take(focusIndex + 1).reversed()
            } else {
                allNodes.drop(focusIndex)
            }
        } else if (mundur3) {
            nodes = allNodes.reversed()
        }
        // ModeTabel (#71) + TabelKepala (#72): bila elemen punya
        // info baris/kolom, baca sebagai tabel.
        val tableText3 = buildTableText3(nodes)
        if (tableText3 != null) {
            speakChunked3(tableText3)
            return
        }
        // ModeArtikel (#70): hanya elemen teks panjang + judul.
        if (Features3.articleMode(features3)) {
            val article = nodes.filter { node ->
                val t = node.text?.toString()
                    ?: node.contentDescription?.toString().orEmpty()
                t.length >= 40 || kindOf3(node) == "judul"
            }
            if (article.isNotEmpty()) {
                nodes = article
            }
        }
        val filtered3 = nodes.filter { node ->
            val cls = node.className?.toString().orEmpty()
            val kind = ElementKinds.classify(
                cls,
                try {
                    Build.VERSION.SDK_INT >= 28 && node.isHeading
                } catch (_: Exception) {
                    false
                },
            )
            when {
                kind == ElementKinds.HEADING ->
                    Menu200.on(menu200, "m200_r_heading")
                kind == ElementKinds.LINK ->
                    Menu200.on(menu200, "m200_r_link")
                kind == ElementKinds.BUTTON ->
                    Menu200.on(menu200, "m200_r_button")
                kind == ElementKinds.LIST ->
                    Menu200.on(menu200, "m200_r_list")
                kind == ElementKinds.CONTROL ->
                    Menu200.on(menu200, "m200_r_control")
                cls.contains("ImageView") || cls.contains("ImageButton") ->
                    Menu200.on(menu200, "m200_r_image")
                cls.contains("Switch") ->
                    Menu200.on(menu200, "m200_r_switch")
                cls.contains("Tab") ->
                    Menu200.on(menu200, "m200_r_tab")
                cls.contains("ProgressBar") || cls.contains("SeekBar") ->
                    Menu200.on(menu200, "m200_r_bar")
                cls.contains("TextView") || cls.contains("EditText") ->
                    Menu200.on(menu200, "m200_r_text")
                else -> true
            }
        }
        // Pemetaan ke teks dengan BerhentiTautan (#83) dan
        // RingkasDaftar/JumlahDaftar (#84/#85).
        val parts3 = mutableListOf<String>()
        var listRun3 = 0
        var listSkipped3 = 0
        for (node in filtered3) {
            val t = nodeText(node) ?: continue
            if (isListItemNode(node)) {
                listRun3++
                if (Features3.listCompact(features3) &&
                    listRun3 > Features3.listMax(features3)
                ) {
                    listSkipped3++
                    continue
                }
            } else {
                listRun3 = 0
            }
            parts3.add(t)
            if (Features3.stopAtLink(features3) &&
                kindOf3(node) == "tautan"
            ) {
                break
            }
        }
        if (listSkipped3 > 0) {
            parts3.add("dan $listSkipped3 item daftar lainnya")
        }
        val text = parts3.joinToString(". ").trim()
        if (text.isBlank()) {
            speak("Tidak ada teks di layar ini.", interrupt = true)
            return
        }
        speakChunked3(text)
    }

    /** Ucapkan teks panjang per potongan pendek (Ronde 4):
     * SpeechChunks membatasi 300 karakter pada batas kalimat,
     * supaya ucapan berikutnya/stop dapat memotong di tengah
     * tanpa menunggu potongan panjang selesai. */
    private fun speakChunked3(text: String) {
        // Audit Ronde 4: speakingLongText dulu tidak pernah
        // disetel true sehingga jeda bacaan panjang (togglePause
        // dan tombol volume saat teks panjang) tidak pernah aktif.
        speakingLongText = true
        longTextPaused = false
        var first = true
        SpeechChunks.split(text).forEach { part ->
            if (!first && speechPauseMs > 0) {
                try {
                    tts?.playSilentUtterance(
                        speechPauseMs.toLong(),
                        TextToSpeech.QUEUE_ADD,
                        "pla-pause-read",
                    )
                } catch (_: Exception) {
                }
            }
            speak(part, interrupt = first)
            first = false
        }
    }

    /** Susun teks tabel dari info baris/kolom elemen (#71/#72).
     * Null bila layar ini bukan tabel. */
    private fun buildTableText3(
        nodes: List<AccessibilityNodeInfo>,
    ): String? {
        val mode = Features3.tableMode(features3)
        data class Cell3(val row: Int, val col: Int, val text: String)
        val cells = mutableListOf<Cell3>()
        for (node in nodes) {
            val info = try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.KITKAT) {
                    node.collectionItemInfo
                } else {
                    null
                }
            } catch (_: Exception) {
                null
            } ?: continue
            val t = nodeText(node) ?: continue
            cells.add(Cell3(info.rowIndex, info.columnIndex, t))
        }
        if (cells.size < 2) return null
        val headerRow = cells.minOf { it.row }
        val headers = cells.filter { it.row == headerRow }
            .sortedBy { it.col }
        val useHeader = Features3.tableHeader(features3)
        fun cellSpeech(c: Cell3): String {
            if (!useHeader || c.row == headerRow) return c.text
            val h = headers.firstOrNull { it.col == c.col }?.text
                .orEmpty()
            return Features3.tableCellSpeech(h, c.text)
        }
        return when (mode) {
            "kolom" -> cells.groupBy { it.col }.toSortedMap()
                .map { (col, group) ->
                    "Kolom ${col + 1}: " + group.sortedBy { it.row }
                        .joinToString(", ") { cellSpeech(it) }
                }.joinToString(". ")
            "sel" -> cells.sortedWith(
                compareBy({ it.row }, { it.col }),
            ).joinToString(". ") { cellSpeech(it) }
            else -> cells.groupBy { it.row }.toSortedMap()
                .map { (row, group) ->
                    "Baris ${row + 1}: " + group.sortedBy { it.col }
                        .joinToString(", ") { cellSpeech(it) }
                }.joinToString(". ")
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

    private fun lmenuRaw(kind: String): String? {
        return getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getString(MenuL.prefKey(kind), null)
    }

    private fun openGlobalMenu() {
        val items = MenuL.buildLabels("global", lmenuRaw("global")) +
            listOf("Tutup menu")
        openMenu(MenuKind.GLOBAL, items, "Menu global")
    }

    private fun openActionMenu() {
        val node = synchronized(nodeLock) {
            nodeList.getOrNull(focusIndex)
        }
        if (node == null) {
            speak("Belum ada elemen yang difokus.", interrupt = true)
            return
        }
        var items = MenuL.buildLabels("action", lmenuRaw("action"))
        // Audit Ronde 4: showUnavailableActions dulu dimuat tetapi
        // tidak pernah dipakai. Bila mati, tindakan yang tidak
        // tersedia untuk elemen fokus disembunyikan dari menu aksi.
        if (!showUnavailableActions) {
            val nodeTextNow = node.text?.toString().orEmpty()
            items = items.filter { label ->
                when (label) {
                    "Aktifkan" -> node.isClickable || node.isCheckable
                    "Salin teks elemen" -> nodeTextNow.isNotBlank()
                    "Potong" -> node.isEditable
                    else -> true
                }
            }
        }
        if (expandedFunctions) {
            items = items + listOf("Salin layar", "Baca jam dan baterai")
                .filter { !items.contains(it) }
        }
        openMenu(
            MenuKind.ACTION,
            items + listOf("Tutup menu"),
            "Menu aksi",
        )
    }

    private fun openExtraMenu() {
        val items = MenuL.buildLabels("extra", lmenuRaw("extra")) +
            listOf("Tutup menu")
        openMenu(MenuKind.EXTRA, items, "Menu tambahan")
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
        // Fungsi gestur umum dari konfigurasi menu L (semua jenis menu):
        // jalankan langsung lewat pemetaan fungsi gestur.
        val lmenuId = MenuL.idForLabel(choice)
        if (kind != MenuKind.CLIPBOARD && lmenuId != null &&
            lmenuId in listOf(
                "rate_up", "rate_down", "volume_up", "volume_down",
                "pause_resume", "notifications", "dictate", "recents",
                "go_top", "go_bottom", "scroll_down", "scroll_up",
                "spell_word", "bookmark_set", "bookmark_resume",
                "find_screen", "repeat_notif", "history_search",
                "cycle_control_prev", "cycle_control_next",
            )
        ) {
            runGestureFunction(lmenuId)
            return
        }
        if (lmenuId == "ocr" && kind != MenuKind.CLIPBOARD) {
            launchOcr()
            return
        }
        if (lmenuId == "translate" && kind != MenuKind.CLIPBOARD) {
            if (currentText.isNotBlank()) {
                playFeedbackSound("translate")
                speakNodeTranslated(currentText)
            } else {
                speak("Tidak ada teks fokus.", interrupt = true)
            }
            return
        }
        if (lmenuId == "start_reading" && kind != MenuKind.CLIPBOARD) {
            setReading(true)
            return
        }
        when (kind) {
            MenuKind.GLOBAL -> when (choice) {
                "Pengaturan suara", "Pengaturan aplikasi" -> openApp()
                "Baca seluruh layar" -> readWholeScreen()
                "Baca jam dan baterai" -> readClockAndBattery()
                "Gulir ke bawah" -> scrollScreen(forward = true)
                "Gulir ke atas" -> scrollScreen(forward = false)
                "Kembali" -> {
                    playFeedbackSound("back")
                    doGlobalAction("back")
                }
                "Beranda" -> doGlobalAction("home")
                "Berhenti membaca" -> setReading(false)
                else -> speak("Menu ditutup.", interrupt = true)
            }
            MenuKind.ACTION -> when (choice) {
                "Aktifkan" -> activateFocused()
                "Salin teks elemen" -> copyFocusedText()
                "Salin layar" -> copyScreenText()
                "Baca jam dan baterai" -> readClockAndBattery()
                "Potong" -> {
                    val node = synchronized(nodeLock) {
                        nodeList.getOrNull(focusIndex)
                    }
                    val done = try {
                        node?.performAction(
                            AccessibilityNodeInfo.ACTION_CUT,
                        ) ?: false
                    } catch (_: Exception) {
                        false
                    }
                    speak(
                        if (done) "Dipotong." else "Tidak bisa memotong.",
                        interrupt = true,
                    )
                }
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
                    currentNavType = NAV_CHARACTER
                    granularity = 0
                    unitIndex = -1
                    getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                        .edit()
                        .putInt("granularity", 0)
                        .putInt("active_nav_type", NAV_CHARACTER)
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
            MenuKind.CLIPBOARD -> {
                val snapIndex = menuClipSnapshot.indexOfFirst {
                    it.replace("\n", " ").take(40) == choice
                }
                when {
                    snapIndex >= 0 -> {
                        val entry = menuClipSnapshot[snapIndex]
                        clipHistory = ClipboardHistory.moveToTop(
                            clipHistory, snapIndex,
                        )
                        persistClipHistory()
                        if (copyTextToClipboard(entry)) {
                            speak("Disalin ulang.", interrupt = true)
                        } else {
                            speak("Gagal menyalin.", interrupt = true)
                        }
                    }
                    choice == "Tempel" -> pasteClipboardText()
                    choice == "Hapus salinan teratas" -> {
                        clipHistory = ClipboardHistory.removeAt(
                            clipHistory, 0,
                        )
                        persistClipHistory()
                        speak("Salinan teratas dihapus.", interrupt = true)
                    }
                    choice == "Hapus semua salinan" -> {
                        clipHistory = emptyList()
                        persistClipHistory()
                        speak("Semua salinan dihapus.", interrupt = true)
                    }
                    choice == "Salin layar" -> copyScreenText()
                    choice == "Salin teks elemen" -> copyFocusedText()
                    choice == "Eja ucapan terakhir" -> {
                        if (lastSpokenText.isBlank()) {
                            speak(
                                "Belum ada ucapan terakhir.",
                                interrupt = true,
                            )
                        } else {
                            speak(
                                lastSpokenText.map { it.toString() }
                                    .joinToString(" "),
                                interrupt = true,
                            )
                        }
                    }
                    choice == "Ulangi ucapan terakhir" -> {
                        if (lastSpokenText.isBlank()) {
                            speak(
                                "Belum ada ucapan terakhir.",
                                interrupt = true,
                            )
                        } else {
                            speak(lastSpokenText, interrupt = true)
                        }
                    }
                    choice == "Baca teks elemen" -> {
                        val node = synchronized(nodeLock) {
                            nodeList.getOrNull(focusIndex)
                        }
                        val text = node?.text?.toString().orEmpty()
                        if (text.isBlank()) {
                            speak(
                                "Elemen ini tidak punya teks.",
                                interrupt = true,
                            )
                        } else {
                            speak(text, interrupt = true)
                        }
                    }
                    else -> speak("Menu ditutup.", interrupt = true)
                }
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
        if (copyTextToClipboard(text)) {
            playFeedbackSound("copy")
            speak("Teks disalin.", interrupt = true)
        } else {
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

    /** Jalankan aksi global sistem lewat GlobalActionMap
     * (Ronde 5, cacat 4): satu jalur untuk gestur, menu, panel,
     * dan perintah suara, supaya pemetaan fungsi -> konstanta
     * resmi bisa diuji (Round5ServiceTest). */
    fun doGlobalAction(function: String): Boolean {
        val action = GlobalActionMap.actionFor(function) ?: return false
        return try {
            performGlobalAction(action)
        } catch (_: Exception) {
            false
        }
    }

    override fun onGesture(gestureId: Int): Boolean {
        if (!readingEnabled) {
            return false
        }
        // Gerbang kunci gestur (#100/#101): saat terkunci semua
        // gestur masuk ke jalur kode buka kunci.
        if (gestureGate3(gestureId)) {
            return true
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
        // Ketuk dan tahan membuka menu tindakan, bila pengaturannya
        // dihidupkan.
        if (gestureId == GESTURE_TAP_AND_HOLD_ID) {
            if (longPressActionMenu) {
                openActionMenu()
                return true
            }
            return false
        }
        // Gerakan multi-bagian (dua arah) dimatikan: gerakan dua arah
        // tidak menjalankan apa pun.
        if (!multipartGestures && isMultipartGesture(gestureId)) {
            return false
        }
        // Kirim gerakan lewat tema: tema kustom bila sudah disimpan,
        // kalau tidak pemetaan bawaan (sama seperti editor di aplikasi).
        val mapping = if (gestureTheme.isNotEmpty()) {
            gestureTheme
        } else {
            defaultGestureTheme
        }
        val key = gestureKeyForId(gestureId) ?: return false
        val override200 = Menu200.gestureFor(menu200, key)
        if (override200.isNotEmpty()) {
            return runGestureFunction(override200)
        }
        val function = mapping[key] ?: return false
        return runGestureFunction(function)
    }

    /**
     * Kode gerakan ketuk-dan-tahan. Konstanta
     * AccessibilityService.GESTURE_TAP_AND_HOLD baru ada di API 35
     * (Android 15), sedangkan compileSdk proyek ini 34 — jadi nilainya
     * ditulis langsung (20, sesuai urutan konstanta di AOSP). Di HP
     * dengan Android di bawah 15, gerakan ini tidak pernah dikirim
     * sistem, jadi cabang ini tidak pernah jalan di HP lama.
     */
    private val GESTURE_TAP_AND_HOLD_ID = 20

    /** Apakah gerakan ini gerakan dua arah (multi-bagian). */
    private fun isMultipartGesture(gestureId: Int): Boolean {
        return gestureId in setOf(
            GESTURE_SWIPE_LEFT_AND_RIGHT,
            GESTURE_SWIPE_RIGHT_AND_LEFT,
            GESTURE_SWIPE_UP_AND_DOWN,
            GESTURE_SWIPE_DOWN_AND_UP,
            GESTURE_SWIPE_LEFT_AND_UP,
            GESTURE_SWIPE_LEFT_AND_DOWN,
            GESTURE_SWIPE_RIGHT_AND_UP,
            GESTURE_SWIPE_RIGHT_AND_DOWN,
            GESTURE_SWIPE_UP_AND_LEFT,
            GESTURE_SWIPE_UP_AND_RIGHT,
            GESTURE_SWIPE_DOWN_AND_LEFT,
            GESTURE_SWIPE_DOWN_AND_RIGHT,
        )
    }

    /** Kode gerakan sistem menjadi kunci gerakan di tema kustom. */
    private fun gestureKeyForId(gestureId: Int): String? {
        return when (gestureId) {
            GESTURE_SWIPE_UP -> "swipe_up"
            GESTURE_SWIPE_DOWN -> "swipe_down"
            GESTURE_SWIPE_LEFT -> "swipe_left"
            GESTURE_SWIPE_RIGHT -> "swipe_right"
            GESTURE_DOUBLE_TAP -> "double_tap"
            GESTURE_SWIPE_LEFT_AND_RIGHT -> "swipe_left_right"
            GESTURE_SWIPE_RIGHT_AND_LEFT -> "swipe_right_left"
            GESTURE_SWIPE_UP_AND_DOWN -> "swipe_up_down"
            GESTURE_SWIPE_DOWN_AND_UP -> "swipe_down_up"
            GESTURE_SWIPE_LEFT_AND_UP -> "swipe_left_up"
            GESTURE_SWIPE_LEFT_AND_DOWN -> "swipe_left_down"
            GESTURE_SWIPE_RIGHT_AND_UP -> "swipe_right_up"
            GESTURE_SWIPE_RIGHT_AND_DOWN -> "swipe_right_down"
            GESTURE_SWIPE_UP_AND_LEFT -> "swipe_up_left"
            GESTURE_SWIPE_UP_AND_RIGHT -> "swipe_up_right"
            GESTURE_SWIPE_DOWN_AND_LEFT -> "swipe_down_left"
            GESTURE_SWIPE_DOWN_AND_RIGHT -> "swipe_down_right"
            else -> null
        }
    }

    /**
     * Pemetaan gerakan bawaan, sama dengan pemetaan bawaan di editor
     * tema gerakan di aplikasi (lib/models/gesture_theme.dart).
     */
    /**
     * Skema gerakan BAWAN ala CSR (Jieshuo), dari Bab 3 panduan
     * pengguna Commentary Screen Reader (Groups.io):
     * - Usap atas/bawah = jenis navigasi sebelumnya/berikutnya.
     * - Usap kanan/kiri = item berikutnya/sebelumnya (menurut
     *   jenis navigasi yang sedang aktif).
     * - Usap dua arah (kanan-lalu-kiri / kiri-lalu-kanan) = gulir.
     * - Usap bentuk L = menu: bawah-lalu-kanan = menu utama,
     *   atas-lalu-kanan = menu aksi, kanan-lalu-bawah = notifikasi,
     *   kiri-lalu-bawah = baca obrolan, bawah-lalu-kiri = menu
     *   papan klip, atas-lalu-kiri = dikte suara.
     * "Balik gerakan" menukar sumbu atas-bawah dengan kiri-kanan.
     */
    private val defaultGestureTheme = GestureMap.defaultTheme

    /** Jalankan satu fungsi gerakan dari tema kustom atau bawaan. */
    private fun runGestureFunction(function: String): Boolean {
        when (function) {
            // Skema CSR bawaan: atas/bawah = ganti jenis navigasi,
            // kiri/kanan = pindah menurut jenis itu. "Balik gerakan"
            // menukar kedua sumbu itu.
            // Ronde 4: item (kiri/kanan) SELALU elemen; nav
            // (atas/bawah) menerapkan kontrol baca aktif. "Balik
            // gerakan" menukar sumbu, bukan makna: sumbu yang
            // berperan horizontal tetap elemen, yang vertikal
            // tetap kontrol. Siklus kontrol adalah fungsi sendiri
            // (cycle_control_prev/next), juga ada di menu L.
            "nav_prev" -> {
                if (invertGestures) {
                    moveHorizontalElement(-1)
                } else {
                    moveVerticalByControl(-1)
                }
            }
            "nav_next" -> {
                if (invertGestures) {
                    moveHorizontalElement(1)
                } else {
                    moveVerticalByControl(1)
                }
            }
            "item_prev" -> {
                if (invertGestures) {
                    moveVerticalByControl(-1)
                } else {
                    moveHorizontalElement(-1)
                }
            }
            "item_next" -> {
                if (invertGestures) {
                    moveVerticalByControl(1)
                } else {
                    moveHorizontalElement(1)
                }
            }
            "cycle_control_prev" -> cycleNavType(-1)
            "cycle_control_next" -> cycleNavType(1)
            "scroll_down" -> scrollScreen(forward = true)
            "scroll_up" -> scrollScreen(forward = false)
            "click" -> activateFocused()
            "clear" -> clearAll()
            "main_menu" -> openGlobalMenu()
            "clipboard_menu" -> openClipboardMenu()
            "notifications" -> {
                playFeedbackSound("back")
                doGlobalAction("notifications")
            }
            "dictate" -> startDictation()
            "read_chat" -> toggleReadChat()
            "read_screen" -> readWholeScreen()
            "extra_menu" -> openExtraMenu()
            "action_menu" -> openActionMenu()
            "copy_text" -> copyFocusedText()
            "copy_screen" -> copyScreenText()
            "rate_up" -> adjustRate(0.1f)
            "rate_down" -> adjustRate(-0.1f)
            "volume_up" -> adjustVolume(0.1f)
            "volume_down" -> adjustVolume(-0.1f)
            "pause_resume" -> togglePause()
            "go_home" -> {
                playFeedbackSound("back")
                doGlobalAction("home")
            }
            "go_recents" -> {
                playFeedbackSound("back")
                doGlobalAction("recents")
            }
            "go_top" -> {
                val nodes = synchronized(nodeLock) { nodeList.toList() }
                if (nodes.isNotEmpty()) {
                    focusIndex = 0
                    speakNode(nodes[0], interrupt = true)
                }
            }
            "go_bottom" -> {
                val nodes = synchronized(nodeLock) { nodeList.toList() }
                if (nodes.isNotEmpty()) {
                    focusIndex = nodes.size - 1
                    speakNode(nodes[focusIndex], interrupt = true)
                }
            }
            // Fungsi ronde 3B (bisa ditetapkan ke gestur lewat tema
            // gestur dan ke menu L): eja, posisi, cari, notif, riwayat.
            "spell_word" -> spellFocused3()
            "bookmark_set" -> saveBookmark3(announce = true)
            "bookmark_resume" -> restoreBookmark3(announce = true)
            "find_screen" -> findOnScreen3()
            "repeat_notif" -> repeatLastNotif3()
            "history_search" -> searchHistory3()
            "none" -> Unit
            else -> return false
        }
        return true
    }

    /** Bersihkan: hentikan ucapan, tutup menu, kembalikan fokus. */
    private fun clearAll() {
        speakingLongText = false
        longTextPaused = false
        tts?.stop()
        closeMenu(silent = true)
        focusIndex = -1
        unitIndex = -1
        currentText = ""
        playFeedbackSound("back")
        speak("Dibersihkan.", interrupt = true)
    }

    /** Buka menu papan klip. */
    private fun openClipboardMenu() {
        // Segarkan riwayat dari penyimpanan (bisa diubah dari aplikasi).
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        clipHistory = ClipboardHistory.decode(
            prefs.getString(ClipboardHistory.PREF_KEY, "") ?: "",
        )
        menuClipSnapshot = clipHistory
        val items = mutableListOf<String>()
        for (entry in clipHistory) {
            items.add(entry.replace("\n", " ").take(40))
        }
        val clipGates = mapOf(
            "Tempel" to "m200_c_paste",
            "Hapus semua salinan" to "m200_c_clearclip",
            "Salin layar" to "m200_c_copyscreen",
            "Baca teks elemen" to "m200_c_speaklast",
            "Potong" to "m200_c_cut",
        )
        items.addAll(
            MenuL.buildLabels("clipboard", lmenuRaw("clipboard"))
                .filter { label ->
                    val gate = clipGates[label]
                    gate == null || Menu200.on(menu200, gate)
                },
        )
        // Tindakan papan klip tambahan (audit Ronde 4): gerbang
        // m200_c_copy / m200_c_spelllast / m200_c_repeatlast dulu
        // tidak pernah dibaca — tindakannya tidak pernah muncul.
        if (Menu200.on(menu200, "m200_c_copy")) {
            items.add("Salin teks elemen")
        }
        if (Menu200.on(menu200, "m200_c_spelllast")) {
            items.add("Eja ucapan terakhir")
        }
        if (Menu200.on(menu200, "m200_c_repeatlast")) {
            items.add("Ulangi ucapan terakhir")
        }
        items.add("Tutup menu")
        openMenu(MenuKind.CLIPBOARD, items, "Menu papan klip")
    }

    private fun persistClipHistory() {
        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(
                ClipboardHistory.PREF_KEY,
                ClipboardHistory.encode(clipHistory),
            )
            .apply()
    }

    /** Tempel isi papan klip ke kolom teks yang sedang difokus. */
    private fun pasteClipboardText() {
        val clipboard =
            getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        val text = try {
            clipboard.primaryClip?.getItemAt(0)?.coerceToText(this)
                ?.toString().orEmpty()
        } catch (_: Exception) {
            ""
        }
        if (text.isBlank()) {
            speak("Papan klip kosong.", interrupt = true)
            return
        }
        val node = synchronized(nodeLock) {
            nodeList.getOrNull(focusIndex)
        }
        if (node == null || !node.isEditable) {
            speak(
                "Tidak ada kolom teks yang difokus untuk ditempel.",
                interrupt = true,
            )
            return
        }
        val pasted = try {
            node.performAction(AccessibilityNodeInfo.ACTION_PASTE)
        } catch (_: Exception) {
            false
        }
        if (pasted) {
            playFeedbackSound("paste")
            speak("Ditempel.", interrupt = true)
        } else {
            speak(
                "Tidak bisa menempel di kolom ini.",
                interrupt = true,
            )
        }
    }

    /** Hidupkan/matikan baca pesan obrolan otomatis. */
    private fun toggleReadChat() {
        autoReadChat = !autoReadChat
        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putBoolean("auto_read_chat", autoReadChat)
            .apply()
        speak(
            if (autoReadChat) {
                "Membaca pesan obrolan otomatis dihidupkan."
            } else {
                "Membaca pesan obrolan otomatis dimatikan."
            },
            interrupt = true,
        )
    }

    /** Dikte suara: kenali ucapan lewat pengenalan suara Android. */
    private fun startDictation() {
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            speak(
                "Izin mikrofon belum diberikan. Berikan izin mikrofon "
                    + "di Pengaturan aplikasi, lalu coba lagi.",
                interrupt = true,
            )
            return
        }
        if (!SpeechRecognizer.isRecognitionAvailable(this)) {
            speak(
                "Pengenalan suara tidak tersedia di HP ini.",
                interrupt = true,
            )
            return
        }
        try {
            speechRecognizer?.destroy()
        } catch (_: Exception) {
        }
        val recognizer = SpeechRecognizer.createSpeechRecognizer(this)
        speechRecognizer = recognizer
        recognizer.setRecognitionListener(object : RecognitionListener {
            override fun onReadyForSpeech(params: Bundle?) {
                playFeedbackSound("select")
            }

            override fun onBeginningOfSpeech() = Unit
            override fun onBufferReceived(buffer: ByteArray?) = Unit
            override fun onEndOfSpeech() = Unit
            override fun onEvent(eventType: Int, params: Bundle?) = Unit
            override fun onPartialResults(partialResults: Bundle?) = Unit
            override fun onRmsChanged(rmsdB: Float) = Unit

            override fun onResults(results: Bundle?) {
                val heard = results
                    ?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                    ?.firstOrNull().orEmpty()
                if (heard.isBlank()) {
                    speak("Tidak ada suara yang dikenali.", interrupt = true)
                } else {
                    speak("Kamu berkata: $heard", interrupt = true)
                }
            }

            override fun onError(error: Int) {
                speak("Dikte gagal. Coba lagi.", interrupt = true)
            }
        })
        try {
            val intent = Intent(
                RecognizerIntent.ACTION_RECOGNIZE_SPEECH,
            ).apply {
                putExtra(
                    RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                    RecognizerIntent.LANGUAGE_MODEL_FREE_FORM,
                )
                putExtra(RecognizerIntent.EXTRA_LANGUAGE, "id-ID")
                putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
            }
            recognizer.startListening(intent)
            speak("Silakan bicara.", interrupt = true)
        } catch (_: Exception) {
            speak("Dikte gagal dimulai.", interrupt = true)
        }
    }

    // ------------------------------------------------------------------
    // Tombol fisik (volume, headset, panah) lewat KeyEvent
    // ------------------------------------------------------------------

    /**
     * Menangani tombol fisik.
     *
     * Volume: tekan-turun dicatat waktunya dan ditahan (true) supaya
     * sistem tidak langsung mengubah volume; keputusan diambil saat
     * tombol dilepas — tekan singkat menjalankan aksi singkat,
     * tekan lama menjalankan aksi lama. Tombol panah keyboard
     * fisik/Bluetooth memindahkan fokus. Tombol headset: tekan
     * singkat = item berikutnya, tekan lama = baca layar.
     */
    override fun onKeyEvent(event: KeyEvent): Boolean {
        val keyCode = event.keyCode
        // Saat penelusuran ditangguhkan lewat kedua tombol volume,
        // tombol volume tetap diterima supaya bisa melanjutkan lagi.
        if (!readingEnabled &&
            keyCode != KeyEvent.KEYCODE_VOLUME_UP &&
            keyCode != KeyEvent.KEYCODE_VOLUME_DOWN
        ) {
            return false
        }
        val now = SystemClock.uptimeMillis()
        val longPressMs = 500L
        when (keyCode) {
            KeyEvent.KEYCODE_VOLUME_UP,
            KeyEvent.KEYCODE_VOLUME_DOWN -> {
                if (!volumeShortcut) {
                    return false
                }
                val isUp = keyCode == KeyEvent.KEYCODE_VOLUME_UP
                if (event.action == KeyEvent.ACTION_DOWN) {
                    if (event.repeatCount > 0) {
                        return true
                    }
                    if (isUp) {
                        volumeUpDownMs = now
                    } else {
                        volumeDownDownMs = now
                    }
                    // Kedua tombol volume ditekan bersamaan:
                    // tangguhkan/lanjutkan penelusuran dengan sentuhan.
                    // Tekan bersamaan sekali menangguhkan, tekan
                    // bersamaan lagi melanjutkan.
                    if (volumeBothPause &&
                        volumeUpDownMs > 0 &&
                        volumeDownDownMs > 0 &&
                        kotlin.math.abs(volumeUpDownMs - volumeDownDownMs) < 300 &&
                        !volumeBothConsumed
                    ) {
                        volumeBothConsumed = true
                        suspendedByBoth = !suspendedByBoth
                        setReading(!suspendedByBoth)
                        speak(
                            if (suspendedByBoth) {
                                "Penelusuran dengan sentuhan ditangguhkan. " +
                                    "Tekan kedua tombol volume lagi " +
                                    "untuk melanjutkan."
                            } else {
                                "Penelusuran dengan sentuhan dilanjutkan."
                            },
                            interrupt = true,
                        )
                    }
                    return true
                }
                if (event.action == KeyEvent.ACTION_UP) {
                    // Lepasan dari pasangan tombol yang ditekan
                    // bersamaan ditelan diam-diam, tanpa aksi singkat.
                    if (volumeBothConsumed) {
                        if (isUp) {
                            volumeUpDownMs = 0
                        } else {
                            volumeDownDownMs = 0
                        }
                        if (volumeUpDownMs == 0L && volumeDownDownMs == 0L) {
                            volumeBothConsumed = false
                        }
                        return true
                    }
                    val downMs = if (isUp) volumeUpDownMs else volumeDownDownMs
                    val heldMs = now - downMs
                    val isLong = heldMs >= longPressMs
                    if (isUp) {
                        volumeUpDownMs = 0
                    } else {
                        volumeDownDownMs = 0
                    }
                    if (isLong) {
                        return handleVolumeLongPress(isUp)
                    }
                    return handleVolumeShortPress(isUp)
                }
                return false
            }
            KeyEvent.KEYCODE_DPAD_UP,
            KeyEvent.KEYCODE_DPAD_DOWN,
            KeyEvent.KEYCODE_DPAD_LEFT,
            KeyEvent.KEYCODE_DPAD_RIGHT,
            KeyEvent.KEYCODE_DPAD_CENTER -> {
                if (!arrowKeysToMove) {
                    return false
                }
                if (event.action != KeyEvent.ACTION_DOWN ||
                    event.repeatCount > 0
                ) {
                    return true
                }
                when (keyCode) {
                    KeyEvent.KEYCODE_DPAD_UP -> moveVerticalByControl(-1)
                    KeyEvent.KEYCODE_DPAD_DOWN -> moveVerticalByControl(1)
                    KeyEvent.KEYCODE_DPAD_LEFT -> moveHorizontalElement(-1)
                    KeyEvent.KEYCODE_DPAD_RIGHT -> moveHorizontalElement(1)
                    KeyEvent.KEYCODE_DPAD_CENTER -> activateFocused()
                }
                return true
            }
            KeyEvent.KEYCODE_HEADSETHOOK,
            KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE,
            KeyEvent.KEYCODE_MEDIA_NEXT -> {
                if (!headsetButton) {
                    return false
                }
                if (event.action == KeyEvent.ACTION_DOWN) {
                    if (event.repeatCount == 0) {
                        headsetDownMs = now
                    }
                    return true
                }
                if (event.action == KeyEvent.ACTION_UP) {
                    val heldMs = now - headsetDownMs
                    if (heldMs >= longPressMs) {
                        readWholeScreen()
                    } else {
                        moveHorizontalElement(1)
                    }
                    headsetDownMs = 0
                    return true
                }
                return false
            }
            else -> return false
        }
    }

    /** Tekan lama tombol volume. */
    private fun handleVolumeLongPress(isUp: Boolean): Boolean {
        val keyguard =
            getSystemService(Context.KEYGUARD_SERVICE) as? KeyguardManager
        if (isUp && keyguard?.isKeyguardLocked == true) {
            // Tekan lama volume atas saat layar terkunci: baca jam.
            readClockAndBattery()
            return true
        }
        if (isUp) {
            // Beralih lepas untuk mengaktifkan.
            liftToActivate = !liftToActivate
            getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putBoolean("lift_to_activate", liftToActivate)
                .apply()
            speak(
                if (liftToActivate) {
                    "Angkat jari untuk mengaktifkan dihidupkan."
                } else {
                    "Angkat jari untuk mengaktifkan dimatikan."
                },
                interrupt = true,
            )
        } else {
            // Tekan lama volume bawah: mulai/berhenti membaca.
            setReading(!readingEnabled)
            speak(
                if (readingEnabled) "Membaca dilanjutkan." else "Membaca dihentikan.",
                interrupt = true,
            )
        }
        return true
    }

    /** Tekan singkat tombol volume. */
    private fun handleVolumeShortPress(isUp: Boolean): Boolean {
        playFeedbackSound(if (isUp) "volup" else "voldown")
        // Saat membaca teks panjang, tombol volume mengikuti
        // pengaturan "Saat membaca teks panjang, tekan tombol volume".
        if (currentText.length > 200) {
            when (volumeDuringLongText) {
                0 -> {
                    // Jeda/lanjutkan bacaan.
                    if (longTextPaused) {
                        longTextPaused = false
                        speak(currentText, interrupt = true)
                    } else {
                        longTextPaused = true
                        tts?.stop()
                        speak("Bacaan dijeda.", interrupt = true)
                    }
                    return true
                }
                1 -> {
                    tts?.stop()
                    return true
                }
                else -> {
                    // Lanjut ke aksi singkat biasa di bawah.
                }
            }
        }
        val action = if (isUp) volumeUpShort else volumeDownShort
        return when (action) {
            1 -> {
                // Gunakan tombol volume untuk menggerakkan.
                moveFocus(if (isUp) -1 else 1)
                true
            }
            2 -> true
            else -> {
                // Tambah/kurangi volume, tampilkan panel bila diminta.
                val audioManager =
                    getSystemService(Context.AUDIO_SERVICE) as AudioManager
                val flags = if (showVolumePanel) {
                    AudioManager.FLAG_SHOW_UI
                } else {
                    0
                }
                audioManager.adjustStreamVolume(
                    AudioManager.STREAM_MUSIC,
                    if (isUp) {
                        AudioManager.ADJUST_RAISE
                    } else {
                        AudioManager.ADJUST_LOWER
                    },
                    flags,
                )
                true
            }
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
            // Ronde 3: satu perintah gulir menggerakkan sekian
            // baris (f3_scroll_lines) pada node yang sama.
            // CepatGulir (#74) + GulirHalus (#75): langkah gulir
            // diberi jeda scrollSpeedMs antar langkah (bertahap
            // lewat handler) bila gulir halus hidup atau jedanya
            // bukan bawaan; selain itu langsung seperti sebelumnya.
            val times3 = Features3.scrollLines(features3)
            val delay3 = Features3.scrollSpeedMs(features3)
            if (Features3.scrollSmooth(features3) && times3 > 1) {
                scrollSteps3(node, action, times3, delay3, forward)
                return
            }
            var scrolled = false
            for (i3 in 0 until times3) {
                val once3 = try {
                    node.performAction(action)
                } catch (_: Exception) {
                    false
                }
                if (once3) {
                    scrolled = true
                } else {
                    break
                }
            }
            if (scrolled) {
                rebuildNodesAsync()
                if (scrollAnnounce) {
                    speak(
                        if (forward) "Digulir ke bawah." else "Digulir ke atas.",
                        interrupt = true,
                    )
                } else {
                    playFeedbackSound(
                        if (forward) "scrolldown" else "scrollup",
                    )
                }
                return
            }
        }
        if (scrollAnnounce) {
            speak("Tidak ada yang bisa digulir.", interrupt = true)
        } else {
            playFeedbackSound("error")
        }
    }

    /** Gulir bertahap (#75): satu langkah tiap [delayMs] sampai
     * [steps] kali atau gulir gagal; pengumuman di akhir. */
    private fun scrollSteps3(
        node: AccessibilityNodeInfo,
        action: Int,
        steps: Int,
        delayMs: Int,
        forward: Boolean,
    ) {
        var done = 0
        fun step() {
            val ok = try {
                node.performAction(action)
            } catch (_: Exception) {
                false
            }
            if (ok) {
                done++
                if (done < steps) {
                    mainHandler.postDelayed({ step() }, delayMs.toLong())
                    return
                }
            }
            if (done > 0) {
                rebuildNodesAsync()
                if (scrollAnnounce) {
                    speak(
                        if (forward) {
                            "Digulir ke bawah."
                        } else {
                            "Digulir ke atas."
                        },
                        interrupt = true,
                    )
                } else {
                    playFeedbackSound(
                        if (forward) "scrolldown" else "scrollup",
                    )
                }
            } else if (scrollAnnounce) {
                speak("Tidak ada yang bisa digulir.", interrupt = true)
            } else {
                playFeedbackSound("error")
            }
        }
        step()
    }

    /** Salin semua teks layar ke papan klip. */
    private fun copyScreenText() {
        val nodes = synchronized(nodeLock) { nodeList.toList() }
        val text = nodes.mapNotNull { nodeText(it) }
            .joinToString(". ").trim()
        if (text.isBlank()) {
            speak("Tidak ada teks di layar ini.", interrupt = true)
            return
        }
        if (copyTextToClipboard(text)) {
            speak("Teks disalin.", interrupt = true)
        } else {
            speak("Teks gagal disalin.", interrupt = true)
        }
    }

    private fun adjustRate(delta: Float) {
        rate = (rate + delta).coerceIn(0.5f, 2.0f)
        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit().putFloat("rate", rate).apply()
        applyTtsSettings()
        speak("Kecepatan ${(rate * 100).toInt()} persen.", interrupt = true)
    }

    private fun adjustVolume(delta: Float) {
        volume = (volume + delta).coerceIn(0.1f, 1.0f)
        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit().putFloat("volume", volume).apply()
        speak("Volume ${(volume * 100).toInt()} persen.", interrupt = true)
    }

    /** Jeda/lanjut bacaan teks panjang. */
    private fun togglePause() {
        if (speakingLongText && !longTextPaused) {
            longTextPaused = true
            tts?.stop()
            speak("Bacaan dijeda.", interrupt = true)
        } else if (longTextPaused && currentText.isNotBlank()) {
            longTextPaused = false
            speak(currentText, interrupt = true)
        } else {
            tts?.stop()
        }
    }

    /** Salin teks ke papan klip. Mengembalikan true bila berhasil. */
    private fun copyTextToClipboard(text: String): Boolean {
        if (text.isBlank()) {
            return false
        }
        return try {
            val clipboard =
                getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
            clipboard.setPrimaryClip(ClipData.newPlainText("PLA", text))
            clipHistory = ClipboardHistory.add(clipHistory, text)
            persistClipHistory()
            true
        } catch (_: Exception) {
            false
        }
    }

    // ------------------------------------------------------------------
    // Menu layang (overlay aksesibilitas), asisten suara, OCR
    // ------------------------------------------------------------------

    fun setOverlayEnabled(enabled: Boolean) {
        if (enabled) {
            showOverlay()
        } else {
            hideOverlay()
        }
    }

    private fun showOverlay() {
        if (overlayView != null) {
            return
        }
        try {
            val wm = getSystemService(Context.WINDOW_SERVICE)
                as android.view.WindowManager
            val button = android.widget.Button(this).apply {
                text = "Menu"
                setOnClickListener { openGlobalMenu() }
            }
            val params = android.view.WindowManager.LayoutParams(
                android.view.WindowManager.LayoutParams.WRAP_CONTENT,
                android.view.WindowManager.LayoutParams.WRAP_CONTENT,
                android.view.WindowManager.LayoutParams
                    .TYPE_ACCESSIBILITY_OVERLAY,
                android.view.WindowManager.LayoutParams
                    .FLAG_NOT_FOCUSABLE,
                android.graphics.PixelFormat.TRANSLUCENT,
            ).apply {
                gravity = android.view.Gravity.END or
                    android.view.Gravity.CENTER_VERTICAL
            }
            wm.addView(button, params)
            overlayView = button
        } catch (_: Exception) {
        }
    }

    private fun hideOverlay() {
        try {
            val wm = getSystemService(Context.WINDOW_SERVICE)
                as android.view.WindowManager
            overlayView?.let { wm.removeView(it) }
        } catch (_: Exception) {
        }
        overlayView = null
    }

    /** Buka pemilih gambar OCR di MainActivity (hasilnya diucapkan). */
    fun launchOcr() {
        try {
            val intent = Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("pla_action", "ocr")
            }
            startActivity(intent)
        } catch (_: Exception) {
            speak("OCR belum bisa dibuka.", interrupt = true)
        }
    }

    /** Asisten suara: dengarkan satu perintah lalu jalankan. */
    fun startVoiceAssistant() {
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            speak(
                "Izin mikrofon belum diberikan.",
                interrupt = true,
            )
            return
        }
        if (!SpeechRecognizer.isRecognitionAvailable(this)) {
            speak(
                "Pengenalan suara tidak tersedia di HP ini.",
                interrupt = true,
            )
            return
        }
        try {
            speechRecognizer?.destroy()
        } catch (_: Exception) {
        }
        val recognizer = SpeechRecognizer.createSpeechRecognizer(this)
        speechRecognizer = recognizer
        recognizer.setRecognitionListener(object : RecognitionListener {
            override fun onReadyForSpeech(params: Bundle?) {
                playFeedbackSound("select")
            }
            override fun onBeginningOfSpeech() = Unit
            override fun onBufferReceived(buffer: ByteArray?) = Unit
            override fun onEndOfSpeech() = Unit
            override fun onEvent(eventType: Int, params: Bundle?) = Unit
            override fun onPartialResults(partialResults: Bundle?) = Unit
            override fun onRmsChanged(rmsdB: Float) = Unit
            override fun onResults(results: Bundle?) {
                val heard = results
                    ?.getStringArrayList(
                        SpeechRecognizer.RESULTS_RECOGNITION,
                    )
                    ?.firstOrNull().orEmpty()
                executeVoiceCommand(heard)
            }
            override fun onError(error: Int) {
                speak("Asisten suara gagal. Coba lagi.", interrupt = true)
            }
        })
        try {
            val intent = Intent(
                RecognizerIntent.ACTION_RECOGNIZE_SPEECH,
            ).apply {
                putExtra(
                    RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                    RecognizerIntent.LANGUAGE_MODEL_FREE_FORM,
                )
                putExtra(RecognizerIntent.EXTRA_LANGUAGE, "id-ID")
                putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
            }
            recognizer.startListening(intent)
            speak("Asisten suara mendengarkan.", interrupt = true)
        } catch (_: Exception) {
            speak("Asisten suara gagal dimulai.", interrupt = true)
        }
    }

    private fun executeVoiceCommand(raw: String) {
        val cmd = raw.lowercase(Locale("id", "ID")).trim()
        if (cmd.isBlank()) {
            speak("Tidak ada perintah yang dikenali.", interrupt = true)
            return
        }
        when {
            cmd.contains("baca layar") || cmd.contains("bacakan layar") ->
                readWholeScreen()
            cmd.contains("kembali") ->
                doGlobalAction("back")
            cmd.contains("beranda") ->
                doGlobalAction("home")
            cmd.contains("aplikasi terakhir") ->
                doGlobalAction("recents")
            cmd.contains("notifikasi") ->
                doGlobalAction("notifications")
            cmd.contains("jam") || cmd.contains("baterai") ->
                readClockAndBattery()
            cmd.contains("gulir ke bawah") -> scrollScreen(forward = true)
            cmd.contains("gulir ke atas") -> scrollScreen(forward = false)
            cmd.contains("salin") -> copyFocusedText()
            cmd.contains("berhenti") -> setReading(false)
            cmd.contains("menu") -> openGlobalMenu()
            else -> speak(
                "Perintah belum dikenal: $raw",
                interrupt = true,
            )
        }
    }
}
