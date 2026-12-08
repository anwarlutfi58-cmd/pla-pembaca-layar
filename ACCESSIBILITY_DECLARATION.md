# Pernyataan Aksesibilitas — PLA Pembaca Layar

**Terakhir diperbarui: 8 Desember 2026.**

## Apa aplikasi ini

PLA Pembaca Layar adalah aplikasi pembaca layar (screen reader) untuk Android, dibuat untuk pengguna tunanetra. Aplikasi ini membacakan isi layar dengan suara, supaya HP Android bisa dipakai tanpa melihat layar. Cara memakainya meniru CSR (Commentary Screen Reader / Jieshuo).

## Kenapa aplikasi ini memakai Accessibility API

Aplikasi ini memakai Android Accessibility API (`AccessibilityService`) **hanya untuk satu tujuan**: membaca elemen layar — tombol, teks, dan menu — lalu membacakannya dengan suara untuk pengguna tunanetra.

## Yang TIDAK dilakukan dengan Accessibility API

- **Tidak** merekam layar dan **tidak** mengambil tangkapan layar.
- **Tidak** mengumpulkan data pengguna.
- **Tidak** mengirim isi layar ke mana pun.
- **Tidak** mengubah, mengklik, atau mengendalikan aplikasi lain tanpa perintah pengguna.
- **Tidak** dipakai untuk iklan, pelacakan, atau tujuan lain di luar membaca layar.

Semua pemrosesan dilakukan di HP pengguna saja. Lihat `PRIVACY_POLICY.md` untuk penjelasan lengkap.

## Pengungkapan kepada pengguna (prominent disclosure)

Sebelum layanan diaktifkan, aplikasi menampilkan layar **"Izin & Kenapa Diperlukan"** saat pertama kali dibuka. Layar itu menjelaskan setiap izin yang dipakai — Layanan Aksesibilitas, Pengecualian Optimasi Baterai, Notifikasi Tetap, Suara (TTS), dan Mulai Saat HP Dinyalakan — beserta alasannya, dan pengguna harus mengetuk "Saya Mengerti" pada tiap izin sebelum bisa melanjutkan. Penjelasan yang sama juga tertulis di deskripsi layanan aksesibilitas di sistem Android (yang tampil saat pengguna mengaktifkan layanan di Pengaturan > Aksesibilitas).

Layanan Aksesibilitas hanya bisa diaktifkan oleh pengguna sendiri di Pengaturan Aksesibilitas. Aplikasi ini tidak bisa mengaktifkan layanannya sendiri.

## Izin lain yang dipakai

- **Pengecualian Optimasi Baterai** — supaya sistem tidak mematikan layanan saat menghemat baterai.
- **Notifikasi Tetap (layanan latar depan)** — supaya layanan tetap hidup dan terlihat.
- **Mulai Saat HP Dinyalakan** — supaya layanan diperiksa lagi sesudah HP dinyalakan ulang.

Tidak ada izin lain yang dipakai.

## Kepatuhan terhadap kebijakan Play Store

Pernyataan ini dibuat mengikuti kebijakan Play Store untuk aplikasi yang memakai Accessibility API: API hanya dipakai untuk tujuan aksesibilitas yang dinyatakan di atas, dengan pengungkapan yang jelas kepada pengguna sebelum layanan diaktifkan, dan tanpa mengumpulkan data.

---

# Accessibility Declaration — PLA Pembaca Layar (English, short version)

**Last updated: December 8, 2026.**

PLA Pembaca Layar is an Android screen reader made for blind users. It reads on-screen elements (buttons, text, menus) aloud so the phone can be used without seeing the screen, following the style of CSR (Commentary Screen Reader / Jieshuo).

It uses the Android Accessibility API (`AccessibilityService`) **only** to read screen elements aloud for blind users. It does **not** record the screen, take screenshots, collect user data, send screen content anywhere, or control other apps without the user's command. All processing happens on the user's device. See `PRIVACY_POLICY.md` for the full privacy policy.

Before the service can be enabled, the app shows a prominent disclosure screen ("Izin & Kenapa Diperlukan" / "Permissions & Why They Are Needed") explaining every permission and why it is needed, and the user must acknowledge each one. The same explanation appears in the accessibility service description shown by Android when the service is enabled. The service can only be enabled by the user in Accessibility Settings; the app cannot enable it by itself.
