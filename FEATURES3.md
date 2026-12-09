# 150 Fitur Baru Ronde 3

Satu fitur per baris, bernomor 1-150. Semua fitur ini BARU di luar
100 fitur dasar ronde 1 dan 200 menu ronde 2 (MENUS.md). Tiap fitur
satu berkas sendiri di lib/screens/features3/ dan mengendalikan
pengaturan nyata yang dipakai PlaScreenReaderService lewat
Features3.kt (kunci f3_*).

1. AturanAplikasi — Aturan per aplikasi: paket|cepat|nada|mode, pisah titik koma
2. AturanAplikasiHidup — Pakai aturan per aplikasi saat membaca
3. KecualiAplikasi — Paket aplikasi yang tidak dibacakan, pisah koma
4. CepatAplikasi — Kecepatan cadangan aplikasi tanpa aturan, persen
5. NadaAplikasi — Nada cadangan aplikasi tanpa aturan, persen
6. VolumeAplikasi — Volume cadangan aplikasi tanpa aturan, persen
7. ModeAplikasi — Mode baca cadangan aplikasi tanpa aturan
8. SuaraAplikasi — Konteks suara cadangan per aplikasi
9. BahasaAplikasi — Bahasa cadangan per aplikasi
10. KamusAplikasi — Kamus per aplikasi: paket|kata|bacaan, pisah titik koma
11. FokusAwalAplikasi — Label fokus awal per aplikasi: paket|label, pisah titik koma
12. UrutanAplikasi — Urutan baca cadangan per aplikasi
13. BacaOtp — Baca kode verifikasi dari notifikasi
14. OtpUlang — Kode verifikasi diucapkan sekian kali
15. OtpDigit — Kode verifikasi dibaca per digit
16. AturanNotif — Aturan notifikasi per aplikasi: paket|baca atau paket|lewati atau paket|diam, pisah titik koma
17. RingkasanNotif — Ringkasan notifikasi berkala diucapkan
18. RingkasanMenit — Jarak menit ringkasan notifikasi
19. NotifDiam — Paket notifikasi yang didiamkan, pisah koma
20. NotifLewati — Paket notifikasi yang dilewati, pisah koma
21. NotifJudulSaja — Notifikasi dibaca judulnya saja
22. NotifIsiSaja — Notifikasi dibaca isinya saja
23. NotifPengirim — Nama pengirim notifikasi dibacakan
24. NotifGrup — Nama grup obrolan pada notifikasi dibacakan
25. NotifPanjang — Batas karakter notifikasi yang dibaca
26. NotifKataKunci — Hanya notifikasi berisi kata kunci ini yang dibaca, pisah koma
27. NotifUlangSimpan — Notifikasi terakhir disimpan untuk dibaca ulang
28. SuaraKontak — Konteks suara per pengirim: nama|konteks, pisah titik koma
29. NotifPrioritas — Saring notifikasi menurut kata prioritas
30. NotifMalam — Notifikasi didiamkan pada jam profil malam
31. Fonetik — Eja huruf dengan alfabet fonetik alfa bravo
32. FonetikKapital — Fonetik menyebut kapital untuk huruf besar
33. TeleponGrup — Nomor telepon dikelompokkan sekian digit saat dibaca
34. AngkaRibuan — Angka besar dibaca kata ribuan jutaan lengkap
35. AngkaDesimal — Tanda desimal saat membaca angka
36. UangFormat — Format mata uang saat membaca
37. UangDesimal — Sen pada uang dibacakan
38. PersenDesimal — Desimal pada persen dibacakan
39. JedaKoma — Tingkat jeda koma saat membaca, 0 sampai 4
40. JedaTitik — Tingkat jeda titik saat membaca, 0 sampai 5
41. JedaBaris — Tingkat jeda baris baru saat membaca, 0 sampai 4
42. SingkatanLuas — Perluasan singkatan saat membaca
43. SingkatanTambah — Singkatan tambahan: singkat|panjang, pisah titik koma
44. EmojiLengkap — Emoji dibaca dengan nama lengkap
45. EmojiNada — Nada warna kulit emoji dibacakan
46. LewatiTautan — Tautan dilewati saat baca layar
47. TautanSingkat — Tautan panjang dibaca singkat
48. WaktuFormat — Format baca waktu
49. TanggalFormat — Format baca tanggal
50. AngkaRomawi — Angka romawi dibaca sebagai angka
51. PecahanKata — Pecahan dibaca dengan kata per
52. SatuanUkur — Satuan ukur ditulis lengkap saat membaca
53. HurufBesarKata — Kata huruf besar semua dieja per huruf
54. EjaCampuran — Kata campuran huruf dan angka dieja
55. UlangKataSama — Kata sama berurutan dibaca sekali
56. TandaKurungIsi — Isi dalam kurung dilewati saat membaca
57. KutipIsi — Isi kutipan dibacakan
58. UrlDomain — Tautan dibaca nama domainnya saja
59. SurelEja — Alamat surel dieja per bagian
60. NolAwal — Nol di awal angka dibacakan
61. PangkatKata — Tanda pangkat dibaca kata pangkat
62. SimbolBaca — Nama simbol buatan: simbol|nama, pisah titik koma
63. TandaiPosisi — Tandai posisi baca terakhir
64. LanjutPosisi — Lanjutkan baca dari posisi terakhir
65. CariLayar — Kata terakhir yang dicari di layar
66. CariLompat — Lompat ke kata hasil cari dalam teks fokus
67. HitungFokus — Jumlah kata dan karakter teks fokus diumumkan
68. PosisiElemen — Format baca posisi elemen
69. UrutanBaca — Urutan baca layar
70. ModeArtikel — Mode artikel untuk halaman web
71. ModeTabel — Mode baca tabel
72. TabelKepala — Kepala tabel dibacakan pada tiap sel
73. BarisGulir — Jumlah baris tiap gulir
74. CepatGulir — Jeda milidetik antar gulir saat baca layar
75. GulirHalus — Gulir bertahap saat baca layar
76. FokusAwal — Fokus awal saat jendela berubah
77. LewatiIklan — Elemen iklan dilewati saat navigasi
78. LewatiGambar — Gambar tanpa label dilewati saat navigasi
79. BacaTersembunyi — Elemen tersembunyi ikut dibaca
80. UlangBaris — Baris yang sama dibaca ulang saat fokus kembali
81. JedaElemen — Tingkat jeda antar elemen saat baca layar
82. BacaDariFokus — Baca layar mulai dari fokus
83. BerhentiTautan — Baca layar berhenti saat menemukan tautan
84. RingkasDaftar — Daftar panjang dibaca ringkas
85. JumlahDaftar — Batas item daftar yang dibaca
86. BacaKode — Teks kode dibaca dengan nama simbol
87. HurufPerKata — Kata lebih panjang dari sekian huruf dieja, 0 mati
88. KalimatMaks — Batas kalimat tiap bacaan, 0 tanpa batas
89. ArahBaca — Arah baca layar
90. SorotKata — Kata yang dicari ditandai dalam ucapan
91. BacaUlangOtomatis — Fokus yang sama dibaca ulang sesudah jeda
92. JedaUlang — Jeda detik baca ulang otomatis
93. IngatBaterai — Pengingat baterai bersuara pada ambang
94. AmbangBaterai — Ambang persen pengingat baterai
95. CasPenuh — Pengingat charger penuh bersuara
96. AmbangPenuh — Ambang persen baterai penuh
97. BateraiUlang — Jeda menit pengingat baterai diulang
98. ModeSaku — Mode saku: ucapan ditahan saat dekat sensor
99. SakuSensor — Mode saku memakai sensor kedekatan
100. KunciGestur — Kunci gestur pembaca layar
101. KunciKode — Kode buka kunci gestur, angka
102. VolumeUmum — Umumkan perubahan volume
103. DeringUmum — Umumkan perubahan mode dering
104. PutarLayar — Umumkan putaran layar
105. JaringanUmum — Umumkan perubahan jaringan
106. HeadsetUmum — Umumkan headset tersambung dan dicabut
107. ProfilJam — Profil otomatis menurut jam
108. ProfilMulai — Jam mulai profil malam
109. ProfilSelesai — Jam selesai profil malam
110. ProfilCepat — Kecepatan pada profil malam, persen
111. ProfilVolume — Volume pada profil malam, persen
112. DndHidup — Mode jangan ganggu terjadwal
113. DndMulai — Jam mulai jangan ganggu
114. DndSelesai — Jam selesai jangan ganggu
115. DndNotif — Jangan ganggu menahan notifikasi
116. DndPenting — Paket yang tetap dibaca saat jangan ganggu, pisah koma
117. ProfilAplikasiOtomatis — Profil otomatis menurut aplikasi terdepan
118. JadwalBaca — Jadwal baca ringkasan berkala
119. JadwalMenit — Jarak menit jadwal baca ringkasan
120. ProfilNama — Nama profil aktif buatan pengguna
121. SenyapAkhirPekan — Akhir pekan notifikasi didiamkan
122. BisuLayarMati — Ucapan ditahan saat layar mati
123. CepatIndonesia — Kecepatan teks bahasa Indonesia, persen
124. CepatInggris — Kecepatan teks bahasa Inggris, persen
125. CepatCampur — Kecepatan teks campuran, persen
126. DeteksiBahasa — Deteksi bahasa teks saat membaca
127. KamusPrioritas — Urutan kamus umum dan kamus per aplikasi
128. NadaIndonesia — Nada teks bahasa Indonesia, persen
129. NadaInggris — Nada teks bahasa Inggris, persen
130. EjaInggris — Ejaan bahasa Inggris memakai fonetik Inggris
131. AngkaInggris — Angka pada teks Inggris dibaca kata Inggris
132. CampurSuara — Teks campuran memakai konteks suara obrolan
133. SingkatanInggris — Singkatan bahasa Inggris diperluas
134. IstilahAsing — Istilah asing buatan: kata|bacaan, pisah titik koma
135. KapitalBahasa — Nama bahasa teks diumumkan sebelum membaca
136. HurufArab — Huruf arab dibaca nama hurufnya
137. HurufLatinEja — Kata latin panjang dieja
138. TandaAksen — Huruf beraksen dibaca dengan nama aksen
139. RiwayatUcapan — Jumlah riwayat ucapan terakhir disimpan
140. RiwayatSimpan — Riwayat ucapan terakhir disimpan
141. SalinRiwayat — Ucapan terakhir ikut masuk riwayat papan klip
142. TandaiWaktu — Tanda posisi baca menyimpan jam
143. CariRiwayat — Kata cari terakhir pada riwayat ucapan
144. HitungUcapan — Jumlah kata ucapan diumumkan sesudah membaca
145. BatasRiwayatNotif — Riwayat notifikasi terakhir disimpan sekian
146. NotifSimpan — Notifikasi terakhir disimpan untuk dibaca ulang
147. UlangNotifGestur — Gestur baca ulang memakai notifikasi terakhir
148. PosisiSimpanOtomatis — Posisi baca disimpan otomatis tiap elemen
149. PulihPosisi — Posisi baca dipulihkan saat layanan mulai
150. RingkasHarian — Ringkasan harian ucapan dan notifikasi dibuat
