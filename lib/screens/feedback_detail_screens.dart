import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

part 'vibration_patterns_screen.dart';

/// Layar "Pengaturan tema suara": dengarkan tiap suara tema yang
/// dipakai — pindah item, aktifkan, kembali, kesalahan, notifikasi.
/// Suara Gamelan dibuat sendiri oleh aplikasi (gong dan bonang
/// pendek, 1–2 detik), bukan rekaman berhak cipta.

/// Layar "Kelola tema suara": pilih tema suara yang dipakai.

/// Layar "Aplikasi yang tidak menggunakan efek suara tambahan":
/// belum ada aplikasi yang dikecualikan.

/// Layar "Pola getaran": pilih pola getaran untuk tiap kejadian.
/// Pola yang berbeda untuk tiap kejadian supaya bisa dibedakan
/// hanya dari getarannya.

