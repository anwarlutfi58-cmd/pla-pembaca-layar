import 'package:flutter/material.dart';

/// Layar Panduan: cara mengaktifkan, cara memakai, cara menjaga
/// layanan tetap hidup, dan penyelesaian masalah umum.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  Widget _section(BuildContext context, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(fontSize: 17, height: 1.6),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panduan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          _section(
            context,
            '1. Mengaktifkan layanan',
            'Di Beranda, ketuk "Buka Pengaturan Aksesibilitas". Di layar '
            'itu, cari "PLA Pembaca Layar", ketuk, lalu nyalakan. Android '
            'akan meminta persetujuan karena layanan aksesibilitas bisa '
            'membaca layar. Sesudah aktif, kembali ke aplikasi dan ketuk '
            '"Mulai Membaca".',
          ),
          _section(
            context,
            '2. Membaca layar',
            'Sentuh layar untuk mendengar elemen di bawah jari. Geser '
            'bawah untuk elemen berikut, geser atas untuk elemen '
            'sebelumnya. Ketuk dua kali untuk mengaktifkan elemen yang '
            'sedang difokus. Geser bawah lalu kanan untuk menu global, '
            'geser atas lalu kanan untuk menu aksi elemen.',
          ),
          _section(
            context,
            '3. Mode baca huruf, kata, dan baris',
            'Saat membaca teks, geser atas atau bawah untuk ganti mode '
            'baca. Mode huruf membacakan satu huruf, mode kata satu kata, '
            'mode baris satu baris. Mode yang aktif bisa juga dipilih di '
            'Pengaturan.',
          ),
          _section(
            context,
            '4. Menjaga layanan tetap hidup',
            'Layanan berjalan sebagai layanan latar depan dengan '
            'notifikasi tetap "PLA Pembaca Layar aktif", supaya sistem '
            'tidak mudah mematikannya. Beri juga pengecualian optimasi '
            'baterai lewat tombol "Minta Pengecualian Baterai" di Beranda, '
            'supaya sistem tidak mematikan layanan saat menghemat baterai. '
            'Sesudah HP dinyalakan ulang, layanan yang sudah diaktifkan '
            'akan dihidupkan kembali oleh sistem; aplikasi akan memeriksa '
            'dan memberitahu bila layanan ternyata mati. Jangan hapus '
            'notifikasi tetapnya, karena notifikasi itu yang menjaga '
            'layanan tetap berjalan.',
          ),
          _section(
            context,
            '5. Kalau suara tidak keluar',
            'Periksa volume media HP, pastikan mesin TTS Google sudah '
            'terpasang dan bahasa Indonesia sudah diunduh di Pengaturan '
            'TTS sistem, lalu ketuk "Tes Suara" di Beranda.',
          ),
          _section(
            context,
            '6. Kalau layanan sering mati',
            'Periksa kartu "Perlindungan Latar Belakang" di Beranda: '
            'ketiga baris harus bertanda baik. Beri pengecualian baterai, '
            'matikan penghemat baterai untuk aplikasi ini, dan pastikan '
            'aplikasi tidak dibersihkan oleh aplikasi pembersih memori.',
          ),
          _section(
            context,
            '7. Kalau gerakan tidak jalan',
            'Pastikan layanan sudah aktif dan membaca sudah dimulai. '
            'Gerakan hanya bekerja saat mode jelajah sentuhan aktif. '
            'Bila Bos terbiasa TalkBack, nyalakan "Balik gerakan" di '
            'Pengaturan.',
          ),
          _section(
            context,
            '8. Yang belum ada di versi ini',
            'OCR (membaca teks dari gambar) dan terjemahan otomatis '
            'belum ada; keduanya butuh pustaka tambahan dan masih '
            'direncanakan. Asisten suara juga belum ada: gerakan '
            '"geser bawah lalu kiri" hanya memberitahu bahwa fitur itu '
            'belum tersedia.',
          ),
        ],
      ),
    );
  }
}
