import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

part 'tts_primary_view.dart';
part 'tts_engine_picker_screen.dart';

/// Layar "Teks ke ucapan utama", meniru layar yang sama di Jieshuo:
/// pilih mesin TTS, kecepatan, volume, nada, pengecilan audio,
/// volume aksesibilitas, sensor kedekatan, sentuh untuk berhenti.

/// Pemilih mesin TTS: daftar mesin yang terpasang di HP ini plus
/// pilihan "Mesin bawaan sistem". Bila tidak ada mesin yang terdeteksi,
/// ditampilkan jujur.

