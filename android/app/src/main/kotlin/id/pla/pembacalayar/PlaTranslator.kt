package id.pla.pembacalayar

import android.content.Context
import com.google.mlkit.common.model.DownloadConditions
import com.google.mlkit.common.model.RemoteModelManager
import com.google.mlkit.nl.translate.TranslateLanguage
import com.google.mlkit.nl.translate.TranslateRemoteModel
import com.google.mlkit.nl.translate.Translation
import com.google.mlkit.nl.translate.TranslatorOptions
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

/**
 * Terjemahan lokal di perangkat memakai ML Kit Translate on-device.
 *
 * Model bahasa diunduh sekali saat pengguna memilih bahasa, sesudah
 * itu terjemahan jalan offline tanpa internet dan tanpa server
 * pihak ketiga. Kualitasnya terjemahan mesin lokal, bukan penerjemah
 * manusia — hal ini ditulis jujur di layar Terjemahan.
 *
 * Catatan ML Kit: model diunduh lewat sebuah penerjemah yang
 * membutuhkan pasangan bahasa sumber-tujuan. Mengunduh model satu
 * bahasa berarti mengunduh pasangan bahasa itu dengan bahasa Inggris
 * (atau bahasa Indonesia bila bahasanya memang bahasa Inggris).
 */
object PlaTranslator {

    private val indonesianLocale = Locale("id", "ID")

    /** Semua bahasa yang didukung ML Kit, dengan nama Indonesianya. */
    fun getLanguages(context: Context, result: MethodChannel.Result) {
        try {
            val out = TranslateLanguage.getAllLanguages()
                .sorted()
                .map { code ->
                    val name = try {
                        Locale.forLanguageTag(code)
                            .getDisplayName(indonesianLocale)
                            .replaceFirstChar { it.uppercaseChar() }
                    } catch (_: Exception) {
                        code
                    }
                    mapOf("code" to code, "name" to name)
                }
            result.success(out)
        } catch (e: Exception) {
            result.error(
                "languages_failed",
                e.message ?: "Gagal membaca daftar bahasa.",
                null,
            )
        }
    }

    /** Status model tiap bahasa: "downloaded" atau "not_downloaded". */
    fun getModelStatus(
        context: Context,
        languages: List<String>,
        result: MethodChannel.Result,
    ) {
        try {
            RemoteModelManager.getInstance()
                .getDownloadedModels(TranslateRemoteModel::class.java)
                .addOnSuccessListener { models ->
                    val downloaded = models.map { it.language }.toSet()
                    val status = languages.associateWith { code ->
                        if (downloaded.contains(code)) {
                            "downloaded"
                        } else {
                            "not_downloaded"
                        }
                    }
                    result.success(status)
                }
                .addOnFailureListener { e ->
                    result.error(
                        "status_failed",
                        e.message ?: "Gagal memeriksa model.",
                        null,
                    )
                }
        } catch (e: Exception) {
            result.error(
                "status_failed",
                e.message ?: "Gagal memeriksa model.",
                null,
            )
        }
    }

    /** Unduh model satu bahasa (berpasangan dengan bahasa Inggris). */
    fun downloadModel(
        context: Context,
        language: String,
        result: MethodChannel.Result,
    ) {
        try {
            val translator = translatorFor(language)
            translator.downloadModelIfNeeded(
                DownloadConditions.Builder().build(),
            ).addOnSuccessListener {
                result.success(true)
            }.addOnFailureListener { e ->
                result.error(
                    "download_failed",
                    e.message ?: "Gagal mengunduh model.",
                    null,
                )
            }
        } catch (e: Exception) {
            result.error(
                "download_failed",
                e.message ?: "Gagal mengunduh model.",
                null,
            )
        }
    }

    /** Hapus model satu bahasa bila tidak dipakai lagi. */
    fun deleteModel(
        context: Context,
        language: String,
        result: MethodChannel.Result,
    ) {
        try {
            RemoteModelManager.getInstance()
                .deleteDownloadedModel(
                    TranslateRemoteModel.Builder(language).build(),
                ).addOnSuccessListener {
                    result.success(true)
                }.addOnFailureListener { e ->
                    result.error(
                        "delete_failed",
                        e.message ?: "Gagal menghapus model.",
                        null,
                    )
                }
        } catch (e: Exception) {
            result.error(
                "delete_failed",
                e.message ?: "Gagal menghapus model.",
                null,
            )
        }
    }

    /**
     * Terjemahkan teks HANYA bila model sumber dan tujuan sudah
     * diunduh — dipakai mode Terjemahan saat membaca, supaya tidak
     * mengunduh diam-diam di tengah membaca. Memanggil [onDone]
     * dengan hasil terjemahan, atau null bila model belum diunduh
     * atau terjemahan gagal.
     */
    fun translateIfReady(
        context: Context,
        text: String,
        from: String,
        to: String,
        onDone: (String?) -> Unit,
    ) {
        if (text.isBlank()) {
            onDone(null)
            return
        }
        try {
            val manager = RemoteModelManager.getInstance()
            manager.getDownloadedModels(TranslateRemoteModel::class.java)
                .addOnSuccessListener { models ->
                    val downloaded = models.map { it.language }.toSet()
                    if (!downloaded.contains(from) ||
                        !downloaded.contains(to)
                    ) {
                        onDone(null)
                        return@addOnSuccessListener
                    }
                    val translator = Translation.getClient(
                        TranslatorOptions.Builder()
                            .setSourceLanguage(from)
                            .setTargetLanguage(to)
                            .build(),
                    )
                    translator.translate(text)
                        .addOnSuccessListener { translated ->
                            onDone(translated)
                        }
                        .addOnFailureListener { onDone(null) }
                }
                .addOnFailureListener { onDone(null) }
        } catch (_: Exception) {
            onDone(null)
        }
    }

    /**
     * Terjemahkan teks. Bila model belum diunduh, model diunduh dulu
     * (butuh internet sekali), sesudah itu terjemahan jalan offline.
     */
    fun translate(
        context: Context,
        text: String,
        from: String,
        to: String,
        result: MethodChannel.Result,
    ) {
        if (text.isBlank()) {
            result.success("")
            return
        }
        try {
            val options = TranslatorOptions.Builder()
                .setSourceLanguage(from)
                .setTargetLanguage(to)
                .build()
            val translator = Translation.getClient(options)
            translator.downloadModelIfNeeded(
                DownloadConditions.Builder().build(),
            ).addOnSuccessListener {
                translator.translate(text)
                    .addOnSuccessListener { translated ->
                        result.success(translated)
                    }
                    .addOnFailureListener { e ->
                        result.error(
                            "translate_failed",
                            e.message ?: "Gagal menerjemahkan.",
                            null,
                        )
                    }
            }.addOnFailureListener { e ->
                result.error(
                    "download_failed",
                    e.message ?: "Gagal mengunduh model bahasa.",
                    null,
                )
            }
        } catch (e: Exception) {
            result.error(
                "translate_failed",
                e.message ?: "Gagal menerjemahkan.",
                null,
            )
        }
    }

    /**
     * Penerjemah untuk mengunduh model satu bahasa: dipasangkan
     * dengan bahasa Inggris, kecuali bila bahasanya bahasa Inggris
     * — maka dipasangkan dengan bahasa Indonesia.
     */
    private fun translatorFor(language: String) =
        Translation.getClient(
            TranslatorOptions.Builder()
                .setSourceLanguage(language)
                .setTargetLanguage(
                    if (language == TranslateLanguage.ENGLISH) {
                        TranslateLanguage.INDONESIAN
                    } else {
                        TranslateLanguage.ENGLISH
                    },
                )
                .build(),
        )
}
