# PLA Pembaca Layar

**Pembaca layar Android yang ringan dan cepat, meniru CSR (Commentary Screen Reader / Jieshuo) — bukan TalkBack.**

PLA Pembaca Layar membacakan isi layar dengan suara, supaya HP Android bisa dipakai tanpa melihat layar. Sentuh layar untuk mendengar elemen di bawah jari, geser untuk pindah elemen, ketuk dua kali untuk mengaktifkan. Responsnya dibuat cepat: ucapan baru langsung memotong ucapan lama, seperti CSR.

> **Catatan teknis yang jujur:** inti pembaca layar **tidak bisa dibuat murni dengan Dart**. Yang membaca layar adalah layanan native Android (`AccessibilityService`, ditulis dengan Kotlin) yang membaca elemen layar lewat `AccessibilityNodeInfo`. Dart/Flutter dipakai untuk tampilan aplikasi, pengaturan, dan kendali. Keduanya dihubungkan lewat `MethodChannel` bernama `pla_pembaca_layar`. Siapa pun yang bilang pembaca layar bisa murni Dart, itu tidak benar.

## Izin & kenapa diperlukan (pengungkapan jelas)

Saat pertama kali dibuka, aplikasi menampilkan layar **"Izin & Kenapa Diperlukan"** — pengguna harus membaca dan menyetujui tiap izin sebelum layanan bisa diaktifkan. Izin yang dipakai:

1. **Layanan Aksesibilitas** — membaca elemen layar untuk dibacakan. Tidak merekam layar, tidak mengirim data ke mana pun.
2. **Pengecualian Optimasi Baterai** — supaya sistem tidak mematikan layanan saat menghemat baterai.
3. **Notifikasi Tetap** — supaya layanan tetap hidup di latar belakang.
4. **Suara (TTS sistem)** — membacakan layar dengan suara memakai mesin suara HP.
5. **Mulai Saat HP Dinyalakan** — supaya layanan diperiksa lagi sesudah restart.

Penjelasan yang sama tertulis di deskripsi layanan aksesibilitas di sistem Android. Daftar izin yang sama bisa dibaca ulang di layar **Tentang**.

Dokumen kebijakan: [Kebijakan Privasi](PRIVACY_POLICY.md) — aplikasi tidak mengumpulkan, tidak merekam, dan tidak mengirim data apa pun. [Pernyataan Aksesibilitas](ACCESSIBILITY_DECLARATION.md) — Accessibility API hanya dipakai untuk membaca layar bagi pengguna tunanetra.

## Cara pasang

1. Unduh APK dari tab **Actions** repo ini, bagian **Artifacts**: pilih **PLA-PembacaLayar-release** (versi rilis, compact, disarankan) atau **PLA-PembacaLayar-debug**.
2. Pasang APK di HP Android (minimal Android 8).
3. Buka aplikasi **PLA Pembaca Layar** dan setujui layar **"Izin & Kenapa Diperlukan"**.
4. Ketuk **Buka Pengaturan Aksesibilitas**, cari **PLA Pembaca Layar**, lalu nyalakan. Android akan meminta persetujuan karena layanan aksesibilitas bisa membaca layar.
5. Kembali ke aplikasi, ketuk **Mulai Membaca**.

## Bila Play Protect memblokir pemasangan

Aplikasi pembaca layar memakai AccessibilityService, pengecualian baterai, dan layanan latar depan — kombinasi yang kadang dicurigai Play Protect, apalagi bila APK-nya versi debug yang ditandatangani kunci debug. Itu bukan berarti aplikasi ini berbahaya: aplikasi ini tidak mengumpulkan atau mengirim data apa pun (lihat [Kebijakan Privasi](PRIVACY_POLICY.md)). Bila pemasangan diblokir, coba cara berikut, jujur tanpa jaminan lolos:

1. **Pasang versi rilis, bukan debug.** Versi rilis di artifact **PLA-PembacaLayar-release** lebih kecil (compact, minify + shrinkResources) dan — bila secret kunci `PLA_KEYSTORE_BASE64` sudah dipasang di repo ini — ditandatangani kunci rilis yang sama dengan aplikasi PLA lain. APK debug lebih mudah dicurigai karena ditandatangani kunci debug. Catatan jujur: saat ini secret kunci **belum dipasang** di repo ini, jadi build rilis masih memakai kunci debug sebagai fallback; tanda tangannya baru benar-benar sama bila secret itu ditambahkan ke repo ini.
2. **Pasang lewat ADB dari PC.** Sambungkan HP ke PC, nyalakan Debugging USB, lalu jalankan `adb install namafile.apk` dari PC.
3. **Pasang lewat PLA Installer.** Pakai menu Sambungan ADB di PLA Installer, lalu pasang APK dari sana.
4. **Bila tetap diblokir, matikan sementara pemindaian Play Protect** — buka Play Store, ketuk foto profil, pilih **Play Protect**, ketuk ikon setelan, matikan **"Pindai aplikasi dengan Play Protect"**, pasang aplikasi, lalu **nyalakan lagi** pemindaiannya. Peringatan jujur: mematikan Play Protect menurunkan perlindungan HP dari aplikasi berbahaya, jadi jangan lupa menyalakannya lagi sesudah memasang.

Cara-cara di atas tidak menjamin Play Protect tidak akan bertanya lagi; Play Protect menilai aplikasi berdasarkan banyak hal, termasuk reputasi tanda tangan dan seberapa banyak pengguna yang memasangnya.

## Cara memakai

| Gerakan | Fungsi |
|---|---|
| Sentuh layar (jelajahi dengan sentuhan) | Membacakan elemen di bawah jari |
| Geser bawah | Elemen berikut |
| Geser atas | Elemen sebelumnya |
| Geser kiri / kanan (dalam teks) | Pindah satu huruf, kata, atau baris |
| Geser kiri / kanan (di luar teks) | Lompat 10 elemen |
| Ketuk dua kali | Mengaktifkan elemen yang difokus |
| Geser bawah lalu kanan | Menu global |
| Geser atas lalu kanan | Menu aksi elemen |
| Geser atas lalu kiri | Menu tambahan |
| Geser bawah lalu kiri | Asisten suara (belum tersedia) |
| Geser kiri lalu kanan | Beranda |
| Geser kanan lalu kiri | Aplikasi terakhir |
| Geser atas lalu bawah | Paling atas layar |
| Geser bawah lalu atas | Paling bawah layar |
| Geser kanan lalu atas | Baca seluruh layar |
| Menu global, lalu "Gulir ke bawah" / "Gulir ke atas" | Menggulir layar (geser dua jari belum didukung di versi ini, karena konstanta gerakannya belum ada di SDK yang dipakai) |

**Menu global** (geser bawah lalu kanan): Pengaturan suara, Pengaturan aplikasi, Baca seluruh layar, Baca jam dan baterai, Gulir ke bawah, Gulir ke atas, Kembali, Beranda, Berhenti membaca.

**Menu aksi** (geser atas lalu kanan, pada elemen yang difokus): Aktifkan, Salin teks elemen, Baca teks elemen, Baca huruf per huruf.

**Mode baca:** huruf, kata, atau baris. Dalam skema gerakan yang dibalik, geser atas/bawah mengganti mode baca; dalam skema CSR bawaan, mode baca diganti lewat menu aksi atau Pengaturan. Saklar **Balik gerakan** di Pengaturan menukar ke gaya TalkBack (geser kanan/kiri = berikut/sebelumnya).

## Pengaturan

- **Kecepatan bicara** 0,5–2,0 kali.
- **Nada suara** 0,5–1,5.
- **Volume suara** 10–100 persen.
- **Bahasa suara:** Indonesia atau Inggris.
- **Mode baca:** huruf, kata, baris.
- **Keluasan bacaan:** label saja, atau label dan petunjuk.
- **Suara penanda (earcon):** bunyi pendek saat pindah elemen.
- **Balik gerakan:** skema gerakan ala TalkBack.
- **Bacakan notifikasi otomatis:** notifikasi yang masuk dibacakan saat datang.
- **Suara berbeda untuk notifikasi:** notifikasi dibacakan dengan nada lebih tinggi, seperti TTS per skenario di CSR, supaya tidak tercampur dengan bacaan layar utama.

## Menjaga layanan tetap hidup (perlindungan latar belakang)

Pembaca layar yang sering mati sendiri itu kacau. PLA Pembaca Layar dijaga supaya tetap hidup:

1. **Layanan latar depan dengan notifikasi tetap.** Layanan berjalan dengan notifikasi tetap "PLA Pembaca Layar aktif". Notifikasi itu yang membuat sistem tidak mudah mematikan prosesnya. **Jangan hapus notifikasi tetap itu.**
2. **Pengecualian optimasi baterai.** Beri pengecualian lewat tombol **Minta Pengecualian Baterai** di Beranda, supaya sistem tidak mematikan layanan saat menghemat baterai (Doze / App Standby).
3. **Pemeriksaan ulang otomatis.** Bila tugas layanan dibuang sistem, layanan menjadwalkan pemeriksaan ulang beberapa detik kemudian; bila layanan ternyata mati padahal masih diaktifkan, pengguna diberitahu lewat notifikasi.
4. **Sesudah HP dinyalakan ulang.** Layanan aksesibilitas yang sudah diaktifkan tetap aktif melewati nyala ulang — sistem mengikatnya kembali sendiri. Aplikasi memeriksa keadaan itu saat HP selesai dinyalakan dan memberitahu bila layanan ternyata mati.
5. **Status perlindungan di Beranda.** Kartu "Perlindungan Latar Belakang" menampilkan: layanan hidup atau mati, notifikasi tetap aktif atau tidak, dan pengecualian baterai sudah diberikan atau belum. Ketiganya harus bertanda baik.

Jujur: siklus hidup `AccessibilityService` dimiliki sistem Android. `START_STICKY` dan alarm pemeriksaan di atas hanya lapisan tambahan — yang benar-benar menjaga layanan tetap hidup adalah notifikasi latar depan, pengecualian baterai, dan layanan yang tetap diaktifkan di Pengaturan Aksesibilitas. Tidak ada aplikasi yang bisa mengaktifkan layanannya sendiri tanpa persetujuan pengguna.

## Kenapa dibuat irit (hemat baterai dan memori)

- **Ucapan baru memotong ucapan lama.** Antrean TTS memakai `QUEUE_FLUSH` untuk elemen baru, jadi ucapan lama tidak menumpuk dan respons terasa cepat seperti CSR.
- **Tidak ada polling.** Semua kerja dipicu peristiwa aksesibilitas saja; layanan tidak memeriksa layar terus-menerus.
- **Daftar elemen dihitung di benang latar** (`HandlerThread`), bukan di benang utama, dan dibatasi (kedalaman paling banyak 20, paling banyak 500 elemen) supaya layar yang sangat besar tidak membuat lambat.
- **Daftar elemen hanya dibangun ulang saat isi jendela berubah**, dengan jeda paling cepat 250 ms.
- **Satu mesin TTS dipakai bersama** untuk semua ucapan; tidak ada mesin baru setiap kali membacakan.
- **Tidak ada kerja berat di latar belakang** selain yang diperlukan untuk membaca layar.

## PLA Pembaca Layar vs TalkBack (jujur)

| | PLA Pembaca Layar | TalkBack |
|---|---|---|
| Respons saat pindah elemen | Ucapan baru langsung memotong ucapan lama | Sering terasa lambat, apalagi di HP yang kurang kuat |
| Gerakan | Skema CSR, bisa dibalik ala TalkBack | Skema TalkBack |
| Menu | Menu global dan menu aksi ala CSR | Menu TalkBack |
| TTS per skenario | Notifikasi bisa memakai suara berbeda | Terbatas |
| OCR / AI | Belum ada (direncanakan) | Ada sebagian |
| Dukungan | Proyek kecil, fokus pada kecepatan | Dukungan resmi Google |

Perbandingan di atas mengikuti pengalaman pengguna yang dilaporkan di sumber di bawah: banyak pengguna melaporkan TalkBack lambat di HP yang kurang kuat, sementara Jieshuo/CSR terasa lebih cepat dan responsif. Hasil di HP masing-masing bisa berbeda.

## Batasan

- Butuh izin aksesibilitas; tanpa itu aplikasi tidak bisa membaca layar.
- Beberapa aplikasi memblokir layanan aksesibilitas, sehingga isinya tidak bisa dibaca.
- OCR (membaca teks dari gambar) dan terjemahan otomatis **belum tersedia** di versi ini — keduanya butuh pustaka tambahan dan masih direncanakan. Aplikasi ini tidak berpura-pura sudah punya fitur itu.
- Asisten suara belum tersedia; gerakannya hanya memberitahu bahwa fitur itu belum ada.
- Layanan aksesibilitas tidak bisa diaktifkan oleh aplikasi sendiri; pengguna harus mengaktifkannya di Pengaturan.

## Rencana berikutnya

- OCR: membaca teks dari gambar dan layar yang tidak bisa dibaca langsung.
- Terjemahan otomatis untuk teks yang dibaca.
- Asisten suara.
- Skema suara (sound scheme) yang bisa dipilih.

## Riset CSR (sumber)

Fitur dan gerakan di aplikasi ini ditiru dari CSR (Commentary Screen Reader / Jieshuo) berdasarkan sumber-sumber berikut, diakses Desember 2026:

1. **Panduan pengguna Commentary Screen Reader** (Groups.io, "Commentary Screen Reader: user guide") — Bab 3 daftar gerakan lengkap (geser bawah = berikut, geser atas = sebelumnya, geser bawah lalu kanan = menu global, geser atas lalu kanan = menu aksi, geser dua jari untuk gulir dan halaman), Bab 4 menu utama dan pengaturan TTS, Bab 5 menu global, Bab 6 menu aksi, Bab 7 mode jelajah node, Bab 8 gerakan tepi. https://groups.io/g/PhonesForTheBlind/attachment/4648/0/Commentary%20Screen%20Reade1.htm
2. **Accessible Android — "Switching from TalkBack to Jieshuo"** (30 Oktober 2024) — cara memasang Jieshuo, layanan "Jieshuo Helper Service", dan pengaturan TTS. https://accessibleandroid.com/switching-from-talkback-to-jieshuo-navigating-the-world-with-a-new-accessibility-lens/
3. **Accessible Android — "Comparing TalkBack and Jieshuo"** (30 April 2024) — kelebihan Jieshuo (fitur lengkap, kustomisasi, mode jelajah, kecepatan dan respons lebih baik dari TalkBack) dan kekurangannya. https://accessibleandroid.com/comparing-talkback-and-jieshuo-strengths-and-weaknesses-of-two-screen-readers/
4. **Accessible Android — "Scenario-Adaptive TTS Configurations in Jieshuo Screen Reader"** (10 Oktober 2024) — pengaturan TTS per skenario: notifikasi, mode baca, pesan chat, jelajah otomatis, baca huruf per huruf, info penelepon, pengumuman waktu. https://accessibleandroid.com/scenario-adaptive-tts-configurations-in-jieshuo-screen-reader/

## Membangun dari kode

```sh
flutter pub get
flutter analyze
flutter build apk --debug
flutter build apk --release --split-per-abi
```

APK hasil build ada di `build/app/outputs/flutter-apk/`: `app-debug.apk` dan `app-arm64-v8a-release.apk` / `app-armeabi-v7a-release.apk` (rilis compact). Build otomatis oleh GitHub Actions setiap push ke `main`, mengunggah kedua artefak (debug dan rilis).

## Struktur proyek

```text
lib/
  main.dart                 # Aplikasi Flutter, navigasi bawah 5 layar
  models/reader_settings.dart
  services/reader_channel.dart   # MethodChannel "pla_pembaca_layar"
  screens/
    home_screen.dart        # Status layanan + perlindungan latar belakang
    settings_screen.dart    # TTS, mode baca, gerakan, notifikasi
    gestures_screen.dart    # Daftar gerakan ala CSR
    help_screen.dart        # Panduan dan penyelesaian masalah
    about_screen.dart       # Tentang dan catatan teknis
android/app/src/main/
  kotlin/id/pla/pembacalayar/
    MainActivity.kt              # Jembatan MethodChannel
    PlaScreenReaderService.kt    # AccessibilityService (inti pembaca layar)
    PlaNotif.kt                  # Notifikasi tetap dan pemberitahuan
    PlaReceivers.kt              # BootReceiver + RestartReceiver
  res/xml/accessibility_service_config.xml
```

## Lisensi

Proyek ini dibuat untuk dipakai sendiri dan dibagikan secara bebas.
