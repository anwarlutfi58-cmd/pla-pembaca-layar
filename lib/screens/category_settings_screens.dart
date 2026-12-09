import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/action_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/content_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/feedback_detail_screens.dart';
import 'package:pla_pembaca_layar/screens/gestures_screen.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/screens/suara_screen.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

part 'feedback_settings_screen.dart';
part 'actions_settings_screen.dart';
part 'content_settings_screen.dart';
part 'notification_settings_screen.dart';

/// Layar "Pengaturan umpan balik": suara gamelan/standar saat
/// berpindah elemen, volume tema suara, kelola tema suara, dan
/// umpan balik getaran dengan pola yang bisa dipilih.

/// Layar "Pengaturan tindakan": skema gerakan, editor tema gerakan,
/// pengguliran, tindakan ketuk, tombol pintasan, dan gerakan sidik jari.

/// Layar "Pengaturan pengucapan konten": hub ke layar-layar
/// pengucapan — petunjuk, daftar, label, konten berubah, baca
/// otomatis, kondisi layar, panggilan, kamus, penyaringan, fokus,
/// dan terjemahan.

/// Layar "Pengaturan pemberitahuan": bacakan notifikasi dan pesan
/// obrolan yang masuk.

