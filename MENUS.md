# 200 Menu Ronde 2

Satu menu per baris, satu nama per menu, tiap menu satu berkas
sendiri di lib/screens/menu200/ dan mengendalikan pengaturan nyata
yang dipakai PlaScreenReaderService lewat Menu200.kt.

1. Atas
2. Bawah
3. Kiri
4. Kanan
5. KiriKanan
6. KananKiri
7. AtasBawah
8. BawahAtas
9. KiriAtas
10. KiriBawah
11. KananAtas
12. KananBawah
13. AtasKiri
14. AtasKanan
15. BawahKiri
16. BawahKanan
17. Ganda
18. Default
19. Karakter
20. Kata
21. Paragraf
22. Salin
23. Terjemahan
24. Kalimat
25. Baris
26. Judul
27. Tautan
28. Tombol
29. Daftar
30. Kontrol
31. Gamelan
32. Ketuk
33. Melodi
34. Campuran
35. AtasSuara
36. BawahSuara
37. KiriSuara
38. KananSuara
39. LanjutSuara
40. BalikSuara
41. PilihSuara
42. TekanSuara
43. SalahSuara
44. KembaliSuara
45. NotifSuara
46. FokusSuara
47. GuliratasSuara
48. GulirbawahSuara
49. HalamanSuara
50. DialogSuara
51. SalinbunyiSuara
52. TempelSuara
53. KerasSuara
54. PelanSuara
55. MulaiSuara
56. BerhentiSuara
57. CasmasukSuara
58. CascabutSuara
59. BateraiSuara
60. PapanSuara
61. GesturSuara
62. TerjemahSuara
63. AtasBunyi
64. BawahBunyi
65. KiriBunyi
66. KananBunyi
67. LanjutBunyi
68. BalikBunyi
69. PilihBunyi
70. TekanBunyi
71. SalahBunyi
72. KembaliBunyi
73. NotifBunyi
74. FokusBunyi
75. GuliratasBunyi
76. GulirbawahBunyi
77. HalamanBunyi
78. DialogBunyi
79. SalinbunyiBunyi
80. TempelBunyi
81. KerasBunyi
82. PelanBunyi
83. MulaiBunyi
84. BerhentiBunyi
85. CasmasukBunyi
86. CascabutBunyi
87. BateraiBunyi
88. PapanBunyi
89. GesturBunyi
90. TerjemahBunyi
91. GetarGeser
92. GetarPilih
93. GetarKembali
94. GetarSalah
95. GetarNotif
96. GetarFokus
97. GetarKlik
98. GetarTekan
99. GetarGulir
100. GetarJendela
101. Kapital
102. Tandabaca
103. Angka
104. Uang
105. Persen
106. Url
107. Surel
108. Tagar
109. Sebut
110. Kurung
111. Kutip
112. Miring
113. Titik
114. Koma
115. Singkatan
116. Emojinama
117. Emojihapus
118. Telepon
119. Tanggalucap
120. Jamucap
121. Barisbaru
122. Spasi
123. Panjang
124. Ulangi
125. CepatUtama
126. NadaUtama
127. VolumeUtama
128. CepatNotif
129. NadaNotif
130. VolumeNotif
131. CepatObrolan
132. NadaObrolan
133. VolumeObrolan
134. CepatPanggilan
135. NadaPanggilan
136. VolumePanggilan
137. CepatJudul
138. NadaJudul
139. VolumeJudul
140. CepatDaftar
141. NadaDaftar
142. VolumeDaftar
143. Posisi
144. Jumlah
145. Peran
146. Centang
147. Terpilih
148. Terbuka
149. Aktifinfo
150. Fokusinfo
151. Klikinfo
152. Tekaninfo
153. Gulirinfo
154. Editinfo
155. Sandiinfo
156. Tingkat
157. Koleksi
158. Barisinfo
159. Kolominfo
160. Petunjukinfo
161. Salahinfo
162. Idinfo
163. Jendela
164. Konten
165. Gulir
166. Fokus
167. Klik
168. Tekan
169. Tulis
170. Pesan
171. Panggilan
172. Sistem
173. Media
174. Promosi
175. Sosial
176. Berita
177. Belanja
178. Bank
179. Baterai
180. Cas
181. Waktu
182. Paket
183. Salinklip
184. Salinlayar
185. Ucapakhir
186. Ejaakhir
187. Ulangakhir
188. Tempel
189. Potong
190. Bersihklip
191. Layarjudul
192. Layartautan
193. Layartombol
194. Layardaftar
195. Layarkontrol
196. Layargambar
197. Layartext
198. Layarsaklar
199. Layartab
200. Layarbilah

## Tema suara (grup)

Satu grup = peta lengkap 28 kejadian -> berkas. Berkas grup di
res/raw berawalan snd_<grup>_<kejadian>.ogg.

Grup gamelan:
- up: snd_gamelan_up.ogg (alat gong)
- down: snd_gamelan_down.ogg (alat bonang)
- left: snd_gamelan_left.ogg (alat kenong)
- right: snd_gamelan_right.ogg (alat kethuk)
- next: snd_gamelan_next.ogg (alat kempyang)
- prev: snd_gamelan_prev.ogg (alat gambang)
- select: snd_gamelan_select.ogg (alat gender)
- longpress: snd_gamelan_longpress.ogg (alat saron)
- error: snd_gamelan_error.ogg (alat kendang)
- back: snd_gamelan_back.ogg (alat ketipung)
- notify: snd_gamelan_notify.ogg (alat ciblon)
- focus: snd_gamelan_focus.ogg (alat kempul)
- scrollup: snd_gamelan_scrollup.ogg (alat demung)
- scrolldown: snd_gamelan_scrolldown.ogg (alat selentem)
- pagescroll: snd_gamelan_pagescroll.ogg (alat peking)
- dialog: snd_gamelan_dialog.ogg (alat kecrek)
- copy: snd_gamelan_copy.ogg (alat bende)
- paste: snd_gamelan_paste.ogg (alat jenglong)
- volup: snd_gamelan_volup.ogg (alat kecapi)
- voldown: snd_gamelan_voldown.ogg (alat rincik)
- start: snd_gamelan_start.ogg (alat suling)
- stop: snd_gamelan_stop.ogg (alat rebab)
- charge: snd_gamelan_charge.ogg (alat terompet)
- uncharge: snd_gamelan_uncharge.ogg (alat angklung)
- batterylow: snd_gamelan_batterylow.ogg (alat lonceng)
- keyboard: snd_gamelan_keyboard.ogg (alat gangsa)
- gesture: snd_gamelan_gesture.ogg (alat talempong)
- translate: snd_gamelan_translate.ogg (alat sasando)

Grup ketuk:
- up: snd_ketuk_up.ogg (alat ketipung)
- down: snd_ketuk_down.ogg (alat gambang)
- left: snd_ketuk_left.ogg (alat terompet)
- right: snd_ketuk_right.ogg (alat kendang)
- next: snd_ketuk_next.ogg (alat saron)
- prev: snd_ketuk_prev.ogg (alat talempong)
- select: snd_ketuk_select.ogg (alat peking)
- longpress: snd_ketuk_longpress.ogg (alat rincik)
- error: snd_ketuk_error.ogg (alat sasando)
- back: snd_ketuk_back.ogg (alat lonceng)
- notify: snd_ketuk_notify.ogg (alat selentem)
- focus: snd_ketuk_focus.ogg (alat gangsa)
- scrollup: snd_ketuk_scrollup.ogg (alat kecrek)
- scrolldown: snd_ketuk_scrolldown.ogg (alat rebab)
- pagescroll: snd_ketuk_pagescroll.ogg (alat gong)
- dialog: snd_ketuk_dialog.ogg (alat gender)
- copy: snd_ketuk_copy.ogg (alat bende)
- paste: snd_ketuk_paste.ogg (alat angklung)
- volup: snd_ketuk_volup.ogg (alat kecapi)
- voldown: snd_ketuk_voldown.ogg (alat kempul)
- start: snd_ketuk_start.ogg (alat kethuk)
- stop: snd_ketuk_stop.ogg (alat jenglong)
- charge: snd_ketuk_charge.ogg (alat kenong)
- uncharge: snd_ketuk_uncharge.ogg (alat bonang)
- batterylow: snd_ketuk_batterylow.ogg (alat suling)
- keyboard: snd_ketuk_keyboard.ogg (alat demung)
- gesture: snd_ketuk_gesture.ogg (alat kempyang)
- translate: snd_ketuk_translate.ogg (alat ciblon)

Grup melodi:
- up: snd_melodi_up.ogg (alat kethuk)
- down: snd_melodi_down.ogg (alat rincik)
- left: snd_melodi_left.ogg (alat kempyang)
- right: snd_melodi_right.ogg (alat peking)
- next: snd_melodi_next.ogg (alat kempul)
- prev: snd_melodi_prev.ogg (alat kendang)
- select: snd_melodi_select.ogg (alat ciblon)
- longpress: snd_melodi_longpress.ogg (alat kenong)
- error: snd_melodi_error.ogg (alat bonang)
- back: snd_melodi_back.ogg (alat angklung)
- notify: snd_melodi_notify.ogg (alat gangsa)
- focus: snd_melodi_focus.ogg (alat jenglong)
- scrollup: snd_melodi_scrollup.ogg (alat lonceng)
- scrolldown: snd_melodi_scrolldown.ogg (alat gong)
- pagescroll: snd_melodi_pagescroll.ogg (alat demung)
- dialog: snd_melodi_dialog.ogg (alat saron)
- copy: snd_melodi_copy.ogg (alat kecapi)
- paste: snd_melodi_paste.ogg (alat sasando)
- volup: snd_melodi_volup.ogg (alat bende)
- voldown: snd_melodi_voldown.ogg (alat rebab)
- start: snd_melodi_start.ogg (alat gender)
- stop: snd_melodi_stop.ogg (alat kecrek)
- charge: snd_melodi_charge.ogg (alat ketipung)
- uncharge: snd_melodi_uncharge.ogg (alat suling)
- batterylow: snd_melodi_batterylow.ogg (alat talempong)
- keyboard: snd_melodi_keyboard.ogg (alat terompet)
- gesture: snd_melodi_gesture.ogg (alat selentem)
- translate: snd_melodi_translate.ogg (alat gambang)

Grup campuran:
- up: snd_campuran_up.ogg (alat kecapi)
- down: snd_campuran_down.ogg (alat bende)
- left: snd_campuran_left.ogg (alat ciblon)
- right: snd_campuran_right.ogg (alat rebab)
- next: snd_campuran_next.ogg (alat sasando)
- prev: snd_campuran_prev.ogg (alat gender)
- select: snd_campuran_select.ogg (alat gambang)
- longpress: snd_campuran_longpress.ogg (alat kempul)
- error: snd_campuran_error.ogg (alat peking)
- back: snd_campuran_back.ogg (alat ketipung)
- notify: snd_campuran_notify.ogg (alat lonceng)
- focus: snd_campuran_focus.ogg (alat demung)
- scrollup: snd_campuran_scrollup.ogg (alat rincik)
- scrolldown: snd_campuran_scrolldown.ogg (alat kecrek)
- pagescroll: snd_campuran_pagescroll.ogg (alat gangsa)
- dialog: snd_campuran_dialog.ogg (alat bonang)
- copy: snd_campuran_copy.ogg (alat selentem)
- paste: snd_campuran_paste.ogg (alat kenong)
- volup: snd_campuran_volup.ogg (alat jenglong)
- voldown: snd_campuran_voldown.ogg (alat talempong)
- start: snd_campuran_start.ogg (alat kempyang)
- stop: snd_campuran_stop.ogg (alat terompet)
- charge: snd_campuran_charge.ogg (alat saron)
- uncharge: snd_campuran_uncharge.ogg (alat kendang)
- batterylow: snd_campuran_batterylow.ogg (alat angklung)
- keyboard: snd_campuran_keyboard.ogg (alat gong)
- gesture: snd_campuran_gesture.ogg (alat kethuk)
- translate: snd_campuran_translate.ogg (alat suling)

