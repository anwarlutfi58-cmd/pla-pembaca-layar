# Referensi Ronde 5 — Perilaku Dasar Pembaca Layar

Dokumen ini mencatat sumber rujukan yang dipelajari SEBELUM kode
Ronde 5 diubah, dan pola apa yang diambil dari tiap sumber untuk
cacat nomor berapa. Semua sumber terbuka / dokumentasi resmi.

## 1. Dokumentasi resmi Android — AccessibilityService (developer.android.com)

Sumber: halaman referensi `android.accessibilityservice.AccessibilityService`
dan `AccessibilityServiceInfo` / `AccessibilityServiceInfoCompat`.

Pola yang diambil:

- **Jelajah sentuh (cacat 2):** mode jelajah sentuh hanya aktif
  bila layanan menyatakan kemampuan
  `canRequestTouchExplorationMode="true"` di metadata DAN meminta
  `FLAG_REQUEST_TOUCH_EXPLORATION_MODE`. Dalam mode ini satu jari
  yang bergerak di layar berperilaku seperti penunjuk yang melayang
  (hover) di atas antarmuka, dan sistem mengirim peristiwa
  `TYPE_VIEW_HOVER_ENTER` / `TYPE_VIEW_HOVER_EXIT` serta gestur ke
  layanan. Jenis peristiwa yang tidak didaftarkan di
  `accessibilityEventTypes` tidak dikirim ke layanan — jadi hover
  dan fokus aksesibilitas WAJIB didaftarkan eksplisit.
- **Jendela aktif (cacat 3):** jendela aktif didefinisikan sistem
  dari peristiwa terakhir bertipe `TYPE_WINDOW_STATE_CHANGED`,
  `TYPE_VIEW_HOVER_ENTER`, atau `TYPE_VIEW_HOVER_EXIT`; sumber
  peristiwa (`AccessibilityEvent.getSource()`) adalah pintu masuk
  isi jendela itu. Artinya fokus awal jendela baru bisa — dan
  harus — diumumkan dari peristiwa itu sendiri, bukan menunggu
  daftar elemen dibangun ulang. `notificationTimeout` adalah jeda
  minimum antar peristiwa sejenis; nilai besar menunda pengumuman,
  jadi untuk pengumuman jendela dipakai 0.
- **Aksi global (cacat 4):** tombol sistem dijalankan lewat
  `performGlobalAction()` dengan konstanta resmi
  `GLOBAL_ACTION_BACK` (1), `GLOBAL_ACTION_HOME` (2),
  `GLOBAL_ACTION_RECENTS` (3), `GLOBAL_ACTION_NOTIFICATIONS` (4),
  `GLOBAL_ACTION_QUICK_SETTINGS` (5), `GLOBAL_ACTION_POWER_DIALOG`
  (6), `GLOBAL_ACTION_LOCK_SCREEN` (8),
  `GLOBAL_ACTION_TAKE_SCREENSHOT` (9). Jendela lain selain jendela
  aktif (termasuk bilah navigasi SystemUI) hanya terjangkau bila
  layanan meminta `FLAG_RETRIEVE_INTERACTIVE_WINDOWS` dan membaca
  semua jendela (`getWindows()`), bukan hanya
  `getRootInActiveWindow()`.
- **Siklus hidup (cacat 5):** sistem memanggil
  `onServiceConnected()` sesudah mengikat layanan, dan
  `onUnbind()` saat layanan dimatikan pengguna dari Pengaturan —
  `onUnbind()` adalah jalur terakhir yang masih hidup sebelum
  `onDestroy()`, jadi pengumuman mati diucapkan di sana sementara
  mesin TTS milik layanan sendiri belum dimatikan.

## 2. Kode sumber terbuka TalkBack / AOSP (Google)

Sumber: AOSP `frameworks/base/services/accessibility` —
`TouchExplorer` (strategi jelajah sentuh sistem yang dipakai
TalkBack) dan halaman Bantuan Aksesibilitas Android resmi
"Traversal order" (support.google.com/accessibility).

Pola yang diambil:

- **Arah (cacat 1):** usap kanan = elemen BERIKUTNYA, usap kiri =
  elemen SEBELUMNYA dalam urutan baca; urutan lintasan (traversal)
  harus mengikuti urutan visual di layar (atas ke bawah, lalu kiri
  ke kanan untuk bahasa kiri-ke-kanan), BUKAN urutan mentah
  hierarki tampilan. TalkBack menentukan fokus dari elemen yang
  benar-benar difokuskan sistem, jadi pembaca layar harus
  menyinkronkan indeks fokus internalnya setiap ada peristiwa
  fokus/hover — kalau tidak, usap berikutnya berangkat dari posisi
  basi dan terasa berjalan mundur.
- **Jelajah sentuh (cacat 2):** model interaksi TouchExplorer:
  (1) satu jari bergerak pelan = jelajah sentuh — elemen di bawah
  jari diberi fokus aksesibilitas dan dibacakan; (2) satu jari
  bergerak cepat = gestur; (3) ketuk ganda = aktifkan elemen yang
  sedang berfokus aksesibilitas. Jadi pengaktifan ketuk ganda
  harus mengklik elemen yang difokuskan sistem / terakhir dijelajahi
  jari, bukan elemen lain dari daftar internal (cacat 4: tombol
  bilah navigasi tidak bereaksi karena yang diklik daftar internal
  jendela aplikasi, padahal jari menjelajahi jendela SystemUI).
- **Sentuhan tidak boleh ditelan jendela lain:** jendela overlay
  aksesibilitas TalkBack hanya menampung kontrolnya sendiri dan
  tidak menutupi area bilah navigasi; overlay kita diperiksa
  terhadap pola ini (posisi tepi tengah, ukuran sekadar isi, bukan
  layar penuh).

## 3. Perilaku CSR / Jieshuo yang terdokumentasi publik

Sumber: Accessible Android (accessibleandroid.com) — artikel
"Tapping to Move Focus and Passthrough Mode in Jieshuo Screen
Reader" dan "How to customize granularities in Jieshuo Screen
Reader".

Pola yang diambil:

- **Arah konsisten di semua skema (cacat 1):** pada skema yang
  memakai kiri/kanan untuk item, usap kanan selalu berarti
  berikutnya dan kiri selalu sebelumnya; skema lain menukar SUMBU
  (atas/bawah untuk item), bukan menukar MAKNA maju/mundur. Ini
  mengunci aturan kita: menukar sumbu ("Balik gerakan") tidak
  boleh membalik tanda maju/mundur.
- **Jelajah sentuh adalah jalur terpisah dari gestur (cacat 2):**
  mode yang mematikan jelajah sentuh ("Tapping to Move Focus" /
  dulu "Disallow Screen Exploration") adalah pilihan eksplisit
  pengguna, bukan keadaan bawaan — bawaan CSR adalah menjelajah
  dengan jari sambil mendengar elemen di bawah jari. Jadi jalur
  hover kita tidak boleh diam secara bawaan.

## Peta penerapan

| Cacat | Pola rujukan | Penerapan di kode |
|---|---|---|
| 1 arah terbalik | TalkBack traversal = urutan visual; sinkron fokus sistem | `ReadingOrder` (urut visual baris), `FocusMovement` (tanda delta), sinkron `focusIndex` pada peristiwa fokus/hover, uji berlapis `Round5DirectionTest` |
| 2 jelajah sentuh | Dokumentasi FLAG/canRequestTouchExploration + TouchExplorer hover | Daftarkan hover di XML + `setServiceInfo`, `HOVER_ENTER` memberi fokus aksesibilitas + membacakan + menyinkronkan indeks |
| 3 lambat pindah halaman | `getSource()` peristiwa window-state adalah pintu isi jendela | Umumkan dari `event.source` seketika di penangan peristiwa; `notificationTimeout` 0; daftar menyusul di latar |
| 4 tombol bawah mati | `performGlobalAction` + `getWindows()` + klik target fokus sistem | `GlobalActionMap`, pengumpulan semua jendela, `ActivationTarget` (fokus sistem > jelajahan jari > daftar) |
| 5 ucapan nyala/mati | `onServiceConnected` / `onUnbind` jalur terakhir hidup | `LifecycleSpeech` (teks persis), nyala hanya satu kalimat, mati diucapkan di `onUnbind` dan penundaan pematian TTS di `onDestroy` |
