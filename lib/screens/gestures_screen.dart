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
      'action': 'Gulir ke bawah.',
    },
    {
      'gesture': 'Geser kanan lalu kiri',
      'action': 'Gulir ke atas.',
    },
    {
      'gesture': 'Geser atas lalu bawah',
      'action': 'Bersihkan: hentikan ucapan, tutup menu, dan kembalikan '
          'fokus.',
    },
    {
      'gesture': 'Geser bawah lalu atas',
      'action': 'Ketuk (mengaktifkan elemen yang sedang difokus).',
    },
    {
      'gesture': 'Geser kiri lalu atas',
      'action': 'Dikte suara: kenali ucapan lewat pengenalan suara.',
    },
    {
      'gesture': 'Geser kiri lalu bawah',
      'action': 'Membaca pesan obrolan otomatis: hidupkan atau matikan.',
    },
    {
      'gesture': 'Geser kanan lalu atas',
      'action': 'Baca seluruh layar dari atas.',
    },
    {
      'gesture': 'Geser kanan lalu bawah',
      'action': 'Buka panel pemberitahuan.',
    },
    {
      'gesture': 'Geser atas lalu kiri',
      'action': 'Membuka menu tambahan.',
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
      'gesture': 'Geser bawah lalu kanan',
      'action': 'Membuka menu global.',
    },
    {
      'gesture': 'Ketuk dan tahan',
      'action': 'Membuka menu tindakan (bila "Tampilkan menu tindakan '
          'saat ditekan lama" dihidupkan).',
    },
    {
      'gesture': 'Tombol panah keyboard (atas/bawah/kiri/kanan)',
      'action': 'Memindahkan fokus. Panel panah di layar tersedia di '
          '"Plugin dan peralatan" untuk HP tanpa keyboard.',
    },
    {
      'gesture': 'Menu global, lalu "Gulir ke bawah" atau "Gulir ke atas"',
      'action': 'Menggulir layar. (Geser dua jari belum didukung di versi '
          'ini karena konstanta gerakannya belum ada di SDK yang dipakai.)',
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
