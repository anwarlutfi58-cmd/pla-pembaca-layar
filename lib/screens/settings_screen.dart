import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';

part 'settings_view.dart';

/// Layar Pengaturan: kecepatan, nada, volume, bahasa TTS, mode baca,
/// keluasan bacaan, dan suara earcon.
///
/// Setiap perubahan disimpan dan langsung dikirim ke layanan native
/// lewat MethodChannel, jadi suara yang dipakai layanan selalu sama
/// dengan yang dipilih di sini.

