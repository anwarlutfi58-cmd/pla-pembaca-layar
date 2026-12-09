import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/settings_apply.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

part 'tts_secondary_view.dart';
part 'tts_other_screen.dart';
part 'label_settings_screen.dart';
part 'reading_blocking_screen.dart';

/// Layar "Teks ke ucapan sekunder": bahasa kedua untuk suara
/// notifikasi. Ketersediaan bahasa diperiksa ke mesin TTS di HP ini;
/// bahasa yang tidak didukung ditulis jujur "tidak tersedia di HP ini"
/// dan tidak bisa dipilih.

/// Layar "Setelan TTS lainnya": mode pembacaan emoji, label buatan,
/// dan pengaturan pembacaan dan pemblokiran.

/// Layar "Pengaturan label buatan": penjelasan jujur tentang label
/// buatan dan saklarnya. Label buatan adalah label yang diberikan
/// aplikasi pada elemen tanpa teks; label buatan yang dibuat sendiri
/// oleh pengguna untuk tiap elemen.

/// Layar "Pengaturan pembacaan dan pemblokiran": apa saja yang
/// dibacakan.
/// dan ditulis jujur di layar ini.

