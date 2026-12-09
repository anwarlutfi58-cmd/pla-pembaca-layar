package id.pla.pembacalayar

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Diterima sesudah HP selesai dinyalakan ulang.
 *
 * Layanan aksesibilitas yang sudah diaktifkan tetap aktif melewati
 * nyala ulang (sistem mengikatnya kembali sendiri), jadi penerima ini
 * hanya memeriksa dan memberitahu: bila layanan ternyata mati,
 * pengguna diberitahu supaya mengaktifkannya lagi. Penerima ini
 * TIDAK BISA mengaktifkan layanan sendiri — Android hanya mengizinkan
 * pengguna yang mengaktifkan layanan aksesibilitas.
 */
class PlaBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) {
            return
        }
        if (!PlaScreenReaderService.isEnabled(context)) {
            return
        }
        PlaNotif.alert(
            context,
            "PLA Pembaca Layar aktif kembali",
            "Layanan pembaca layar sudah aktif sesudah HP dinyalakan.",
        )
    }
}

/**
 * Diterima bila layanan meminta dijadwalkan ulang sesudah tugasnya
 * dibuang sistem ([PlaScreenReaderService.onTaskRemoved]).
 *
 * Bila layanan aksesibilitas masih terdaftar aktif tetapi prosesnya
 * tidak hidup, pengguna diberitahu supaya memeriksa. Sistem sendiri
 * yang mengikat ulang layanan aksesibilitas yang aktif.
 */
class PlaRestartReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (!PlaScreenReaderService.isEnabled(context)) {
            return
        }
        if (PlaScreenReaderService.isRunning()) {
            return
        }
        PlaNotif.alert(
            context,
            "PLA Pembaca Layar perlu diperiksa",
            "Layanan pembaca layar sempat berhenti. Ketuk untuk membuka "
                + "aplikasi dan memeriksa statusnya.",
        )
    }
}

/**
 * Penerima alarm jadwal tugas: saat waktunya tiba, tampilkan
 * notifikasi tugas dan ucapkan lewat layanan bila sedang berjalan.
 */
class PlaTaskReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val text = intent.getStringExtra("task_text") ?: return
        PlaNotif.alert(context, "Jadwal tugas", text)
        PlaScreenReaderService.speakExternal("Jadwal tugas. $text")
    }
}
