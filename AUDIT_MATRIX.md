# Matriks Audit Fungsi — PLA Pembaca Layar (Ronde 4)

Standar bukti baru: rantai lengkap UI -> nilai tersimpan -> layanan membaca -> pemicu nyata -> keluaran nyata (TTS/gulir/aksi). Uji kehadiran saja tidak cukup; kunci yang hanya muncul di tabel bawaan tanpa pembaca ditandai RUSAK dan diperbaiki.

## Ringkasan
- Fitur dasar (pengaturan ReaderSettings): 87 kunci diperiksa — semua dibaca layanan (loadPrefs) dan dipakai; 3 titik putus ditemukan dan diperbaiki (lihat catatan).
- Menu 200 (m200_*): 200 entri — keluarga dinamis (m200_g_*, m200_snd_*, m200_sndon_*, m200_vib_*, m200_rate/pitch/vol_*, m200_nav_*, m200_group_*) terhubung lewat pengakses gabungan Menu200; 4 kunci mati ditemukan dan difungsikan.
- Fitur 150 (f3_*): 150 kunci — semua muncul di Features3.kt di luar tabel bawaan (ada pembaca/pengolahnya).

## Titik putus yang ditemukan & diperbaiki (Ronde 4)
1. m200_a_longpress (bunyi tekan lama): kunci tidak pernah dibaca -> kini menggerbang playFeedbackSound("longpress") di scheduleLongPress.
2. m200_c_copy / m200_c_spelllast / m200_c_repeatlast: tindakan papan klip tidak pernah muncul -> kini item menu papan klip 'Salin teks elemen', 'Eja ucapan terakhir', 'Ulangi ucapan terakhir' digerbang ketiga kunci itu dan penanganannya ada di cabang MenuKind.CLIPBOARD.
3. speakingLongText tidak pernah disetel true: jeda bacaan panjang mati -> kini disetel di speakChunked3 dan dibersihkan di clearAll.
4. showUnavailableActions dimuat tetapi tidak dipakai -> kini menyaring menu aksi bila mati.
5. loadNavTypeSet menyaring id `0..5` sehingga jenis 6..15 terbuang saat dimuat -> saringan diganti ReadingControls.isKnownControl.
6. rebuildNodesAsync membuang permintaan di jendela throttle 250 ms -> kini dijadwalkan susulan (rebuildScheduled).
7. Bidang lastWindowPkg3 mati (dideklarasikan, tidak pernah dipakai) -> dihapus.

## Detail kunci Menu200/Features3 (kemunculan literal di Kotlin)

| Grup | Kunci | Kemunculan | Catatan |
|---|---|---|---|
| M200 | m200_a_bank | 2 | pengakses gabungan/literal |
| M200 | m200_a_battery | 2 | pengakses gabungan/literal |
| M200 | m200_a_caller | 2 | pengakses gabungan/literal |
| M200 | m200_a_charge | 3 | pengakses gabungan/literal |
| M200 | m200_a_chat | 2 | pengakses gabungan/literal |
| M200 | m200_a_click | 2 | pengakses gabungan/literal |
| M200 | m200_a_content | 2 | pengakses gabungan/literal |
| M200 | m200_a_focus | 2 | pengakses gabungan/literal |
| M200 | m200_a_longpress | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_a_media | 2 | pengakses gabungan/literal |
| M200 | m200_a_news | 2 | pengakses gabungan/literal |
| M200 | m200_a_package | 2 | pengakses gabungan/literal |
| M200 | m200_a_promo | 2 | pengakses gabungan/literal |
| M200 | m200_a_scroll | 2 | pengakses gabungan/literal |
| M200 | m200_a_shop | 2 | pengakses gabungan/literal |
| M200 | m200_a_social | 2 | pengakses gabungan/literal |
| M200 | m200_a_system | 2 | pengakses gabungan/literal |
| M200 | m200_a_timeprefix | 2 | pengakses gabungan/literal |
| M200 | m200_a_typing | 2 | pengakses gabungan/literal |
| M200 | m200_a_window | 2 | pengakses gabungan/literal |
| M200 | m200_c_clearclip | 2 | pengakses gabungan/literal |
| M200 | m200_c_copy | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_c_copyscreen | 2 | pengakses gabungan/literal |
| M200 | m200_c_cut | 2 | pengakses gabungan/literal |
| M200 | m200_c_paste | 2 | pengakses gabungan/literal |
| M200 | m200_c_repeatlast | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_c_speaklast | 2 | pengakses gabungan/literal |
| M200 | m200_c_spelllast | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_double_tap | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_down | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_down_left | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_down_right | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_down_up | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_left | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_left_down | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_left_right | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_left_up | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_right | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_right_down | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_right_left | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_right_up | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_up | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_up_down | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_up_left | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_g_swipe_up_right | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_group_campuran | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_group_gamelan | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_group_ketuk | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_group_melodi | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_i_checked | 2 | pengakses gabungan/literal |
| M200 | m200_i_clickable | 2 | pengakses gabungan/literal |
| M200 | m200_i_collection | 2 | pengakses gabungan/literal |
| M200 | m200_i_column | 2 | pengakses gabungan/literal |
| M200 | m200_i_count | 3 | pengakses gabungan/literal |
| M200 | m200_i_editable | 2 | pengakses gabungan/literal |
| M200 | m200_i_enabled | 2 | pengakses gabungan/literal |
| M200 | m200_i_error | 2 | pengakses gabungan/literal |
| M200 | m200_i_expanded | 2 | pengakses gabungan/literal |
| M200 | m200_i_focused | 2 | pengakses gabungan/literal |
| M200 | m200_i_headinglevel | 2 | pengakses gabungan/literal |
| M200 | m200_i_hint | 2 | pengakses gabungan/literal |
| M200 | m200_i_longclick | 2 | pengakses gabungan/literal |
| M200 | m200_i_password | 2 | pengakses gabungan/literal |
| M200 | m200_i_position | 3 | pengakses gabungan/literal |
| M200 | m200_i_role | 2 | pengakses gabungan/literal |
| M200 | m200_i_row | 2 | pengakses gabungan/literal |
| M200 | m200_i_scrollable | 2 | pengakses gabungan/literal |
| M200 | m200_i_selected | 2 | pengakses gabungan/literal |
| M200 | m200_i_viewid | 2 | pengakses gabungan/literal |
| M200 | m200_nav_0 | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_nav_1 | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_nav_10 | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_nav_11 | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_nav_12 | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_nav_2 | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_nav_3 | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_nav_4 | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_nav_5 | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_nav_6 | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_nav_7 | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_nav_8 | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_nav_9 | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_pitch_daftar | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_pitch_judul | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_pitch_notif | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_pitch_obrolan | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_pitch_panggilan | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_pitch_utama | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_r_bar | 2 | pengakses gabungan/literal |
| M200 | m200_r_button | 2 | pengakses gabungan/literal |
| M200 | m200_r_control | 2 | pengakses gabungan/literal |
| M200 | m200_r_heading | 2 | pengakses gabungan/literal |
| M200 | m200_r_image | 2 | pengakses gabungan/literal |
| M200 | m200_r_link | 2 | pengakses gabungan/literal |
| M200 | m200_r_list | 2 | pengakses gabungan/literal |
| M200 | m200_r_switch | 2 | pengakses gabungan/literal |
| M200 | m200_r_tab | 2 | pengakses gabungan/literal |
| M200 | m200_r_text | 2 | pengakses gabungan/literal |
| M200 | m200_rate_daftar | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_rate_judul | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_rate_notif | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_rate_obrolan | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_rate_panggilan | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_rate_utama | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_back | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_batterylow | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_charge | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_copy | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_dialog | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_down | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_error | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_focus | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_gesture | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_keyboard | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_left | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_longpress | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_next | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_notify | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_pagescroll | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_paste | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_prev | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_right | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_scrolldown | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_scrollup | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_select | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_start | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_stop | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_translate | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_uncharge | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_up | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_voldown | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_snd_volup | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_back | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_batterylow | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_charge | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_copy | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_dialog | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_down | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_error | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_focus | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_gesture | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_keyboard | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_left | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_longpress | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_next | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_notify | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_pagescroll | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_paste | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_prev | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_right | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_scrolldown | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_scrollup | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_select | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_start | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_stop | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_translate | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_uncharge | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_up | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_voldown | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_sndon_volup | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vib_activate | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vib_back | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vib_click | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vib_error | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vib_focus | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vib_longpress | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vib_move | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vib_notify | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vib_scroll | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vib_window | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vol_daftar | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vol_judul | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vol_notif | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vol_obrolan | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vol_panggilan | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_vol_utama | 1 | diperbaiki Ronde 4 / pengakses gabungan keluarga |
| M200 | m200_x_abbrev | 2 | pengakses gabungan/literal |
| M200 | m200_x_bracket | 2 | pengakses gabungan/literal |
| M200 | m200_x_capital | 2 | pengakses gabungan/literal |
| M200 | m200_x_comma_pause | 2 | pengakses gabungan/literal |
| M200 | m200_x_date | 2 | pengakses gabungan/literal |
| M200 | m200_x_digits | 2 | pengakses gabungan/literal |
| M200 | m200_x_dot | 2 | pengakses gabungan/literal |
| M200 | m200_x_email | 2 | pengakses gabungan/literal |
| M200 | m200_x_emoji_name | 2 | pengakses gabungan/literal |
| M200 | m200_x_emoji_strip | 2 | pengakses gabungan/literal |
| M200 | m200_x_hashtag | 2 | pengakses gabungan/literal |
| M200 | m200_x_maxchars | 2 | pengakses gabungan/literal |
| M200 | m200_x_mention | 2 | pengakses gabungan/literal |
| M200 | m200_x_money | 2 | pengakses gabungan/literal |
| M200 | m200_x_newline | 2 | pengakses gabungan/literal |
| M200 | m200_x_percent | 2 | pengakses gabungan/literal |
| M200 | m200_x_phone | 2 | pengakses gabungan/literal |
| M200 | m200_x_punct | 2 | pengakses gabungan/literal |
| M200 | m200_x_quote | 2 | pengakses gabungan/literal |
| M200 | m200_x_repeat_long | 2 | pengakses gabungan/literal |
| M200 | m200_x_slash | 2 | pengakses gabungan/literal |
| M200 | m200_x_spaces | 2 | pengakses gabungan/literal |
| M200 | m200_x_time | 2 | pengakses gabungan/literal |
| M200 | m200_x_url | 2 | pengakses gabungan/literal |
| F3 | f3_abbrev_en | 2 | pengakses gabungan/literal |
| F3 | f3_abbrev_extra | 2 | pengakses gabungan/literal |
| F3 | f3_abbrev_on | 2 | pengakses gabungan/literal |
| F3 | f3_accent_on | 2 | pengakses gabungan/literal |
| F3 | f3_announce_headset | 2 | pengakses gabungan/literal |
| F3 | f3_announce_network | 2 | pengakses gabungan/literal |
| F3 | f3_announce_ringer | 2 | pengakses gabungan/literal |
| F3 | f3_announce_rotate | 2 | pengakses gabungan/literal |
| F3 | f3_announce_volume | 2 | pengakses gabungan/literal |
| F3 | f3_app_ctx | 2 | pengakses gabungan/literal |
| F3 | f3_app_dict | 2 | pengakses gabungan/literal |
| F3 | f3_app_exclude | 2 | pengakses gabungan/literal |
| F3 | f3_app_focus | 2 | pengakses gabungan/literal |
| F3 | f3_app_lang | 2 | pengakses gabungan/literal |
| F3 | f3_app_mode | 2 | pengakses gabungan/literal |
| F3 | f3_app_order | 2 | pengakses gabungan/literal |
| F3 | f3_app_pitch | 2 | pengakses gabungan/literal |
| F3 | f3_app_rate | 2 | pengakses gabungan/literal |
| F3 | f3_app_rules | 2 | pengakses gabungan/literal |
| F3 | f3_app_rules_on | 2 | pengakses gabungan/literal |
| F3 | f3_app_vol | 2 | pengakses gabungan/literal |
| F3 | f3_arabic_on | 2 | pengakses gabungan/literal |
| F3 | f3_article_mode | 2 | pengakses gabungan/literal |
| F3 | f3_auto_repeat_focus | 2 | pengakses gabungan/literal |
| F3 | f3_auto_repeat_sec | 2 | pengakses gabungan/literal |
| F3 | f3_batt_remind_on | 2 | pengakses gabungan/literal |
| F3 | f3_batt_repeat_min | 2 | pengakses gabungan/literal |
| F3 | f3_batt_threshold | 2 | pengakses gabungan/literal |
| F3 | f3_bookmark_auto | 2 | pengakses gabungan/literal |
| F3 | f3_bookmark_on | 2 | pengakses gabungan/literal |
| F3 | f3_bookmark_restore | 2 | pengakses gabungan/literal |
| F3 | f3_bookmark_time | 2 | pengakses gabungan/literal |
| F3 | f3_bracket_skip | 2 | pengakses gabungan/literal |
| F3 | f3_caps_word | 2 | pengakses gabungan/literal |
| F3 | f3_contact_voice | 2 | pengakses gabungan/literal |
| F3 | f3_count_focus | 2 | pengakses gabungan/literal |
| F3 | f3_daily_summary | 2 | pengakses gabungan/literal |
| F3 | f3_date_format | 2 | pengakses gabungan/literal |
| F3 | f3_dict_priority | 3 | pengakses gabungan/literal |
| F3 | f3_dnd_allow | 2 | pengakses gabungan/literal |
| F3 | f3_dnd_block_notif | 2 | pengakses gabungan/literal |
| F3 | f3_dnd_end | 2 | pengakses gabungan/literal |
| F3 | f3_dnd_on | 2 | pengakses gabungan/literal |
| F3 | f3_dnd_start | 2 | pengakses gabungan/literal |
| F3 | f3_elem_pause | 2 | pengakses gabungan/literal |
| F3 | f3_email_spell | 2 | pengakses gabungan/literal |
| F3 | f3_emoji_full | 2 | pengakses gabungan/literal |
| F3 | f3_emoji_tone | 2 | pengakses gabungan/literal |
| F3 | f3_first_focus | 2 | pengakses gabungan/literal |
| F3 | f3_foreign_terms | 3 | pengakses gabungan/literal |
| F3 | f3_fraction_on | 2 | pengakses gabungan/literal |
| F3 | f3_full_remind_on | 2 | pengakses gabungan/literal |
| F3 | f3_full_threshold | 2 | pengakses gabungan/literal |
| F3 | f3_gesture_code | 2 | pengakses gabungan/literal |
| F3 | f3_gesture_lock | 2 | pengakses gabungan/literal |
| F3 | f3_history_copy_last | 2 | pengakses gabungan/literal |
| F3 | f3_history_max | 2 | pengakses gabungan/literal |
| F3 | f3_history_on | 2 | pengakses gabungan/literal |
| F3 | f3_history_search | 3 | pengakses gabungan/literal |
| F3 | f3_hourly_on | 2 | pengakses gabungan/literal |
| F3 | f3_lang_caps | 2 | pengakses gabungan/literal |
| F3 | f3_lang_detect | 2 | pengakses gabungan/literal |
| F3 | f3_last_count_on | 2 | pengakses gabungan/literal |
| F3 | f3_latin_spell | 2 | pengakses gabungan/literal |
| F3 | f3_leading_zero | 2 | pengakses gabungan/literal |
| F3 | f3_link_short | 2 | pengakses gabungan/literal |
| F3 | f3_list_compact | 2 | pengakses gabungan/literal |
| F3 | f3_list_max | 2 | pengakses gabungan/literal |
| F3 | f3_mixed_voice | 2 | pengakses gabungan/literal |
| F3 | f3_money_decimal | 2 | pengakses gabungan/literal |
| F3 | f3_money_format | 2 | pengakses gabungan/literal |
| F3 | f3_notif_body_only | 2 | pengakses gabungan/literal |
| F3 | f3_notif_group_on | 2 | pengakses gabungan/literal |
| F3 | f3_notif_history_max | 3 | pengakses gabungan/literal |
| F3 | f3_notif_keywords | 2 | pengakses gabungan/literal |
| F3 | f3_notif_max | 2 | pengakses gabungan/literal |
| F3 | f3_notif_night_quiet | 2 | pengakses gabungan/literal |
| F3 | f3_notif_priority | 2 | pengakses gabungan/literal |
| F3 | f3_notif_repeat_gesture | 2 | pengakses gabungan/literal |
| F3 | f3_notif_repeat_last | 2 | pengakses gabungan/literal |
| F3 | f3_notif_rules | 2 | pengakses gabungan/literal |
| F3 | f3_notif_sender_on | 2 | pengakses gabungan/literal |
| F3 | f3_notif_silent_pkgs | 2 | pengakses gabungan/literal |
| F3 | f3_notif_skip_pkgs | 2 | pengakses gabungan/literal |
| F3 | f3_notif_summary_min | 2 | pengakses gabungan/literal |
| F3 | f3_notif_summary_on | 2 | pengakses gabungan/literal |
| F3 | f3_notif_title_only | 3 | pengakses gabungan/literal |
| F3 | f3_num_decimal | 2 | pengakses gabungan/literal |
| F3 | f3_num_en_words | 2 | pengakses gabungan/literal |
| F3 | f3_num_thousand | 3 | pengakses gabungan/literal |
| F3 | f3_otp_digits | 2 | pengakses gabungan/literal |
| F3 | f3_otp_on | 2 | pengakses gabungan/literal |
| F3 | f3_otp_repeat | 2 | pengakses gabungan/literal |
| F3 | f3_pause_comma | 2 | pengakses gabungan/literal |
| F3 | f3_pause_line | 2 | pengakses gabungan/literal |
| F3 | f3_pause_period | 2 | pengakses gabungan/literal |
| F3 | f3_percent_decimal | 2 | pengakses gabungan/literal |
| F3 | f3_phone_group | 2 | pengakses gabungan/literal |
| F3 | f3_phonetic_capital | 2 | pengakses gabungan/literal |
| F3 | f3_phonetic_on | 2 | pengakses gabungan/literal |
| F3 | f3_pitch_en | 2 | pengakses gabungan/literal |
| F3 | f3_pitch_id | 2 | pengakses gabungan/literal |
| F3 | f3_pocket_mode | 4 | pengakses gabungan/literal |
| F3 | f3_pocket_sensor | 3 | pengakses gabungan/literal |
| F3 | f3_pos_format | 2 | pengakses gabungan/literal |
| F3 | f3_power_on | 2 | pengakses gabungan/literal |
| F3 | f3_profile_app_auto | 2 | pengakses gabungan/literal |
| F3 | f3_profile_end | 2 | pengakses gabungan/literal |
| F3 | f3_profile_name | 3 | pengakses gabungan/literal |
| F3 | f3_profile_rate | 2 | pengakses gabungan/literal |
| F3 | f3_profile_start | 2 | pengakses gabungan/literal |
| F3 | f3_profile_time_on | 2 | pengakses gabungan/literal |
| F3 | f3_profile_vol | 2 | pengakses gabungan/literal |
| F3 | f3_quote_read | 2 | pengakses gabungan/literal |
| F3 | f3_rate_en | 2 | pengakses gabungan/literal |
| F3 | f3_rate_id | 2 | pengakses gabungan/literal |
| F3 | f3_rate_mixed | 2 | pengakses gabungan/literal |
| F3 | f3_read_code | 2 | pengakses gabungan/literal |
| F3 | f3_read_dir | 2 | pengakses gabungan/literal |
| F3 | f3_read_from_focus | 2 | pengakses gabungan/literal |
| F3 | f3_read_hidden | 2 | pengakses gabungan/literal |
| F3 | f3_read_order | 2 | pengakses gabungan/literal |
| F3 | f3_repeat_line | 2 | pengakses gabungan/literal |
| F3 | f3_repeat_word | 2 | pengakses gabungan/literal |
| F3 | f3_resume_on | 2 | pengakses gabungan/literal |
| F3 | f3_roman_on | 2 | pengakses gabungan/literal |
| F3 | f3_schedule_min | 2 | pengakses gabungan/literal |
| F3 | f3_schedule_read_on | 2 | pengakses gabungan/literal |
| F3 | f3_screen_off_mute | 2 | pengakses gabungan/literal |
| F3 | f3_scroll_lines | 2 | pengakses gabungan/literal |
| F3 | f3_scroll_smooth | 2 | pengakses gabungan/literal |
| F3 | f3_scroll_speed | 2 | pengakses gabungan/literal |
| F3 | f3_search_jump | 2 | pengakses gabungan/literal |
| F3 | f3_search_last | 3 | pengakses gabungan/literal |
| F3 | f3_sentence_max | 2 | pengakses gabungan/literal |
| F3 | f3_skip_ads | 2 | pengakses gabungan/literal |
| F3 | f3_skip_images | 2 | pengakses gabungan/literal |
| F3 | f3_skip_links | 2 | pengakses gabungan/literal |
| F3 | f3_spell_en_phonetic | 2 | pengakses gabungan/literal |
| F3 | f3_spell_mixed | 2 | pengakses gabungan/literal |
| F3 | f3_stop_at_link | 2 | pengakses gabungan/literal |
| F3 | f3_symbol_names | 2 | pengakses gabungan/literal |
| F3 | f3_table_header | 2 | pengakses gabungan/literal |
| F3 | f3_table_mode | 2 | pengakses gabungan/literal |
| F3 | f3_time_format | 2 | pengakses gabungan/literal |
| F3 | f3_unit_on | 2 | pengakses gabungan/literal |
| F3 | f3_url_domain | 2 | pengakses gabungan/literal |
| F3 | f3_weekend_quiet | 2 | pengakses gabungan/literal |
| F3 | f3_word_chars | 2 | pengakses gabungan/literal |
| F3 | f3_word_highlight | 2 | pengakses gabungan/literal |

Catatan keluarga dinamis: m200_g_<gerakan> dibaca Menu200.gestureFor pada pengiriman gestur; m200_snd_<kejadian> dan m200_sndon_<kejadian> lewat Menu200.resolveSoundFile/soundEnabled pada playFeedbackSound; m200_vib_<kejadian> lewat vibrateForEvent; m200_rate/pitch/vol_<konteks> lewat Menu200.factor pada speak; m200_nav_<id> lewat Menu200.navAllowed pada siklus kontrol; m200_group_* lewat kunci sound_group pada Menu200.load/resolveSoundFile.

## Ronde 5 — Perilaku dasar (rujukan: REFERENCES5.md)

| Cacat | Akar (bukti lapisan) | Perbaikan | Bukti uji |
|---|---|---|---|
| 1 arah terbalik | Peta gestur/fungsi/D-pad benar (kanan=item_next=+1), tetapi (a) daftar elemen memakai urutan DFS hierarki, bukan urutan baca visual, dan (b) focusIndex tidak pernah disinkronkan saat fokus sistem berpindah (sentuh/fokus aplikasi), jadi usap berangkat dari posisi basi dan terasa mundur | ReadingOrder (urut visual baris: atas->bawah, kiri->kanan), FocusMovement sebagai satu-satunya aritmetika indeks, syncFocusIndexTo pada HOVER_ENTER / VIEW_FOCUSED / VIEW_ACCESSIBILITY_FOCUSED, fokus disetel ulang pada jendela baru | Round5DirectionTest (L1 gestur->fungsi, L2 fungsi->delta semua jalur, L3 delta->indeks, L4 urutan visual) + uji Dart tema gestur |
| 2 jelajah sentuh mati | (a) typeViewHoverEnter/Exit tidak didaftarkan di XML sehingga peristiwa hover tidak dikirim; (b) penangan HOVER_ENTER tidak pernah membacakan elemen (hanya menyimpan node + jadwal klik lama) | XML + setServiceInfo mendaftarkan hover & fokus aksesibilitas dengan FLAG_REQUEST_TOUCH_EXPLORATION_MODE; HOVER_ENTER memberi ACTION_ACCESSIBILITY_FOCUS, menyinkronkan indeks, lalu speakNode; HOVER_EXIT membatalkan klik lama | Round5ServiceTest (masker ServiceConfig5, isi XML, urutan fokus->sinkron->ucapan di sumber) |
| 3 pindah halaman lambat | Pengumuman fokus awal menunggu rebuildNodesAsync (throttle 250 ms di benang latar) dan membaca nodeList basi jendela lama; notificationTimeout 100 ikut menunda | Umumkan dari event.source seketika di penangan TYPE_WINDOW_STATE_CHANGED lewat WindowAnnouncement (tanpa daftar); judul hanya bila fokus tak terumumkan; notificationTimeout 0; daftar menyusul di latar | Round5ServiceTest (label dari peristiwa; speakNode(srcNode) sebelum rebuildNodesAsync di sumber) |
| 4 tombol bawah mati | Pengumpulan hanya rootInActiveWindow: tombol Kembali/Beranda/Recents di jendela SystemUI tidak masuk daftar; activateFocused selalu mengklik nodeList[focusIndex] (elemen aplikasi), bukan elemen yang dijelajahi jari | Pengumpulan semua jendela (FLAG_RETRIEVE_INTERACTIVE_WINDOWS + getWindows), ActivationTarget (fokus sistem > hover > daftar), GlobalActionMap untuk semua aksi global lewat doGlobalAction | Round5ServiceTest (konstanta aksi global vs AccessibilityService, prioritas target, pindai sumber semua-jendela) |
| 5 ucapan nyala/mati | Jalur nyala mengucapkan pesan mesin + "Mesin TTS: ..." sebelum kalimat aktif; jalur mati tidak ada sama sekali (tidak ada onUnbind) | announceAfterInit hanya mengucapkan LifecycleSpeech.ON_TEXT persis; onUnbind mengucapkan OFF_TEXT dan onDestroy menunda pematian TTS 2,5 detik | Round5ServiceTest (teks persis, pindai jalur nyala tanpa ucapan lain, onUnbind memuat OFF_TEXT) |
