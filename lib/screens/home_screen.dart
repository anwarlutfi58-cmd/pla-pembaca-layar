import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/about_screen.dart';
import 'package:pla_pembaca_layar/screens/advanced_tools_screens.dart';
import 'package:pla_pembaca_layar/screens/category_settings_screens.dart';
import 'package:pla_pembaca_layar/screens/content_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/general_settings_screen.dart';
import 'package:pla_pembaca_layar/screens/help_screen.dart';
import 'package:pla_pembaca_layar/screens/menu200/menu200_screens.dart';
import 'dart:convert';

import 'package:pla_pembaca_layar/screens/ekstensi_screen.dart';
import 'package:pla_pembaca_layar/screens/menu_search_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pla_pembaca_layar/screens/tts_settings_screen.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

part 'home_screen_view.dart';

/// Beranda PLA Pembaca Layar — meniru Beranda Jieshuo itu sendiri
/// (bukan layar Pengaturan): judul aplikasi di atas, lalu daftar menu
/// yang rapi. TIDAK ADA tombol "Beranda" di navigasi: Beranda ini
/// adalah daftar menunya, dan tombol kembali dari layar mana pun
/// membawa ke daftar ini.
///
/// Di atas daftar hanya ada satu kartu status layanan yang SINGKAT
/// (layanan hidup/mati + perlindungan latar belakang), tanpa teks
/// panjang yang menumpuk.

