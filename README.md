# PLA Pembaca Layar

Pembaca layar Android. Inti: `AccessibilityService` Kotlin. Tampilan: Flutter.

## Pasang

1. Unduh artefak **PLA-PembacaLayar** dari tab Actions.
2. Pasang APK (Android 8+).
3. Buka aplikasi, setujui izin.
4. Nyalakan layanan di Pengaturan Aksesibilitas.
5. Ketuk Mulai.

## Gestur bawaan

| Gestur | Fungsi |
|---|---|
| Sentuh | Baca elemen di bawah jari |
| Usap bawah / atas | Ganti jenis navigasi |
| Usap kanan / kiri | Pindah menurut jenis aktif |
| Ketuk dua kali | Aktifkan elemen |
| Usap bawah lalu kiri | Salin teks elemen |
| Usap bawah lalu kanan | Menu global |
| Usap atas lalu kanan | Menu aksi |
| Usap atas lalu kiri | Menu tambahan |
| Usap kiri lalu kanan / sebaliknya | Gulir |
| Usap kanan lalu atas | Baca layar |
| Usap kanan lalu bawah | Notifikasi |

Jenis navigasi: Default, Karakter, Kata, Kalimat, Baris, Paragraf, Judul, Tautan, Tombol, Daftar, Kontrol, Salin, Terjemahan.
Pemetaan gestur bisa diubah di menu Geser. Fungsi Salin, Cepat, Lambat, Keras, Pelan, Jeda bisa dipasang ke gestur mana pun.

## Suara

28 suara efek dari rekaman alat asli: gong, bonang, kenong, kethuk, kempyang, gambang, gender, saron, kendang, ketipung, ciblon, kempul, demung, selentem, peking, kecrek, bende, jenglong, kecapi, rincik, suling, rebab, terompet, angklung, lonceng, gangsa, talempong, sasando.
Asal dan lisensi tiap berkas: [SOUND_SOURCES.md](SOUND_SOURCES.md).
Pilih suara untuk Pindah, Pilih, Salah di menu Suara. Ketuk nama untuk pratinjau.

## Menu

Umum, Suara, Balik, Tindakan, Konten, Notifikasi, Lanjutan, Alat, Unduh, Lainnya, Aksesibilitas, Pengguna, Bantuan.
Satu menu satu berkas di `lib/screens/`.

## Batas

- Gestur hanya diterima saat layanan ini aktif sebagai pembaca layar.
- Sebagian aplikasi memblokir layanan aksesibilitas.
- Layanan hanya bisa dinyalakan pengguna di Pengaturan sistem.

## Build

GitHub Actions: `flutter analyze`, `flutter test`, uji unit Kotlin, build satu APK rilis.
APK ditandatangani kunci PLA lewat Actions Secrets; workflow memeriksa sidik jari SHA-256 sertifikat dan gagal bila tidak cocok.
