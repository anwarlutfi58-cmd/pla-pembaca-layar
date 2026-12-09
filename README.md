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
| Geser bawah | Jenis navigasi berikutnya (misalnya Default → Karakter → Kata → Paragraf, hanya yang dicentang) |
| Geser atas | Jenis navigasi sebelumnya |
| Geser kanan | Item berikutnya (menurut jenis navigasi yang aktif) |
| Geser kiri | Item sebelumnya |
| Ketuk dua kali | Mengaktifkan elemen yang difokus |
| Geser bawah lalu kanan | Menu global |
| Geser atas lalu kanan | Menu aksi elemen |
| Geser atas lalu kiri | Menu tambahan |
| Geser bawah lalu kiri | Menu papan klip (salin teks elemen, tempel) |
| Geser kiri lalu kanan | Gulir ke bawah |
| Geser kanan lalu kiri | Gulir ke atas |
| Geser atas lalu bawah | Bersihkan (hentikan ucapan, tutup menu, kembalikan fokus) |
| Geser bawah lalu atas | Ketuk (aktifkan elemen yang difokus) |
| Geser kiri lalu atas | Dikte suara |
| Geser kiri lalu bawah | Membaca pesan obrolan otomatis (hidup/mati) |
| Geser kanan lalu atas | Baca seluruh layar |
| Geser kanan lalu bawah | Buka panel pemberitahuan |
| Ketuk dan tahan | Menu tindakan (bila dihidupkan di Pengaturan tindakan ketuk) |
| Tombol panah keyboard (atas/bawah/kiri/kanan) | Memindahkan fokus; panel panah di layar tersedia di "Plugin dan peralatan" untuk HP tanpa keyboard |
| Menu global, lalu "Gulir ke bawah" / "Gulir ke atas" | Menggulir layar (geser dua jari belum didukung di versi ini, karena konstanta gerakannya belum ada di SDK yang dipakai) |

**Menu global** (geser bawah lalu kanan): Pengaturan suara, Pengaturan aplikasi, Baca seluruh layar, Baca jam dan baterai, Gulir ke bawah, Gulir ke atas, Kembali, Beranda, Berhenti membaca.

**Menu aksi** (geser atas lalu kanan, pada elemen yang difokus): Aktifkan, Salin teks elemen, Baca teks elemen, Baca huruf per huruf.

**Menu papan klip** (geser bawah lalu kiri): Salin teks elemen, Tempel, Baca teks elemen.

**Jenis navigasi (multi-pilih seperti CSR):** di "Pengaturan Gestur Default", "Jenis halaman yang digunakan" dan "Jenis tampilan yang digunakan" adalah daftar yang semuanya bisa dicentang sekaligus: Default, Karakter, Kata, Paragraf (dan Terjemahan bila model terjemahan sudah diunduh; OCR tetap "segera hadir"). Usap atas/bawah **saat membaca** langsung berganti ke jenis berikutnya/sebelumnya dari yang dicentang saja, tanpa membuka aplikasi, dan layanan mengumumkan jenis barunya ("Mode baca: Kata."). Saklar **Balik gerakan** menukar sumbu: atas/bawah jadi pindah item, kiri/kanan jadi ganti jenis.

## Beranda dan Pengaturan

Beranda aplikasi adalah daftar menu rapi seperti Beranda Jieshuo — **tanpa tombol Beranda terpisah**; tombol kembali dari layar mana pun membawa ke daftar ini:

Pengaturan umum, Pengaturan teks ke ucapan, Pengaturan umpan balik, Pengaturan tindakan, Pengaturan pengucapan konten, Pengaturan pemberitahuan, Pengaturan lanjutan, Ekstensi, Plugin dan peralatan, Unduh fitur tambahan, Pengaturan lainnya, Pengaturan aksesibilitas, Pusat pengguna, Bantuan dan umpan balik. Di atas daftar hanya ada satu kartu status layanan yang singkat.

- **Pengaturan umum:** kecepatan dan volume TTS, baca petunjuk, baca daftar item, baca notifikasi, skema gerakan.
- **Pengaturan teks ke ucapan:** mesin TTS utama (dipilih dari mesin yang terpasang di HP), mesin TTS sekunder, kecepatan, volume, nada, pengecilan audio, volume aksesibilitas, sensor kedekatan, sentuh layar untuk menghentikan ucapan, mode baca emoji, label buatan. Layar "Teks ke ucapan utama" menampilkan **"Mesin aktif saat ini"** yang dibaca dari mesin yang benar-benar dipakai layanan.
- **Pengaturan umpan balik:** umpan balik suara, volume tema suara, tema suara **Gamelan** (nada gong dan bonang pendek buatan aplikasi, 1–2 detik) atau **Standar** (bip sistem), kelola tema suara, umpan balik getaran, intensitas getaran (Kecil/Sedang/Besar), dan pola getaran per kejadian — Halus, Pendek, Panjang, Ganda, Panjang-Halus.
- **Pengaturan tindakan:** Gestur Default (jenis navigasi halaman/tampilan, tetap pada jenis navigasi, gerakan alternatif, multipart), editor tema gerakan **kustom** (ubah fungsi tiap gerakan, SIMPAN dan BAGIKAN sebagai teks), deskripsi gerakan, pengguliran, tindakan ketuk (ketuk sekali, angkat jari, sentuhan langsung, menu saat ditekan lama), dan tombol pintasan (volume, panah, headset).
- **Pengaturan pengucapan konten:** petunjuk, daftar, pengucapan label (jenis elemen, tebak label dari ID, indeks, petunjuk kotak edit, status dulu — semuanya benar-benar memengaruhi cara layanan membacakan), konten yang berubah, baca otomatis, kondisi layar, panggilan, kamus, penyaringan konten, konten fokus, dan **Terjemahan**.
- **Pengaturan pemberitahuan:** bacakan notifikasi otomatis, bacakan pesan obrolan otomatis, suara berbeda untuk notifikasi.
- **Pengaturan lanjutan:** perlindungan latar belakang (status layanan, notifikasi tetap, pengecualian baterai) ditambah jelajahi lebih banyak fokus, mode kecepatan, navigasi loop, prompt kosong sebelum loop, penjelajahan web baru, gulir otomatis, pengalihan jendela otomatis, dan mode penelusuran object.
- **Unduh fitur tambahan:** Terjemahan lokal (lihat di bawah).

## Terjemahan lokal (ML Kit Translate, on-device)

Terjemahan memakai **ML Kit Translate** (`com.google.mlkit:translate:17.0.3`) yang berjalan di HP, tanpa server berbayar dan tanpa mengirim teks ke pihak ketiga. Semua bahasa yang didukung ML Kit tersedia (sekitar 60 bahasa, antara lain Indonesia, Inggris, Jawa, Sunda, Arab, Mandarin, Jepang, Korea, Belanda, Jerman, Prancis, Spanyol, Portugis, Rusia, Turki, Hindi, dan Tamil — daftar lengkap ditampilkan di layar Terjemahan).

Cara memakai: buka **Unduh fitur tambahan** di Beranda (atau **Terjemahan** di Pengaturan pengucapan konten), ketuk bahasa untuk mengunduh modelnya (butuh internet sekali saat mengunduh), sesudah model diunduh terjemahan jalan **offline**. Ketuk bahasa yang sudah diunduh untuk menghapus modelnya bila tidak dipakai. Jujur: kualitasnya terjemahan mesin lokal, bukan penerjemah manusia; dan mengunduh satu bahasa juga mengunduh pasangan modelnya dengan bahasa Inggris (cara kerja ML Kit).

## Suara gamelan dan getaran

Suara umpan balik dibuat sendiri oleh aplikasi dengan sintesis gelombang (Python, tanpa audio berhak cipta), disimpan sebagai berkas WAV kecil di `android/app/src/main/res/raw/`, dan dimainkan dengan SoundPool saat navigasi:

| Berkas | Durasi | Dipakai untuk |
|---|---|---|
| `gamelan_next.wav` | 1,25 detik | Pindah ke item berikutnya (nada naik) |
| `gamelan_prev.wav` | 1,25 detik | Pindah ke item sebelumnya (nada turun) |
| `gamelan_select.wav` | 1,60 detik | Aktifkan/pilih (gong) |
| `gamelan_back.wav` | 1,00 detik | Kembali/menutup menu |
| `gamelan_error.wav` | 0,90 detik | Kesalahan (nada rendah) |
| `gamelan_notify.wav` | 1,20 detik | Notifikasi masuk (dua nada lonceng) |

Suara dihormati oleh pengaturan "Gunakan umpan balik suara": bila dimatikan, tidak ada suara. Getaran memakai `Vibrator`/`VibrationEffect` di layanan native, dengan pola per kejadian yang bisa dipilih (Halus 20 ms, Pendek 40 ms, Panjang 150 ms, Ganda dua kali getar, Panjang-Halus 150 ms lembut) dan intensitas Kecil/Sedang/Besar yang memengaruhi kuatnya getaran; di HP lama ada fallback ke getaran biasa.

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
- **Daftar elemen dihitung di benang latar** (`HandlerThread`), bukan di benang utama, dan dibatasi (kedalaman paling banyak 20, paling banyak 500 elemen; bila "Jelajahi lebih banyak fokus" dihidupkan: kedalaman 30, paling banyak 1000 elemen) supaya layar yang sangat besar tidak membuat lambat.
- **Daftar elemen hanya dibangun ulang saat isi jendela berubah**, dengan jeda paling cepat 250 ms (100 ms bila "Mode kecepatan" dihidupkan).
- **Satu mesin TTS dipakai bersama** untuk semua ucapan; tidak ada mesin baru setiap kali membacakan.
- **Mesin TTS yang dipilih benar-benar dipakai.** Mengganti mesin membuat ulang TextToSpeech dengan paket mesin itu (konstruktor), bukan `setEngineByPackageName` — cara lama itu sudah usang sejak API 14 dan menurut dokumentasi Android tidak menjamin mesin yang diminta benar-benar dimuat, sehingga suara bisa keluar dari mesin lain. Sesudah ganti mesin, bahasa, kecepatan, dan nada diterapkan ulang, lalu layanan mengucapkan "Mesin TTS: <nama>." dengan mesin baru itu sebagai bukti. Bila mesin pilihan tidak merespons atau tidak mendukung bahasa yang dipakai, layanan memberi tahu dengan suara dan kembali ke mesin bawaan sistem — tidak diam memakai mesin lama. Bila suara gamelan geser belum selesai dimuat, dipakai bip sistem supaya tetap ada tanda bunyi.
- **Tidak ada kerja berat di latar belakang** selain yang diperlukan untuk membaca layar.

## PLA Pembaca Layar vs TalkBack (jujur)

| | PLA Pembaca Layar | TalkBack |
|---|---|---|
| Respons saat pindah elemen | Ucapan baru langsung memotong ucapan lama | Sering terasa lambat, apalagi di HP yang kurang kuat |
| Gerakan | Skema CSR, bisa dibalik ala TalkBack | Skema TalkBack |
| Menu | Menu global dan menu aksi ala CSR | Menu TalkBack |
| TTS per skenario | Notifikasi bisa memakai suara berbeda | Terbatas |
| OCR / AI | Terjemahan lokal ada; OCR belum ada | Ada sebagian |
| Dukungan | Proyek kecil, fokus pada kecepatan | Dukungan resmi Google |

Perbandingan di atas mengikuti pengalaman pengguna yang dilaporkan di sumber di bawah: banyak pengguna melaporkan TalkBack lambat di HP yang kurang kuat, sementara Jieshuo/CSR terasa lebih cepat dan responsif. Hasil di HP masing-masing bisa berbeda.

## Batasan

- Butuh izin aksesibilitas; tanpa itu aplikasi tidak bisa membaca layar.
- Beberapa aplikasi memblokir layanan aksesibilitas, sehingga isinya tidak bisa dibaca.
- OCR (membaca teks dari gambar) **belum tersedia** di versi ini — butuh pustaka tambahan dan masih direncanakan. Aplikasi ini tidak berpura-pura sudah punya fitur itu. Terjemahan lokal **sudah tersedia** (lihat di atas).
- Asisten suara belum tersedia; gerakannya hanya memberitahu bahwa fitur itu belum ada.
- Layanan aksesibilitas tidak bisa diaktifkan oleh aplikasi sendiri; pengguna harus mengaktifkannya di Pengaturan.

## Yang masih "segera hadir" (jujur)

Fitur berikut ditulis "segera hadir" di aplikasi dan **tidak diklaim sudah ada**: OCR (membaca teks dari gambar), asisten suara, ekstensi, plugin, tema gerakan per-aplikasi, mode permainan, tombol pintasan buatan, gerakan sidik jari, gerakan pinggir layar, gerakan multi jari (dua jari), unduh tema suara tambahan, dan pengecualian efek suara per aplikasi. Mesin TTS Xunfei/eSpeak/SmartVoice tidak ditampilkan karena tidak ada di HP — yang ditampilkan hanya mesin TTS yang benar-benar terpasang.

## Rencana berikutnya

- OCR: membaca teks dari gambar dan layar yang tidak bisa dibaca langsung.
- Asisten suara.
- Tema suara tambahan yang bisa diunduh.

## Riset CSR (sumber)

Fitur dan gerakan di aplikasi ini ditiru dari CSR (Commentary Screen Reader / Jieshuo) berdasarkan sumber-sumber berikut, diakses Desember 2026:

1. **Panduan pengguna Commentary Screen Reader** (Groups.io, "Commentary Screen Reader: user guide") — Bab 3 daftar gerakan lengkap (geser bawah = berikut, geser atas = sebelumnya, geser bawah lalu kanan = menu global, geser atas lalu kanan = menu aksi, geser dua jari untuk gulir dan halaman), Bab 4 menu utama dan pengaturan TTS, Bab 5 menu global, Bab 6 menu aksi, Bab 7 mode jelajah node, Bab 8 gerakan tepi. https://groups.io/g/PhonesForTheBlind/attachment/4648/0/Commentary%20Screen%20Reade1.htm
2. **Accessible Android — "Switching from TalkBack to Jieshuo"** (30 Oktober 2024) — cara memasang Jieshuo, layanan "Jieshuo Helper Service", dan pengaturan TTS. https://accessibleandroid.com/switching-from-talkback-to-jieshuo-navigating-the-world-with-a-new-accessibility-lens/
3. **Accessible Android — "Comparing TalkBack and Jieshuo"** (30 April 2024) — kelebihan Jieshuo (fitur lengkap, kustomisasi, mode jelajah, kecepatan dan respons lebih baik dari TalkBack) dan kekurangannya. https://accessibleandroid.com/comparing-talkback-and-jieshuo-strengths-and-weaknesses-of-two-screen-readers/
4. **Accessible Android — "Scenario-Adaptive TTS Configurations in Jieshuo Screen Reader"** (10 Oktober 2024) — pengaturan TTS per skenario: notifikasi, mode baca, pesan chat, jelajah otomatis, baca huruf per huruf, info penelepon, pengumuman waktu. https://accessibleandroid.com/scenario-adaptive-tts-configurations-in-jieshuo-screen-reader/
5. **Dokumentasi ML Kit Translate (Google)** — terjemahan on-device: model bahasa diunduh per bahasa, terjemahan jalan offline sesudah model diunduh, tanpa server pihak ketiga. https://developers.google.com/ml-kit/language/translation/android

### Yang dilengkapi dari hasil riset ini

- **Struktur Beranda seperti Jieshuo:** Beranda adalah daftar menu rapi itu sendiri (14 menu), tanpa tombol Beranda terpisah; kartu status layanan yang singkat di atas daftar.
- **Pengaturan berkelompok gaya Jieshuo:** Pengaturan umum, Teks ke ucapan (utama dan sekunder), Umpan balik, Tindakan, Pengucapan konten, Pemberitahuan, Lanjutan, Ekstensi, Plugin dan peralatan, Unduh fitur tambahan, Pengaturan lainnya, Pengaturan aksesibilitas, Pusat pengguna, Bantuan dan umpan balik — tiap layar memakai baris judul + nilai di bawah judul, keterangan kecil, kotak centang di kanan, dan garis tepi pada baris terpilih.
- **Pengaturan Gestur Default dan editor tema gerakan kustom** mengikuti contoh Jieshuo: jenis navigasi halaman/tampilan (Default, Karakter, Kata, Paragraf, Salin), tetap pada jenis navigasi, gerakan alternatif, multipart, waktu tunggu gestur kedua, serta editor "kustom" dengan SIMPAN dan BAGIKAN.
- **Pengaturan lanjutan** mengikuti contoh Jieshuo: jelajahi lebih banyak fokus, mode kecepatan, navigasi loop, prompt kosong sebelum loop, penjelajahan web baru, gulir otomatis, pengalihan jendela otomatis, mode penelusuran object.
- **Pengaturan tindakan ketuk dan tombol pintasan** mengikuti contoh Jieshuo: ketuk sekali, angkat jari, sentuhan langsung, menu saat ditekan lama, penundaan sentuh dan tahan, tombol volume sebagai pintasan, tombol headset, dan tombol panah (keyboard fisik/Bluetooth **dan** panel panah di layar).
- **Pengaturan pengucapan konten dan label** mengikuti contoh Jieshuo: petunjuk, daftar, pengucapan label, konten yang berubah, baca otomatis, kondisi layar, panggilan, kamus, penyaringan konten, konten fokus — dan pengaturan label benar-benar memengaruhi cara layanan membacakan elemen (jenis elemen, tebak label dari ID, indeks, petunjuk kotak edit, status dulu).
- **TTS per skenario:** notifikasi dan pesan obrolan bisa dibacakan dengan suara berbeda dan diawali kata "Notifikasi." / "Pesan obrolan." / "Panggilan.", mengikuti "Scenario-Adaptive TTS" dari riset.
- **Pusat Belajar** yang berkelompok: Mulai, Gerakan, Suara, Menu, Lanjutan — menggantikan Panduan lama yang campur aduk.
- **Terjemahan lokal** dengan ML Kit Translate on-device dan **suara gamelan** pendek (1–2 detik) buatan sendiri sebagai tema suara bawaan.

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
  main.dart                 # Aplikasi Flutter, Beranda = daftar menu Jieshuo
  models/reader_settings.dart
  models/gesture_theme.dart      # Tema gerakan kustom (pemetaan + editor)
  services/reader_channel.dart   # MethodChannel "pla_pembaca_layar"
  screens/
    home_screen.dart        # Beranda: kartu status singkat + 14 menu
    general_settings_screen.dart # Pengaturan umum
    tts_settings_screen.dart     # Pengaturan teks ke ucapan (hub)
    tts_primary_screen.dart      # Teks ke ucapan utama
    tts_secondary_screen.dart    # Teks ke ucapan sekunder, label, blokir
    category_settings_screens.dart # Umpan balik, tindakan, konten, notifikasi
    feedback_detail_screens.dart # Tema suara, kelola tema, pola getaran
    action_detail_screens.dart   # Gestur Default, editor kustom, ketuk,
                                 # pintasan, panel panah (D-pad)
    content_detail_screens.dart  # Petunjuk, daftar, label, kamus,
                                 # penyaring, fokus, Terjemahan
    advanced_tools_screens.dart  # Pengaturan lanjutan, peralatan, lainnya
    gestures_screen.dart    # Daftar gerakan ala CSR
    help_screen.dart        # Pusat Belajar (berkelompok)
    about_screen.dart       # Tentang dan catatan teknis
    permissions_screen.dart # Izin & Kenapa Diperlukan
android/app/src/main/
  kotlin/id/pla/pembacalayar/
    MainActivity.kt              # Jembatan MethodChannel
    PlaScreenReaderService.kt    # AccessibilityService (inti pembaca layar)
    PlaTranslator.kt             # Terjemahan lokal ML Kit Translate
    PlaNotif.kt                  # Notifikasi tetap dan pemberitahuan
    PlaReceivers.kt              # BootReceiver + RestartReceiver
  res/raw/gamelan_*.wav          # Suara gamelan pendek (1–2 detik)
  res/xml/accessibility_service_config.xml
```

## Lisensi

Proyek ini dibuat untuk dipakai sendiri dan dibagikan secara bebas.
