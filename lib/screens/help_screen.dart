import 'package:flutter/material.dart';
import 'package:pla_pembaca_layar/screens/gestures_screen.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Pusat Belajar: tempat belajar memakai PLA Pembaca Layar, rapi dan
/// berkelompok seperti pusat bantuan di Jieshuo — bukan campur aduk.
/// Tiap kelompok punya judul, tiap pelajaran satu baris dengan judul
/// dan satu kalimat penjelasan; ketuk untuk membuka isi pelajaran.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  void _openLesson(
    BuildContext context,
    String title,
    String body,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            LessonScreen(title: title, body: body),
      ),
    );
  }

  void _openGestures(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const GesturesScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return JieshuoPage(
      title: 'Pusat Belajar',
      children: <Widget>[
        const JieshuoGroupTitle('Mulai'),
        JieshuoRow(
          title: 'Mengaktifkan layanan',
          subtitle: 'Cara menyalakan PLA Pembaca Layar untuk pertama kali.',
          onTap: () => _openLesson(
            context,
            'Mengaktifkan layanan',
            'Di Beranda, ketuk "Buka Pengaturan Aksesibilitas". Di layar '
            'itu, cari "PLA Pembaca Layar", ketuk, lalu nyalakan. Android '
            'akan meminta persetujuan karena layanan aksesibilitas bisa '
            'membaca layar. Sesudah aktif, kembali ke aplikasi dan ketuk '
            '"Mulai Membaca".',
          ),
        ),
        JieshuoRow(
          title: 'Cara menjelajah layar',
          subtitle: 'Sentuh, geser, dan ketuk dua kali.',
          onTap: () => _openLesson(
            context,
            'Cara menjelajah layar',
            'Sentuh layar untuk mendengar elemen di bawah jari. Geser '
            'bawah untuk elemen berikut, geser atas untuk elemen '
            'sebelumnya. Ketuk dua kali untuk mengaktifkan elemen yang '
            'sedang difokus.',
          ),
        ),
        JieshuoRow(
          title: 'Cara cepat memakai',
          subtitle: 'Enam langkah dari awal sampai bisa membaca.',
          onTap: () => _openLesson(
            context,
            'Cara cepat memakai',
            '1. Nyalakan layanan di Pengaturan Aksesibilitas.\n'
            '2. Beri pengecualian baterai supaya layanan tidak mati.\n'
            '3. Tekan Mulai Membaca.\n'
            '4. Sentuh layar untuk mendengar elemen di bawah jari.\n'
            '5. Geser bawah untuk elemen berikut, geser atas untuk '
            'elemen sebelumnya.\n'
            '6. Ketuk dua kali untuk mengaktifkan elemen.',
          ),
        ),
        const JieshuoGroupTitle('Gerakan'),
        JieshuoRow(
          title: 'Daftar gerakan lengkap',
          subtitle: 'Semua gerakan CSR beserta fungsinya.',
          onTap: () => _openGestures(context),
        ),
        JieshuoRow(
          title: 'Skema gerakan CSR dan TalkBack',
          subtitle: 'Bedanya gerakan bawaan dan gerakan yang dibalik.',
          onTap: () => _openLesson(
            context,
            'Skema gerakan CSR dan TalkBack',
            'Bawaan aplikasi ini memakai skema CSR: geser bawah = '
            'elemen berikut, geser atas = elemen sebelumnya, geser '
            'kiri/kanan = pindah huruf, kata, atau baris di dalam teks. '
            'Bila Bos terbiasa TalkBack, nyalakan "Balik gerakan" di '
            'Pengaturan tindakan: geser kanan/kiri menjadi '
            'berikut/sebelumnya dan geser atas/bawah menjadi ganti mode '
            'baca.',
          ),
        ),
        JieshuoRow(
          title: 'Ganti mode baca',
          subtitle: 'Huruf, kata, atau baris.',
          onTap: () => _openLesson(
            context,
            'Ganti mode baca',
            'Saat membaca teks, geser atas atau bawah untuk ganti mode '
            'baca. Mode huruf membacakan satu huruf, mode kata satu '
            'kata, mode baris satu baris. Mode yang aktif bisa juga '
            'dipilih di Pengaturan pengucapan konten.',
          ),
        ),
        const JieshuoGroupTitle('Suara'),
        JieshuoRow(
          title: 'Mengatur kecepatan, volume, dan nada',
          subtitle: 'Suara bisa diatur cepat, lambat, keras, dan tinggi.',
          onTap: () => _openLesson(
            context,
            'Mengatur kecepatan, volume, dan nada',
            'Buka "Pengaturan teks ke ucapan", lalu "Teks ke ucapan '
            'utama". Ketuk "Kecepatan teks ke ucapan" untuk mengubah '
            'kecepatan, "Volume teks ke ucapan" untuk volume, dan "Nada '
            'teks ke ucapan" untuk nada. Nilai 100 berarti normal: '
            'kecepatan 100 = sekali normal, volume 100 = paling keras, '
            'nada 100 = nada normal.',
          ),
        ),
        JieshuoRow(
          title: 'Mode baca huruf, kata, dan baris',
          subtitle: 'Membaca teks per satuan yang dipilih.',
          onTap: () => _openLesson(
            context,
            'Mode baca huruf, kata, dan baris',
            'Mode baca menentukan seberapa banyak teks yang dibacakan '
            'sekali geser di dalam teks. Huruf: satu huruf. Kata: satu '
            'kata. Baris: satu baris penuh. Ganti mode dengan geser '
            'atas atau bawah saat membaca teks, atau pilih di '
            'Pengaturan pengucapan konten.',
          ),
        ),
        JieshuoRow(
          title: 'Suara notifikasi yang berbeda',
          subtitle: 'Notifikasi dibacakan dengan suara lain.',
          onTap: () => _openLesson(
            context,
            'Suara notifikasi yang berbeda',
            'Di Pengaturan pemberitahuan, hidupkan "Suara berbeda untuk '
            'notifikasi": notifikasi dibacakan dengan nada lebih tinggi, '
            'supaya tidak tercampur dengan bacaan layar utama. Bahasa '
            'notifikasi diatur di "Teks ke ucapan sekunder", dan hanya '
            'berlaku bila "Gunakan mesin TTS tunggal" dimatikan.',
          ),
        ),
        const JieshuoGroupTitle('Menu'),
        JieshuoRow(
          title: 'Menu global',
          subtitle: 'Perintah untuk seluruh layar.',
          onTap: () => _openLesson(
            context,
            'Menu global',
            'Geser bawah lalu kanan untuk membuka menu global. Di '
            'dalamnya ada perintah seperti membaca seluruh layar, '
            'membaca jam dan baterai, menyalin teks elemen, menggulir '
            'layar, kembali, dan Beranda. Geser bawah atau atas untuk '
            'memilih perintah, ketuk dua kali untuk menjalankan.',
          ),
        ),
        JieshuoRow(
          title: 'Menu aksi elemen',
          subtitle: 'Perintah untuk elemen yang sedang difokus.',
          onTap: () => _openLesson(
            context,
            'Menu aksi elemen',
            'Geser atas lalu kanan untuk membuka menu aksi elemen yang '
            'sedang difokus. Di dalamnya ada perintah yang bisa '
            'dilakukan pada elemen itu, misalnya mengaktifkannya, '
            'menyalin teksnya, atau membacakan petunjuknya.',
          ),
        ),
        JieshuoRow(
          title: 'Menu tambahan',
          subtitle: 'Perintah lain di luar menu global dan menu aksi.',
          onTap: () => _openLesson(
            context,
            'Menu tambahan',
            'Geser atas lalu kiri untuk membuka menu tambahan. Menu ini '
            'berisi perintah lain yang tidak ada di menu global dan '
            'menu aksi.',
          ),
        ),
        const JieshuoGroupTitle('Lanjutan'),
        JieshuoRow(
          title: 'Membaca notifikasi',
          subtitle: 'Notifikasi yang masuk dibacakan otomatis.',
          onTap: () => _openLesson(
            context,
            'Membaca notifikasi',
            'Di Pengaturan pemberitahuan, hidupkan "Bacakan notifikasi '
            'otomatis": notifikasi yang masuk dibacakan saat datang. '
            'Bila suara notifikasi ingin dibedakan, hidupkan juga '
            '"Suara berbeda untuk notifikasi".',
          ),
        ),
        JieshuoRow(
          title: 'Menjaga layanan tetap hidup',
          subtitle: 'Perlindungan latar belakang.',
          onTap: () => _openLesson(
            context,
            'Menjaga layanan tetap hidup',
            'Layanan berjalan sebagai layanan latar depan dengan '
            'notifikasi tetap "PLA Pembaca Layar aktif", supaya sistem '
            'tidak mudah mematikannya. Beri juga pengecualian optimasi '
            'baterai lewat "Pengaturan lanjutan" di Beranda, supaya '
            'sistem tidak mematikan layanan saat menghemat baterai. '
            'Sesudah HP dinyalakan ulang, layanan yang sudah diaktifkan '
            'akan dihidupkan kembali oleh sistem; aplikasi akan '
            'memeriksa dan memberitahu bila layanan ternyata mati. '
            'Jangan hapus notifikasi tetapnya, karena notifikasi itu '
            'yang menjaga layanan tetap berjalan.',
          ),
        ),
        JieshuoRow(
          title: 'Kalau suara tidak keluar',
          subtitle: 'Periksa volume, mesin TTS, dan bahasa.',
          onTap: () => _openLesson(
            context,
            'Kalau suara tidak keluar',
            'Periksa volume media HP, pastikan mesin TTS sudah '
            'terpasang dan bahasa Indonesia sudah tersedia di '
            'Pengaturan TTS sistem, lalu ketuk "Tes suara" di "Plugin '
            'dan peralatan" di Beranda.',
          ),
        ),
        JieshuoRow(
          title: 'Kalau layanan sering mati',
          subtitle: 'Periksa perlindungan latar belakang.',
          onTap: () => _openLesson(
            context,
            'Kalau layanan sering mati',
            'Periksa "Pengaturan lanjutan" di Beranda: ketiga baris '
            'harus bertanda baik (layanan hidup, notifikasi tetap '
            'aktif, pengecualian baterai sudah diberikan). Beri '
            'pengecualian baterai, matikan penghemat baterai untuk '
            'aplikasi ini, dan pastikan aplikasi tidak dibersihkan oleh '
            'aplikasi pembersih memori.',
          ),
        ),
        JieshuoRow(
          title: 'Kalau gerakan tidak jalan',
          subtitle: 'Pastikan layanan aktif dan membaca dimulai.',
          onTap: () => _openLesson(
            context,
            'Kalau gerakan tidak jalan',
            'Pastikan layanan sudah aktif dan membaca sudah dimulai. '
            'Gerakan hanya bekerja saat mode jelajah sentuhan aktif. '
            'Bila Bos terbiasa TalkBack, nyalakan "Balik gerakan" di '
            'Pengaturan tindakan.',
          ),
        ),
        JieshuoRow(
          title: 'Yang belum ada di versi ini',
          subtitle: 'OCR, terjemahan otomatis, dan asisten suara.',
          onTap: () => _openLesson(
            context,
            'Yang belum ada di versi ini',
            'OCR (membaca teks dari gambar) dan terjemahan otomatis '
            'belum ada; keduanya butuh pustaka tambahan dan masih '
            'direncanakan. Asisten suara juga belum ada: gerakan '
            '"geser bawah lalu kiri" hanya memberitahu bahwa fitur itu '
            'belum tersedia.',
          ),
        ),
        JieshuoRow(
          title: 'Kirim masukan',
          subtitle: 'Saran dan laporan masalah untuk pengembang.',
          onTap: () => _openLesson(
            context,
            'Kirim masukan',
            'Masukan dan laporan masalah bisa disampaikan lewat '
            'repositori proyek PLA Pembaca Layar di GitHub '
            '(anwarlutfi58-cmd/pla-pembaca-layar). Sertakan versi '
            'aplikasi dan langkah yang membuat masalah muncul, supaya '
            'mudah diperbaiki.',
          ),
        ),
      ],
    );
  }
}

/// Isi satu pelajaran di Pusat Belajar.
class LessonScreen extends StatelessWidget {
  const LessonScreen({
    super.key,
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Text(
            body,
            style: const TextStyle(fontSize: 18, height: 1.7),
          ),
        ],
      ),
    );
  }
}
