import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/advanced_tools_screens.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/screens/tts_primary_screen.dart';
import 'package:pla_pembaca_layar/screens/tts_secondary_screen.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

part 'tts_settings_view.dart';

/// Layar "Pengaturan teks ke ucapan" (hub), meniru layar yang sama di
/// Jieshuo. Mesin Xunfei dan eSpeak tidak ditampilkan karena tidak ada
/// di HP ini; jangan klaim mesin yang tidak ada.

