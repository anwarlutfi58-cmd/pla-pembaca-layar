import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/about_screen.dart';
import 'package:pla_pembaca_layar/screens/ai_model_screen.dart';
import 'package:pla_pembaca_layar/screens/asisten_screen.dart';
import 'package:pla_pembaca_layar/screens/cadangan_screen.dart';
import 'package:pla_pembaca_layar/screens/clipboard_history_screen.dart';
import 'package:pla_pembaca_layar/screens/data_screen.dart';
import 'package:pla_pembaca_layar/screens/jadwal_screen.dart';
import 'package:pla_pembaca_layar/screens/kalkulator_screen.dart';
import 'package:pla_pembaca_layar/screens/menu_pengaturan_screen.dart';
import 'package:pla_pembaca_layar/screens/ocr_screen.dart';
import 'package:pla_pembaca_layar/screens/profil_screen.dart';
import 'package:pla_pembaca_layar/screens/timer_screen.dart';
import 'package:pla_pembaca_layar/screens/action_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/permissions_screen.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

part 'advanced_settings_screen.dart';
part 'tools_screen.dart';
part 'other_settings_screen.dart';

/// Layar "Pengaturan lanjutan": perlindungan latar belakang supaya
/// layanan tidak sering mati — status, pengecualian baterai, dan
/// penjelasan singkat.

/// Layar "Plugin dan peralatan": peralatan yang sudah tersedia dan
/// benar-benar berfungsi lewat layanan.

/// Layar "Pengaturan lainnya": bahasa suara, izin, dan setel ulang.

