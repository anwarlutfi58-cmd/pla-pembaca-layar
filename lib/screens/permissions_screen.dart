import 'package:flutter/material.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';

part 'permissions_view.dart';

/// Layar "Izin & Kenapa Diperlukan" (pengungkapan jelas / prominent
/// disclosure, sesuai kebijakan Play Store untuk aplikasi yang memakai
/// Accessibility API).
///
/// Layar ini muncul saat pertama kali aplikasi dibuka, SEBELUM layanan
/// diaktifkan. Tiap izin cukup ditulis singkat satu baris penjelasannya
/// — tanpa kotak centang per izin — dan di bawah cukup SATU tombol
/// "Saya Mengerti & Lanjutkan". Persetujuan disimpan di
/// [ReaderSettings.disclosureAccepted].
///
/// Layar yang sama bisa dibuka lagi dari layar Tentang untuk dibaca
/// ulang (mode tinjau: tombolnya menjadi "Tutup").

const List<_PermissionItem> _permissions = <_PermissionItem>[
  _PermissionItem(
    title: '1. Layanan Aksesibilitas',
    line: 'Membaca elemen layar untuk dibacakan, tanpa merekam atau '
        'mengirim data.',
  ),
  _PermissionItem(
    title: '2. Pengecualian Optimasi Baterai',
    line: 'Supaya sistem tidak mematikan layanan saat menghemat baterai.',
  ),
  _PermissionItem(
    title: '3. Notifikasi Tetap (Layanan Latar Depan)',
    line: 'Penanda layanan hidup di bilah notifikasi.',
  ),
  _PermissionItem(
    title: '4. Suara (Text-to-Speech / TTS)',
    line: 'Membacakan layar dengan mesin suara di HP ini.',
  ),
  _PermissionItem(
    title: '5. Mulai Saat HP Dinyalakan',
    line: 'Memeriksa layanan lagi sesudah HP dinyalakan ulang.',
  ),
  _PermissionItem(
    title: '6. Mikrofon (hanya bila memakai Dikte Suara)',
    line: 'Hanya dipakai saat Dikte Suara, tidak merekam.',
  ),
  _PermissionItem(
    title: '7. Internet (hanya untuk unduh model terjemahan)',
    line: 'Hanya untuk mengunduh model bahasa terjemahan.',
  ),
];

