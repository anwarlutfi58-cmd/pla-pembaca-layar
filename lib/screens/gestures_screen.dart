import 'package:flutter/material.dart';

/// Layar Gerakan: daftar gerakan lengkap meniru skema bawaan CSR
/// (Commentary Screen Reader / Jieshuo).
///
/// Sumber: panduan pengguna Commentary Screen Reader (Groups.io,
/// "Commentary Screen Reader: user guide", Bab 3) dan Accessible
/// Android ("List of Default Jieshuo gestures"). Skema bawaan CSR:
/// geser bawah = elemen berikut, geser atas = elemen sebelumnya.
/// Saklar "Balik gerakan" di Pengaturan menukar ke gaya TalkBack
/// (geser kanan/kiri = berikut/sebelumnya).
class GesturesScreen extends StatelessWidget {
  const GesturesScreen({super.key});

  static const List<Map<String, String>> _gestures =
      <Map<String, String>>[
    {
      'gesture': 'Sentuh layar (jelajahi dengan sentuhan)',
      'action': 'Membacakan elemen di bawah jari.',
    },
    {
      'gesture': 'Geser bawah',
      'action': 'Pindah ke elemen berikut.',
    },
    {
      'gesture': 'Geser atas',
      'action': 'Pindah ke elemen sebelumnya.',
    },
    {
      'gesture': 'Geser kiri',
      'action':
          'Dalam teks: pindah satu huruf, kata, atau baris ke belakang. '
          'Di luar teks: lompat mundur 10 elemen.',
    },
    {
      'gesture': 'Geser kanan',
      'action':
          'Dalam teks: pindah satu huruf, kata, atau baris ke depan. '
          'Di luar teks: lompat maju 10 elemen.',
    },
    {
      'gesture': 'Ketuk dua kali',
      'action': 'Mengaktifkan elemen yang sedang difokus.',
    },
    {
      'gesture': 'Geser bawah lalu kanan',
      'action': 'Membuka menu global.',
    },
    {
      'gesture': 'Geser atas lalu kanan',
      'action': 'Membuka menu aksi elemen.',
    },
    {
      'gesture': 'Geser bawah lalu kiri',
      'action': 'Asisten suara (belum tersedia di versi ini).',
    },
    {
      'gesture': 'Geser atas lalu kiri',
      'action': 'Membuka menu tambahan.',
    },
    {
      'gesture': 'Geser kiri lalu kanan',
      'action': 'Kembali ke Beranda.',
    },
    {
      'gesture': 'Geser kanan lalu kiri',
      'action': 'Membuka aplikasi terakhir.',
    },
    {
      'gesture': 'Geser atas lalu bawah',
      'action': 'Pindah ke paling atas layar.',
    },
    {
      'gesture': 'Geser bawah lalu atas',
      'action': 'Pindah ke paling bawah layar.',
    },
    {
      'gesture': 'Geser kanan lalu atas',
      'action': 'Membaca seluruh layar dari atas.',
    },
    {
      'gesture': 'Geser dua jari ke atas',
      'action': 'Menggulir layar ke atas.',
    },
    {
      'gesture': 'Geser dua jari ke bawah',
      'action': 'Menggulir layar ke bawah.',
    },
    {
      'gesture': 'Geser dua jari ke kiri',
      'action': 'Ke halaman berikut.',
    },
    {
      'gesture': 'Geser dua jari ke kanan',
      'action': 'Ke halaman sebelumnya.',
    },
    {
      'gesture': 'Geser atas atau bawah (dalam mode baca teks)',
      'action': 'Ganti mode baca: huruf, kata, atau baris.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Gerakan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Text(
            'Gerakan ini meniru skema bawaan CSR (Commentary Screen '
            'Reader / Jieshuo).',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Bila Bos terbiasa dengan TalkBack, nyalakan "Balik gerakan" '
            'di Pengaturan: geser kanan/kiri menjadi berikut/sebelumnya '
            'dan geser atas/bawah menjadi ganti mode baca.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ..._gestures.map(
            (Map<String, String> item) => Semantics(
              label:
                  '${item['gesture']}: ${item['action']}',
              child: Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        item['gesture']!,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['action']!,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
