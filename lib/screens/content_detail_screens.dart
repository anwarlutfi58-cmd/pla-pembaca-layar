import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

part 'hints_screen.dart';
part 'list_settings_screen.dart';
part 'label_pronunciation_screen.dart';
part 'changed_content_screen.dart';
part 'auto_read_screen.dart';
part 'screen_condition_screen.dart';
part 'call_pronunciation_screen.dart';
part 'dictionary_screen.dart';
part 'content_filter_screen.dart';
part 'focus_content_screen.dart';
part 'translation_screen.dart';

/// Layar "Pengaturan petunjuk": bacakan petunjuk penggunaan elemen
/// dan keluasan bacaan.

/// Layar "Pengaturan daftar": cara membacakan daftar dan berpindah
/// antar butir daftar.

/// Layar "Pengaturan pengucapan label": pengaturan ini BENAR-BENAR
/// memengaruhi cara layanan membacakan elemen — jenis elemen, tebak
/// label dari ID, indeks kontrol, petunjuk kotak edit, dan status
/// item dibacakan dulu.

/// Layar "Pengaturan pengucapan konten yang berubah": umumkan teks
/// yang berubah di layar.

/// Layar "Pengaturan baca otomatis": bacakan notifikasi, pesan
/// obrolan, dan layar baru secara otomatis.

/// Layar "Pengaturan pengucapan kondisi layar": judul jendela dan
/// jam saat ini.

/// Layar "Pengaturan Pengucapan Panggilan": umumkan panggilan masuk.

/// Layar "Pengaturan kamus": atur sendiri cara mengucapkan kata
/// tertentu. Pasangan kata dan pengucapannya tersimpan sebagai JSON
/// di pengaturan dan benar-benar dipakai layanan saat membacakan.

/// Layar "Pengaturan penyaringan konten": kata yang tidak dibacakan.
/// Daftar kata tersimpan sebagai JSON dan benar-benar dipakai
/// layanan saat membacakan.

/// Layar "Pengaturan kustom Konten fokus": apa yang dibacakan dari
/// elemen yang difokus.

/// Layar "Terjemahan": terjemahan lokal di HP memakai ML Kit
/// Translate on-device. Model bahasa diunduh sekali saat pengguna
/// memilih bahasa, sesudah itu terjemahan jalan offline tanpa
/// internet dan tanpa server pihak ketiga.
///
/// Jujur di layar: terjemahan butuh unduh model dulu, dan
/// kualitasnya terjemahan mesin lokal, bukan penerjemah manusia.

