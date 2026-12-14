# Keamanan PLA Pembaca Layar

Daftar periksa keamanan rilis (mengacu MASVS). Sebagian besar butir
ditegakkan otomatis di CI oleh `tools/security_check.py` — build
gagal bila dilanggar. Berkas ini adalah alasan tertulisnya.

## Komponen exported (MASVS-PLATFORM)

Hanya tiga komponen yang exported, semuanya beralasan:

| Komponen | Alasan |
|---|---|
| `MainActivity` | Aktivitas peluncur; ikon di layar utama membuka aplikasi. Tidak menerima data peka dari intent. |
| `PlaScreenReaderService` | Layanan aksesibilitas; wajib exported agar sistem bisa mengikatnya, dan dilindungi izin sistem `BIND_ACCESSIBILITY_SERVICE` — hanya sistem Android yang boleh mengikat. |
| `PlaBootReceiver` | Menerima `BOOT_COMPLETED`, siaran terlindungi yang hanya boleh dikirim sistem (aplikasi lain tidak bisa memalsukannya); penerima wajib exported agar sistem bisa mengantarnya. Isinya hanya memeriksa layanan. |

Receiver lain (`PlaRestartReceiver`, `PlaTaskReceiver`) tidak
exported. Komponen exported baru tanpa alasan tertulis membuat CI
gagal.

## Izin seminimal mungkin (MASVS-PLATFORM)

Enam izin, semuanya terbukti dipakai kode:

| Izin | Dipakai untuk |
|---|---|
| `RECEIVE_BOOT_COMPLETED` | Memeriksa layanan sesudah HP dinyalakan ulang. |
| `FOREGROUND_SERVICE` + `FOREGROUND_SERVICE_SPECIAL_USE` | Notifikasi tetap supaya layanan tidak dimatikan sistem. |
| `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` | Meminta pengecualian penghemat baterai atas pilihan pengguna. |
| `INTERNET` | Mengunduh model bahasa terjemahan ML Kit saat pengguna memilih bahasa, dan uji model AI ke endpoint yang diatur pengguna sendiri (wajib HTTPS). |
| `RECORD_AUDIO` | Dikte suara; diminta saat pertama kali dipakai. |

Izin baru tanpa alasan membuat CI gagal.

## Penyimpanan & backup (MASVS-STORAGE)

- `allowBackup="false"`, `dataExtractionRules`, dan
  `fullBackupContent` mengecualikan semua domain: pengaturan,
  kamus, riwayat papan klip, riwayat ucapan, riwayat notifikasi,
  dan kunci API model AI tidak ikut cadangan cloud, transfer antar
  perangkat, maupun backup ADB.
- Semua data aplikasi berada di penyimpanan privat aplikasi
  (`filesDir`, SharedPreferences). Tidak ada penulisan ke
  penyimpanan bersama/eksternal.
- Pencadangan manual tetap ada sebagai fitur pengguna: ekspor JSON
  ke berkas pilihan pengguna lewat pemilih berkas sistem. Kunci
  peka (`ai_api_key`, `clip_history`, `f3_speech_history`,
  `f3_notif_history`) dikecualikan dari ekspor dan tidak diterima
  dari impor — lihat `SecurityPolicy.kt`.
- Kunci API model AI disimpan di SharedPreferences privat aplikasi
  dan terlindungi aturan backup di atas. Ia hanya dikirim ke
  endpoint yang diatur pengguna sendiri, dan hanya lewat HTTPS.

## Data layar & jaringan (MASVS-NETWORK / PRIVACY)

- Isi layar yang dibaca layanan tidak disimpan dan tidak dikirim
  ke mana pun. Riwayat papan klip dan riwayat ucapan adalah fitur
  lokal atas pengaturan pengguna, tersimpan hanya di HP, dan ikut
  aturan backup di atas.
- Panggilan jaringan hanya dua, keduanya atas tindakan pengguna:
  1. Unduh model bahasa ML Kit saat pengguna memilih bahasa
     terjemahan; terjemahan dan OCR sendiri jalan di perangkat.
  2. Uji model AI: satu pesan uji yang ditulis pengguna dikirim ke
     endpoint OpenAI-compatible yang diatur pengguna sendiri.
     Endpoint wajib `https://` (ditegakkan `SecurityPolicy`), dan
     `usesCleartextTraffic="false"` mematikan HTTP polos.
- Tidak ada analitik, pelacak, atau iklan.

## Rahasia & rilis (MASVS-CODE / RESILIENCE)

- Pemindaian pola rahasia di CI: kunci privat, token GitHub/AWS/
  Slack/Google, kunci API model AI, dan rahasia tertulis di kode
  membuat build gagal.
- Kunci penandatanganan rilis hanya ada sebagai secret GitHub
  Actions; tidak pernah masuk repo. Sidik jari sertifikat APK
  diverifikasi di CI terhadap kunci PLA dan build gagal bila beda.
- Aplikasi tidak debuggable di rilis; R8 + shrinkResources aktif.

## Workflow GitHub Actions (rantai pasok build)

Mengacu dokumentasi resmi GitHub "Secure use of GitHub Actions".
Ditegakkan otomatis oleh `tools/security_check.py` di CI:

- **Semua action disematkan ke SHA commit penuh** (bukan tag
  bergerak seperti `@v5`), dengan komentar versi di sebelahnya.
  Tag bisa dipindah pemiliknya; SHA tidak. Action yang belum
  tersemat membuat build gagal.
- **Izin `GITHUB_TOKEN` seminimal mungkin**: bawaan
  `contents: read` di tingkat workflow dan job build. Satu-satunya
  job berizin `contents: write` adalah job rilis (menerbitkan
  GitHub Release), hanya berjalan pada push ke `main`, dan tidak
  menjalankan kode repo (tanpa checkout) — ia hanya mengunduh
  artefak hasil job build. Checkout di job build memakai
  `persist-credentials: false` karena job itu tidak pernah push.
- **Tidak ada pemicu `pull_request_target`/`workflow_run`** —
  keduanya menjalankan workflow dengan secret dari repo dasar,
  sehingga checkout kode fork di sana berarti menjalankan kode tak
  tepercaya dengan secret. Pemicu yang ada hanya `push` ke main,
  `pull_request` ke main (token read-only dan tanpa secret untuk
  fork), dan `workflow_dispatch`.
- **Konteks tak tepercaya tidak disisipkan ke perintah `run`**
  (judul PR, nama cabang, dan sejenisnya adalah vektor injeksi
  skrip). Nilai yang dibutuhkan skrip dilewatkan lewat `env` dan
  dikutip sebagai variabel shell. Pemeriksaan menolak `${{` di
  dalam blok `run`.
- **Secret hanya lewat `secrets` context ke `env`**, tidak dirujuk
  atau dicetak di dalam `run`, dan berkas keystore hasil dekode
  ditulis ke `RUNNER_TEMP` — tidak pernah masuk artefak. Path
  artefak yang memuat berkas kunci membuat build gagal.
- **Lockfile**: GitHub Actions sendiri tidak punya mekanisme
  lockfile — penyematan SHA di atas adalah penguncinya. Untuk
  dependensi Dart, `pubspec.lock` dikomit dan CI memakai
  `flutter pub get --enforce-lockfile`; distribusi Gradle
  diverifikasi checksum-nya lewat `distributionSha256Sum` di
  `gradle-wrapper.properties` (nilai dari berkas `.sha256` resmi
  di services.gradle.org). Keduanya ditegakkan daftar periksa CI.
  Dependensi Gradle (AndroidX/ML Kit) belum memakai
  verification-metadata/lockfile Gradle; kontrol yang berlaku
  untuknya adalah versi Flutter/Gradle yang ditetapkan persis
  dan sidik jari APK yang diverifikasi di CI.

## Distribusi

PLA Pembaca Layar sengaja **di luar** katalog PLA Store (keputusan
pemilik). Catatan rilis, bila ditulis, hanya memuat perubahan versi
itu sendiri, singkat, dengan pola "PLA Pembaca Layar update kali
ini: …" — tidak menumpuk catatan versi sebelumnya.
