package id.pla.pembacalayar

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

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
                else -> result.notImplemented()
            }
        }
    }

    private fun prefs() = getSharedPreferences(
        PlaScreenReaderService.PREFS_NAME,
        Context.MODE_PRIVATE,
    )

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
