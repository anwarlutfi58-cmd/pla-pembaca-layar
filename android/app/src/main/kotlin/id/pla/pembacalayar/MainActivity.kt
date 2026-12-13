package id.pla.pembacalayar

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/**
 * Activity utama Flutter.
 *
 * Selain menampilkan UI Flutter, activity ini melayani saluran
 * MethodChannel `pla_pembaca_layar`: meneruskan perintah Dart ke
 * [PlaScreenReaderService] dan menyimpan pengaturan ke
 * SharedPreferences `pla_pembaca_layar` supaya layanan bisa membacanya
 * kembali sesudah dimulai ulang sistem.
 */
class MainActivity : FlutterActivity() {
    private val channelName = "pla_pembaca_layar"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        handleActionIntent(intent)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "isServiceEnabled" -> {
                    result.success(
                        PlaScreenReaderService.isEnabled(this),
                    )
                }
                "openAccessibilitySettings" -> {
                    startActivity(
                        Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS),
                    )
                    result.success(null)
                }
                "isBatteryExemptionGranted" -> {
                    result.success(isBatteryExemptionGranted())
                }
                "requestBatteryExemption" -> {
                    requestBatteryExemption()
                    result.success(null)
                }
                "startReading" -> {
                    val ok = PlaScreenReaderService.isEnabled(this) &&
                        PlaScreenReaderService.setReading(true)
                    result.success(ok)
                }
                "stopReading" -> {
                    PlaScreenReaderService.setReading(false)
                    result.success(null)
                }
                "getStatus" -> {
                    result.success(
                        mapOf(
                            "serviceEnabled" to
                                PlaScreenReaderService.isEnabled(this),
                            "reading" to PlaScreenReaderService.isReading(),
                            "foregroundActive" to
                                PlaScreenReaderService.isRunning(),
                            "batteryExemption" to
                                isBatteryExemptionGranted(),
                            "rate" to prefs().getFloat("rate", 1.0f)
                                .toDouble(),
                            "pitch" to prefs().getFloat("pitch", 1.0f)
                                .toDouble(),
                            "language" to (
                                prefs().getString("language", "id-ID")
                                    ?: "id-ID"
                                ),
                        ),
                    )
                }
                "speak" -> {
                    val text = call.argument<String>("text").orEmpty()
                    PlaScreenReaderService.speakExternal(text)
                    result.success(null)
                }
                "stopSpeaking" -> {
                    PlaScreenReaderService.stopSpeakingExternal()
                    result.success(null)
                }
                "readCurrentScreen" -> {
                    PlaScreenReaderService.readCurrentScreenExternal()
                    result.success(null)
                }
                "readStatus" -> {
                    PlaScreenReaderService.readStatusExternal()
                    result.success(null)
                }
                "goBack" -> {
                    PlaScreenReaderService.goBackExternal()
                    result.success(null)
                }
                "goHome" -> {
                    PlaScreenReaderService.goHomeExternal()
                    result.success(null)
                }
                "setRate" -> {
                    val value = (call.argument<Double>("rate") ?: 1.0)
                        .toFloat()
                    saveFloat("rate", value)
                    result.success(null)
                }
                "setPitch" -> {
                    val value = (call.argument<Double>("pitch") ?: 1.0)
                        .toFloat()
                    saveFloat("pitch", value)
                    result.success(null)
                }
                "setVolume" -> {
                    val value = (call.argument<Double>("volume") ?: 1.0)
                        .toFloat()
                    saveFloat("volume", value)
                    result.success(null)
                }
                "setLanguage" -> {
                    val value = call.argument<String>("language") ?: "id-ID"
                    saveString("language", value)
                    result.success(null)
                }
                "setGranularity" -> {
                    val value = call.argument<Int>("granularity") ?: 1
                    saveInt("granularity", value)
                    result.success(null)
                }
                "setVerbosity" -> {
                    val value = call.argument<Int>("verbosity") ?: 1
                    saveInt("verbosity", value)
                    result.success(null)
                }
                "setEarcons" -> {
                    val value = call.argument<Boolean>("enabled") ?: true
                    saveBoolean("earcons", value)
                    result.success(null)
                }
                "setInvertGestures" -> {
                    val value = call.argument<Boolean>("enabled") ?: false
                    saveBoolean("invert_gestures", value)
                    result.success(null)
                }
                "setAutoReadNotifications" -> {
                    val value = call.argument<Boolean>("enabled") ?: true
                    saveBoolean("auto_read_notifications", value)
                    result.success(null)
                }
                "setNotificationVoice" -> {
                    val value = call.argument<Boolean>("enabled") ?: true
                    saveBoolean("notification_voice", value)
                    result.success(null)
                }
                "getTtsEngines" -> {
                    getTtsEngines(result)
                }
                "openTtsSettings" -> {
                    openTtsSettings()
                    result.success(null)
                }
                "setTtsEngine" -> {
                    val value = call.argument<String>("package") ?: ""
                    val label = call.argument<String>("label")
                    // SIMPAN DULU ke berkas preferensi layanan: nilai
                    // harus sampai ke layanan walau instance layanan
                    // sedang kosong (pendengar perubahan preferensi
                    // di layanan lalu memicu pembuatan ulang mesin).
                    // Sebelumnya nilai hanya diteruskan ke instance
                    // dan hilang bila layanan belum berjalan — UI
                    // tercentang, mesin aktual tidak berubah.
                    prefs().edit()
                        .putString("tts_engine", value)
                        .putString("tts_engine_label", label ?: "")
                        .apply()
                    PlaScreenReaderService.setTtsEngineExternal(value, label)
                    result.success(null)
                }
                "setNotificationTtsEngine" -> {
                    val value = call.argument<String>("package") ?: ""
                    val label = call.argument<String>("label")
                    // Simpan dulu ke preferensi layanan (sama seperti
                    // mesin utama), lalu teruskan ke instance.
                    prefs().edit()
                        .putString("notification_tts_engine", value)
                        .apply()
                    PlaScreenReaderService
                        .setNotificationTtsEngineExternal(value, label)
                    result.success(null)
                }
                "getActiveNotificationEngine" -> {
                    result.success(
                        PlaScreenReaderService
                            .getActiveNotificationEngineExternal(),
                    )
                }
                "getTtsEngineStatus" -> {
                    result.success(
                        PlaScreenReaderService.getTtsEngineStatusExternal(),
                    )
                }
                "getActiveTtsEngine" -> {
                    result.success(
                        PlaScreenReaderService.getActiveTtsEngineExternal(),
                    )
                }
                "testTtsEngine" -> {
                    val value = call.argument<String>("package") ?: ""
                    testTtsEngine(value, result)
                }
                "isLanguageAvailable" -> {
                    val value = call.argument<String>("language") ?: "id-ID"
                    checkLanguageAvailable(value, result)
                }
                "setSecondaryLanguage" -> {
                    val value = call.argument<String>("language") ?: "en-US"
                    saveString("secondary_language", value)
                    result.success(null)
                }
                "setSingleTtsEngine" -> {
                    val value = call.argument<Boolean>("enabled") ?: true
                    saveBoolean("single_tts_engine", value)
                    result.success(null)
                }
                "setDuckAudio" -> {
                    val value = call.argument<Boolean>("enabled") ?: false
                    saveBoolean("duck_audio", value)
                    result.success(null)
                }
                "setAccessibilityVolume" -> {
                    val value = call.argument<Boolean>("enabled") ?: false
                    saveBoolean("accessibility_volume", value)
                    result.success(null)
                }
                "setProximitySensor" -> {
                    val value = call.argument<Boolean>("enabled") ?: false
                    saveBoolean("proximity_sensor", value)
                    result.success(null)
                }
                "setTouchToStop" -> {
                    val value = call.argument<Boolean>("enabled") ?: false
                    saveBoolean("touch_to_stop", value)
                    result.success(null)
                }
                "setEmojiMode" -> {
                    val value = call.argument<Int>("mode") ?: 0
                    saveInt("emoji_mode", value)
                    result.success(null)
                }
                "setReadCustomLabels" -> {
                    val value = call.argument<Boolean>("enabled") ?: false
                    saveBoolean("read_custom_labels", value)
                    result.success(null)
                }
                "setReadListItems" -> {
                    val value = call.argument<Boolean>("enabled") ?: false
                    saveBoolean("read_list_items", value)
                    result.success(null)
                }
                "setReadHints" -> {
                    val value = call.argument<Boolean>("enabled") ?: true
                    saveInt("verbosity", if (value) 1 else 0)
                    result.success(null)
                }
                "testEarcon" -> {
                    PlaScreenReaderService.beepExternal()
                    result.success(null)
                }
                "previewCustomSound" -> {
                    val name = call.argument<String>("name") ?: ""
                    PlaScreenReaderService.previewCustomExternal(name)
                    result.success(null)
                }
                "getClipHistory" -> {
                    val raw = prefs().getString("clip_history", "") ?: ""
                    result.success(
                        id.pla.pembacalayar.ClipboardHistory.decode(raw),
                    )
                }
                "deleteClipItem" -> {
                    val idx = call.argument<Int>("index") ?: -1
                    val raw = prefs().getString("clip_history", "") ?: ""
                    val cur = id.pla.pembacalayar.ClipboardHistory
                        .decode(raw)
                    val next = id.pla.pembacalayar.ClipboardHistory
                        .removeAt(cur, idx)
                    prefs().edit().putString(
                        "clip_history",
                        id.pla.pembacalayar.ClipboardHistory.encode(next),
                    ).apply()
                    result.success(null)
                }
                "clearClipHistory" -> {
                    prefs().edit().putString("clip_history", "").apply()
                    result.success(null)
                }
                "copyClipItem" -> {
                    val idx = call.argument<Int>("index") ?: -1
                    val raw = prefs().getString("clip_history", "") ?: ""
                    val cur = id.pla.pembacalayar.ClipboardHistory
                        .decode(raw)
                    val text = cur.getOrNull(idx)
                    if (text != null) {
                        val cm = getSystemService(
                            Context.CLIPBOARD_SERVICE,
                        ) as android.content.ClipboardManager
                        cm.setPrimaryClip(
                            android.content.ClipData.newPlainText(
                                "PLA", text,
                            ),
                        )
                        val next = id.pla.pembacalayar.ClipboardHistory
                            .moveToTop(cur, idx)
                        prefs().edit().putString(
                            "clip_history",
                            id.pla.pembacalayar.ClipboardHistory
                                .encode(next),
                        ).apply()
                    }
                    result.success(text != null)
                }
                "clearCustomSounds" -> {
                    try {
                        val dir = java.io.File(filesDir, "custom_sounds")
                        dir.listFiles()?.forEach { it.delete() }
                    } catch (_: Exception) {
                    }
                    result.success(null)
                }
                "setOverlay" -> {
                    val value = call.argument<Boolean>("enabled") ?: false
                    saveBoolean("overlay_enabled", value)
                    PlaScreenReaderService.setOverlayExternal(value)
                    result.success(null)
                }
                "startVoiceAssistant" -> {
                    PlaScreenReaderService.startVoiceAssistantExternal()
                    result.success(null)
                }
                "ocrPickImage" -> {
                    ocrPickImage(result)
                }
                "aiTest" -> {
                    aiTest(call, result)
                }
                "scheduleTask" -> {
                    scheduleTask(call, result)
                }
                "listTasks" -> {
                    result.success(loadTasks())
                }
                "cancelTask" -> {
                    cancelTask(call.argument<Int>("id") ?: -1)
                    result.success(null)
                }
                "backupExport" -> {
                    backupExport(result)
                }
                "backupImport" -> {
                    backupImport(result)
                }
                "importSound" -> {
                    val ev = call.argument<String>("name") ?: ""
                    importSoundForEvent(ev, result)
                }
                "previewSound" -> {
                    val name = call.argument<String>("name") ?: ""
                    PlaScreenReaderService.previewSoundExternal(name)
                    result.success(null)
                }
                "testSound" -> {
                    val kind = call.argument<String>("kind") ?: "next"
                    PlaScreenReaderService.playSoundExternal(kind)
                    result.success(null)
                }
                "setSoundTheme" -> {
                    val value = call.argument<String>("theme") ?: "Gamelan"
                    saveString("sound_theme", value)
                    result.success(null)
                }
                "setSoundThemeVolume" -> {
                    val value = call.argument<Int>("volume") ?: 60
                    saveInt("sound_theme_volume", value)
                    result.success(null)
                }
                "setVibrationFeedback" -> {
                    val value = call.argument<Boolean>("enabled") ?: true
                    saveBoolean("vibration_feedback", value)
                    result.success(null)
                }
                "setVibrationIntensity" -> {
                    val value = call.argument<Int>("level") ?: 0
                    saveInt("vibration_intensity", value)
                    result.success(null)
                }
                "setPageNavType" -> {
                    val value = call.argument<Int>("type") ?: 0
                    saveInt("page_nav_type", value)
                    result.success(null)
                }
                "setPageNavTypes" -> {
                    val value = call.argument<String>("types") ?: "0,1,2,3"
                    saveString("page_nav_types", value)
                    PlaScreenReaderService.setPageNavTypesExternal(value)
                    result.success(null)
                }
                "setViewNavType" -> {
                    val value = call.argument<Int>("type") ?: 0
                    saveInt("view_nav_type", value)
                    result.success(null)
                }
                "setViewNavTypes" -> {
                    val value = call.argument<String>("types") ?: "0,1,2,3,4"
                    saveString("view_nav_types", value)
                    PlaScreenReaderService.setViewNavTypesExternal(value)
                    result.success(null)
                }
                "setKeepNavType" -> {
                    val value = call.argument<Boolean>("enabled") ?: false
                    saveBoolean("keep_nav_type", value)
                    result.success(null)
                }
                "setMultipartGestures" -> {
                    val value = call.argument<Boolean>("enabled") ?: true
                    saveBoolean("multipart_gestures", value)
                    result.success(null)
                }
                "setScrollAnnounce" -> {
                    val value = call.argument<Boolean>("enabled") ?: true
                    saveBoolean("scroll_announce", value)
                    result.success(null)
                }
                "setAutoReadChat" -> {
                    val value = call.argument<Boolean>("enabled") ?: false
                    saveBoolean("auto_read_chat", value)
                    result.success(null)
                }
                "setGestureTheme" -> {
                    val value = call.argument<String>("theme") ?: ""
                    saveString("gesture_theme", value)
                    result.success(null)
                }
                "setPref" -> {
                    val key = call.argument<String>("key") ?: ""
                    val value: Any? = call.argument<Any>("value")
                    if (key.isBlank() || value == null) {
                        result.success(null)
                    } else {
                        when (value) {
                            is Boolean -> saveBoolean(key, value)
                            is Int -> saveInt(key, value)
                            is Double -> saveFloat(key, value.toFloat())
                            is String -> saveString(key, value)
                            else -> result.success(null)
                        }
                        result.success(null)
                    }
                }
                "dpad" -> {
                    val direction = call.argument<String>("direction") ?: ""
                    PlaScreenReaderService.dpadExternal(direction)
                    result.success(null)
                }
                "ensureMicrophonePermission" -> {
                    ensureMicrophonePermission(result)
                }
                "getTranslationLanguages" -> {
                    PlaTranslator.getLanguages(this, result)
                }
                "getTranslationModelStatus" -> {
                    val languages =
                        call.argument<List<String>>("codes")
                            ?: emptyList()
                    PlaTranslator.getModelStatus(this, languages, result)
                }
                "downloadTranslationModel" -> {
                    val language = call.argument<String>("code") ?: ""
                    PlaTranslator.downloadModel(this, language, result)
                }
                "deleteTranslationModel" -> {
                    val language = call.argument<String>("code") ?: ""
                    PlaTranslator.deleteModel(this, language, result)
                }
                "translateText" -> {
                    val text = call.argument<String>("text") ?: ""
                    val from = call.argument<String>("source") ?: "id"
                    val to = call.argument<String>("target") ?: "en"
                    PlaTranslator.translate(this, text, from, to, result)
                }
                else -> result.notImplemented()
            }
        }
    }

    private var pendingMicResult: MethodChannel.Result? = null
    private var pendingImportResult: MethodChannel.Result? = null
    private var pendingOcrResult: MethodChannel.Result? = null
    private var pendingBackupExportResult: MethodChannel.Result? = null
    private var pendingBackupImportResult: MethodChannel.Result? = null
    private val ocrRequestCode = 7202
    private val backupExportRequestCode = 7203
    private val backupImportRequestCode = 7204

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleActionIntent(intent)
    }

    private fun handleActionIntent(intent: Intent?) {
        if (intent?.getStringExtra("pla_action") == "ocr") {
            ocrPickImage(null)
        }
    }

    /** OCR: pilih gambar, kenali teksnya dengan ML Kit di perangkat,
     * kembalikan teks (dan ucapkan lewat layanan bila berjalan). */
    private fun ocrPickImage(result: MethodChannel.Result?) {
        pendingOcrResult = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "image/*"
        }
        try {
            startActivityForResult(intent, ocrRequestCode)
        } catch (_: Exception) {
            pendingOcrResult = null
            result?.success(null)
        }
    }

    private fun runOcr(uri: Uri) {
        val result = pendingOcrResult
        pendingOcrResult = null
        try {
            val image = com.google.mlkit.vision.common.InputImage
                .fromFilePath(this, uri)
            val recognizer = com.google.mlkit.vision.text.TextRecognition
                .getClient(
                    com.google.mlkit.vision.text.latin
                        .TextRecognizerOptions.DEFAULT_OPTIONS,
                )
            recognizer.process(image)
                .addOnSuccessListener { visionText ->
                    val text = visionText.text
                    if (text.isNotBlank()) {
                        PlaScreenReaderService.speakExternal(text)
                    }
                    result?.success(text)
                }
                .addOnFailureListener {
                    result?.success(null)
                }
        } catch (_: Exception) {
            result?.success(null)
        }
    }

    /** Uji model AI: kirim satu pesan ke endpoint OpenAI-compatible
     * yang diatur pengguna (URL + kunci + model disimpan di prefs). */
    private fun aiTest(call: io.flutter.plugin.common.MethodCall,
        result: MethodChannel.Result) {
        val endpoint = call.argument<String>("endpoint") ?: ""
        val apiKey = call.argument<String>("apiKey") ?: ""
        val model = call.argument<String>("model") ?: ""
        val prompt = call.argument<String>("prompt") ?: "Halo"
        val endpointError = SecurityPolicy.aiEndpointError(endpoint)
        if (endpointError != null) {
            result.success(endpointError)
            return
        }
        if (model.isBlank()) {
            result.success("Endpoint dan model harus diisi dulu.")
            return
        }
        Thread {
            var reply = ""
            try {
                val url = java.net.URL(endpoint)
                val conn = url.openConnection()
                    as java.net.HttpURLConnection
                conn.requestMethod = "POST"
                conn.doOutput = true
                conn.connectTimeout = 15000
                conn.readTimeout = 30000
                conn.setRequestProperty("Content-Type", "application/json")
                if (apiKey.isNotBlank()) {
                    conn.setRequestProperty(
                        "Authorization", "Bearer $apiKey",
                    )
                }
                val body = org.json.JSONObject().apply {
                    put("model", model)
                    put(
                        "messages",
                        org.json.JSONArray().put(
                            org.json.JSONObject()
                                .put("role", "user")
                                .put("content", prompt),
                        ),
                    )
                }.toString()
                conn.outputStream.use {
                    it.write(body.toByteArray(Charsets.UTF_8))
                }
                val code = conn.responseCode
                val stream = if (code in 200..299) {
                    conn.inputStream
                } else {
                    conn.errorStream
                }
                val text = stream?.bufferedReader()?.readText() ?: ""
                if (code in 200..299) {
                    val json = org.json.JSONObject(text)
                    reply = json.getJSONArray("choices")
                        .getJSONObject(0)
                        .getJSONObject("message")
                        .optString("content", "")
                    if (reply.isBlank()) {
                        reply = "Jawaban kosong dari model."
                    }
                } else {
                    reply = "Gagal: HTTP $code"
                }
            } catch (e: Exception) {
                reply = "Gagal: ${e.message}"
            }
            Handler(Looper.getMainLooper()).post {
                result.success(reply)
            }
        }.start()
    }

    // ---------------- Jadwal tugas (AlarmManager) ----------------

    private fun loadTasks(): List<Map<String, Any>> {
        val raw = prefs().getString("tasks_json", "[]") ?: "[]"
        val out = mutableListOf<Map<String, Any>>()
        try {
            val arr = org.json.JSONArray(raw)
            for (i in 0 until arr.length()) {
                val o = arr.getJSONObject(i)
                out.add(
                    mapOf(
                        "id" to o.optInt("id"),
                        "text" to o.optString("text"),
                        "at" to o.optLong("at"),
                    ),
                )
            }
        } catch (_: Exception) {
        }
        return out
    }

    private fun saveTasks(tasks: List<Map<String, Any>>) {
        val arr = org.json.JSONArray()
        for (t in tasks) {
            arr.put(
                org.json.JSONObject()
                    .put("id", t["id"])
                    .put("text", t["text"])
                    .put("at", t["at"]),
            )
        }
        prefs().edit().putString("tasks_json", arr.toString()).apply()
    }

    private fun taskPendingIntent(id: Int, text: String):
        android.app.PendingIntent {
        val intent = Intent(
            this,
            PlaTaskReceiver::class.java,
        ).apply {
            putExtra("task_text", text)
        }
        return android.app.PendingIntent.getBroadcast(
            this, id, intent,
            android.app.PendingIntent.FLAG_UPDATE_CURRENT or
                android.app.PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun scheduleTask(
        call: io.flutter.plugin.common.MethodCall,
        result: MethodChannel.Result,
    ) {
        val text = call.argument<String>("text") ?: ""
        val at = (call.argument<Number>("at")?.toLong()) ?: 0L
        if (text.isBlank() || at <= System.currentTimeMillis()) {
            result.success(false)
            return
        }
        val id = (System.currentTimeMillis() % 100000000).toInt()
        val alarm = getSystemService(Context.ALARM_SERVICE)
            as android.app.AlarmManager
        try {
            alarm.setExactAndAllowWhileIdle(
                android.app.AlarmManager.RTC_WAKEUP,
                at,
                taskPendingIntent(id, text),
            )
        } catch (_: Exception) {
            try {
                alarm.setAndAllowWhileIdle(
                    android.app.AlarmManager.RTC_WAKEUP,
                    at,
                    taskPendingIntent(id, text),
                )
            } catch (_: Exception) {
                result.success(false)
                return
            }
        }
        val tasks = loadTasks().toMutableList()
        tasks.add(mapOf("id" to id, "text" to text, "at" to at))
        saveTasks(tasks)
        result.success(true)
    }

    private fun cancelTask(id: Int) {
        val tasks = loadTasks().toMutableList()
        val task = tasks.firstOrNull { it["id"] == id } ?: return
        val alarm = getSystemService(Context.ALARM_SERVICE)
            as android.app.AlarmManager
        try {
            alarm.cancel(taskPendingIntent(id, task["text"] as String))
        } catch (_: Exception) {
        }
        tasks.remove(task)
        saveTasks(tasks)
    }

    // ---------------- Pencadangan berkas (JSON) ----------------

    private fun backupExport(result: MethodChannel.Result) {
        pendingBackupExportResult = result
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "application/json"
            putExtra(Intent.EXTRA_TITLE, "pla-pembaca-layar.json")
        }
        try {
            startActivityForResult(intent, backupExportRequestCode)
        } catch (_: Exception) {
            pendingBackupExportResult = null
            result.success(false)
        }
    }

    private fun backupImport(result: MethodChannel.Result) {
        pendingBackupImportResult = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "application/json"
        }
        try {
            startActivityForResult(intent, backupImportRequestCode)
        } catch (_: Exception) {
            pendingBackupImportResult = null
            result.success(false)
        }
    }

    private fun writeBackup(uri: Uri) {
        val result = pendingBackupExportResult
        pendingBackupExportResult = null
        try {
            val all = prefs().all
            val json = org.json.JSONObject()
            for ((k, v) in all) {
                // Kunci peka (kunci API, riwayat papan klip/ucapan/
                // notifikasi) tidak pernah ikut berkas cadangan.
                if (SecurityPolicy.isSensitivePrefKey(k)) continue
                json.put(k, v)
            }
            contentResolver.openOutputStream(uri)?.use {
                it.write(json.toString().toByteArray(Charsets.UTF_8))
            }
            result?.success(true)
        } catch (_: Exception) {
            result?.success(false)
        }
    }

    private fun readBackup(uri: Uri) {
        val result = pendingBackupImportResult
        pendingBackupImportResult = null
        try {
            val text = contentResolver.openInputStream(uri)
                ?.bufferedReader()?.readText() ?: ""
            val json = org.json.JSONObject(text)
            val editor = prefs().edit()
            val keys = json.keys()
            while (keys.hasNext()) {
                val k = keys.next()
                // Kunci peka juga tidak diterima dari berkas impor.
                if (SecurityPolicy.isSensitivePrefKey(k)) continue
                when (val v = json.get(k)) {
                    is Boolean -> editor.putBoolean(k, v)
                    is Int -> editor.putInt(k, v)
                    is Long -> editor.putLong(k, v)
                    is Double -> editor.putFloat(k, v.toFloat())
                    is String -> editor.putString(k, v)
                }
            }
            editor.apply()
            result?.success(true)
        } catch (_: Exception) {
            result?.success(false)
        }
    }
    private var pendingImportEvent: String = ""
    private val importRequestCode = 7201

    /** Impor berkas suara untuk satu kejadian dari penyimpanan HP:
     * pengguna memilih berkas audio, berkas disalin ke
     * filesDir/custom_sounds/<kejadian>.ogg, dan kunci
     * m200_snd_<kejadian> diisi "custom" supaya layanan memakainya. */
    private fun importSoundForEvent(
        event: String,
        result: MethodChannel.Result,
    ) {
        if (event.isBlank()) {
            result.success(null)
            return
        }
        pendingImportResult = result
        pendingImportEvent = event
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "audio/*"
        }
        try {
            startActivityForResult(intent, importRequestCode)
        } catch (_: Exception) {
            pendingImportResult = null
            result.success(null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?,
    ) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == ocrRequestCode) {
            val uri = data?.data
            if (resultCode == RESULT_OK && uri != null) {
                runOcr(uri)
            } else {
                pendingOcrResult?.success(null)
                pendingOcrResult = null
            }
            return
        }
        if (requestCode == backupExportRequestCode) {
            val uri = data?.data
            if (resultCode == RESULT_OK && uri != null) {
                writeBackup(uri)
            } else {
                pendingBackupExportResult?.success(false)
                pendingBackupExportResult = null
            }
            return
        }
        if (requestCode == backupImportRequestCode) {
            val uri = data?.data
            if (resultCode == RESULT_OK && uri != null) {
                readBackup(uri)
            } else {
                pendingBackupImportResult?.success(false)
                pendingBackupImportResult = null
            }
            return
        }
        if (requestCode != importRequestCode) {
            return
        }
        val result = pendingImportResult
        pendingImportResult = null
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null) {
            result?.success(null)
            return
        }
        try {
            val dir = java.io.File(filesDir, "custom_sounds")
            if (!dir.exists()) {
                dir.mkdirs()
            }
            val out = java.io.File(dir, pendingImportEvent + ".ogg")
            contentResolver.openInputStream(uri)?.use { input ->
                out.outputStream().use { output -> input.copyTo(output) }
            }
            var displayName = uri.lastPathSegment ?: "impor"
            try {
                contentResolver.query(uri, null, null, null, null)
                    ?.use { cursor ->
                        val idx = cursor.getColumnIndex(
                            android.provider.OpenableColumns.DISPLAY_NAME,
                        )
                        if (idx >= 0 && cursor.moveToFirst()) {
                            displayName = cursor.getString(idx) ?: displayName
                        }
                    }
            } catch (_: Exception) {
            }
            prefs().edit()
                .putString("m200_snd_" + pendingImportEvent, "custom")
                .putString(
                    "sound_custom_name_" + pendingImportEvent, displayName,
                )
                .apply()
            result?.success(displayName)
        } catch (_: Exception) {
            result?.success(null)
        }
    }

    /** Pastikan izin mikrofon diberikan (untuk Dikte Suara). */
    private fun ensureMicrophonePermission(result: MethodChannel.Result) {
        if (checkSelfPermission(
                android.Manifest.permission.RECORD_AUDIO,
            ) == PackageManager.PERMISSION_GRANTED
        ) {
            result.success(true)
            return
        }
        pendingMicResult = result
        requestPermissions(
            arrayOf(android.Manifest.permission.RECORD_AUDIO),
            REQUEST_MIC_PERMISSION,
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQUEST_MIC_PERMISSION) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingMicResult?.success(granted)
            pendingMicResult = null
        }
    }

    companion object {
        private const val REQUEST_MIC_PERMISSION = 1001
    }

    private fun prefs() = getSharedPreferences(
        PlaScreenReaderService.PREFS_NAME,
        Context.MODE_PRIVATE,
    )

    /** Daftar mesin TTS yang terpasang, dijawab asinkron supaya
     * mesin sementara bisa ditunggu sampai tersambung.
     *
     * Sumber UTAMA: TextToSpeech.getEngines() — API sistem yang
     * melihat SEMUA mesin TTS yang terpasang, tidak kena batas
     * visibilitas paket Android 11 ke atas. Sebelumnya daftar
     * hanya memakai queryIntentServices tanpa deklarasi <queries>,
     * sehingga mesin buatan pengguna lain disembunyikan dan hanya
     * mesin sistem (Google/Samsung TTS) yang terlihat.
     *
     * Cadangan: queryIntentServices dengan MATCH_ALL, untuk
     * melengkapi bila ada mesin yang terlewat API sistem. */
    private fun getTtsEngines(result: MethodChannel.Result) {
        var answered = false
        var probe: TextToSpeech? = null
        val handler = Handler(Looper.getMainLooper())
        val timeout = Runnable {
            if (!answered) {
                answered = true
                try {
                    probe?.shutdown()
                } catch (_: Exception) {
                }
                result.success(fallbackEngineList())
            }
        }
        handler.postDelayed(timeout, 3000)
        try {
            probe = TextToSpeech(this) { status ->
                if (answered) {
                    return@TextToSpeech
                }
                answered = true
                handler.removeCallbacks(timeout)
                val out = LinkedHashMap<String, String>()
                if (status == TextToSpeech.SUCCESS) {
                    try {
                        probe?.engines?.forEach { info ->
                            out[info.name] = info.label
                        }
                    } catch (_: Exception) {
                    }
                }
                for (entry in fallbackEngineList()) {
                    val pkg = entry["package"] ?: continue
                    if (!out.containsKey(pkg)) {
                        out[pkg] = entry["label"] ?: pkg
                    }
                }
                try {
                    probe?.shutdown()
                } catch (_: Exception) {
                }
                val sorted = out.entries
                    .sortedBy { it.value }
                    .map { mapOf("package" to it.key, "label" to it.value) }
                result.success(sorted)
            }
        } catch (_: Exception) {
            if (!answered) {
                answered = true
                handler.removeCallbacks(timeout)
                result.success(fallbackEngineList())
            }
        }
    }

    /** Daftar mesin TTS dari PackageManager (cadangan): layanan
     * dengan aksi TTS_SERVICE, memakai MATCH_ALL supaya tidak ada
     * yang disaring. Tiap entri: nama paket dan label. */
    private fun fallbackEngineList(): List<Map<String, String>> {
        val out = mutableListOf<Map<String, String>>()
        try {
            val intent = Intent(TextToSpeech.Engine.INTENT_ACTION_TTS_SERVICE)
            val flags = PackageManager.GET_META_DATA or
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    PackageManager.MATCH_ALL
                } else {
                    0
                }
            val services = packageManager.queryIntentServices(
                intent,
                flags,
            )
            for (info in services) {
                val pkg = info.serviceInfo.packageName
                val label = try {
                    info.loadLabel(packageManager).toString()
                } catch (_: Exception) {
                    pkg
                }
                out.add(mapOf("package" to pkg, "label" to label))
            }
        } catch (_: Exception) {
        }
        return out.sortedBy { it["label"] ?: "" }
    }

    /** Uji apakah satu mesin TTS merespons: buat mesin sementara
     * dengan paket itu dan tunggu hasil init paling lama 3 detik.
     * Dipakai sebelum mesin yang dipilih disimpan, supaya mesin
     * yang tidak merespons bisa ditolak dengan jujur. */
    private fun testTtsEngine(
        packageName: String,
        result: MethodChannel.Result,
    ) {
        if (packageName.isEmpty()) {
            result.success(true)
            return
        }
        var answered = false
        var checker: TextToSpeech? = null
        val handler = Handler(Looper.getMainLooper())
        val timeout = Runnable {
            if (!answered) {
                answered = true
                try {
                    checker?.shutdown()
                } catch (_: Exception) {
                }
                result.success(false)
            }
        }
        handler.postDelayed(timeout, 3000)
        try {
            checker = TextToSpeech(this, { status ->
                if (answered) {
                    return@TextToSpeech
                }
                answered = true
                handler.removeCallbacks(timeout)
                val ok = status == TextToSpeech.SUCCESS
                try {
                    checker?.shutdown()
                } catch (_: Exception) {
                }
                result.success(ok)
            }, packageName)
        } catch (_: Exception) {
            if (!answered) {
                answered = true
                handler.removeCallbacks(timeout)
                result.success(false)
            }
        }
    }

    private fun openTtsSettings() {
        try {
            startActivity(Intent("com.android.settings.TTS_SETTINGS"))
        } catch (_: Exception) {
            try {
                startActivity(Intent(Settings.ACTION_SETTINGS))
            } catch (_: Exception) {
            }
        }
    }

    /** Periksa apakah bahasa didukung mesin TTS sistem, memakai mesin
     * TTS sementara yang langsung dimatikan sesudahnya. Jawaban
     * dibatasi 3 detik supaya tidak menggantung. */
    private fun checkLanguageAvailable(
        languageTag: String,
        result: MethodChannel.Result,
    ) {
        var answered = false
        var checker: TextToSpeech? = null
        val handler = Handler(Looper.getMainLooper())
        val timeout = Runnable {
            if (!answered) {
                answered = true
                checker?.shutdown()
                result.success(false)
            }
        }
        handler.postDelayed(timeout, 3000)
        try {
            checker = TextToSpeech(this) { status ->
                if (answered) {
                    return@TextToSpeech
                }
                answered = true
                handler.removeCallbacks(timeout)
                var ok = false
                if (status == TextToSpeech.SUCCESS) {
                    try {
                        val parts = languageTag.split("-", "_")
                        val locale = if (parts.size >= 2) {
                            java.util.Locale(parts[0], parts[1])
                        } else {
                            java.util.Locale(parts[0])
                        }
                        val engine = checker
                        ok = engine != null &&
                            engine.isLanguageAvailable(locale) >=
                            TextToSpeech.LANG_AVAILABLE
                    } catch (_: Exception) {
                        ok = false
                    }
                }
                checker?.shutdown()
                result.success(ok)
            }
        } catch (_: Exception) {
            if (!answered) {
                answered = true
                handler.removeCallbacks(timeout)
                result.success(false)
            }
        }
    }

    private fun saveFloat(key: String, value: Float) {
        prefs().edit().putFloat(key, value).apply()
        PlaScreenReaderService.instance?.applySettingsFromPrefs()
    }

    private fun saveInt(key: String, value: Int) {
        prefs().edit().putInt(key, value).apply()
        PlaScreenReaderService.instance?.applySettingsFromPrefs()
    }

    private fun saveBoolean(key: String, value: Boolean) {
        prefs().edit().putBoolean(key, value).apply()
        PlaScreenReaderService.instance?.applySettingsFromPrefs()
    }

    private fun saveString(key: String, value: String) {
        prefs().edit().putString(key, value).apply()
        PlaScreenReaderService.instance?.applySettingsFromPrefs()
    }

    private fun isBatteryExemptionGranted(): Boolean {
        val powerManager =
            getSystemService(Context.POWER_SERVICE) as PowerManager
        return powerManager.isIgnoringBatteryOptimizations(packageName)
    }

    private fun requestBatteryExemption() {
        if (isBatteryExemptionGranted()) {
            return
        }
        try {
            val intent = Intent(
                Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                Uri.parse("package:$packageName"),
            )
            startActivity(intent)
        } catch (_: Exception) {
            // Bila dialog sistem tidak tersedia di HP ini, pengguna
            // bisa mengaturnya sendiri lewat Pengaturan > Baterai.
            startActivity(
                Intent(
                    Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS,
                ),
            )
        }
    }
}
