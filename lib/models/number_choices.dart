/// Pemetaan DAFTAR ANGKA KETUK -> nilai internal (Ronde 4).
///
/// Nada, Kecepatan, dan Volume TIDAK lagi memakai penggeser:
/// pengguna mengetuk satu angka dari daftar vertikal. Ujung bawah
/// daftar = nilai internal minimum, ujung atas = maksimum.
///
/// Dua volume terpisah tegas:
/// - Volume TTS (ucapan layanan): angka 1..100 -> internal 0,1..1,0
///   (parameter KEY_PARAM_VOLUME di layanan, kunci "volume").
/// - Volume Musik (bunyi tema/umpan balik SoundPool): angka 1..100
///   -> internal 1..100 persen (kunci "sound_theme_volume").
/// Mengubah satu TIDAK mengubah yang lain: kunci dan jalurnya
/// berbeda, dan pemetaan di kelas ini pun terpisah.
class NumberChoices {
  static const int minNumber = 1;
  static const int maxNumber = 100;

  /// Daftar angka 1..100 untuk Kecepatan, Volume TTS, Volume Musik.
  static List<int> get hundred =>
      List<int>.generate(maxNumber, (int i) => i + 1);

  // --- Kecepatan bicara: 1..100 -> 0,5..2,0 ---
  static const double rateInternalMin = 0.5;
  static const double rateInternalMax = 2.0;

  static double rateToInternal(int n) {
    final int c = n.clamp(minNumber, maxNumber);
    return rateInternalMin +
        (c - 1) * (rateInternalMax - rateInternalMin) / (maxNumber - 1);
  }

  static int rateToNumber(double v) {
    final double c = v.clamp(rateInternalMin, rateInternalMax);
    return (((c - rateInternalMin) /
                    (rateInternalMax - rateInternalMin) *
                    (maxNumber - 1))
                .round() +
            1)
        .clamp(minNumber, maxNumber);
  }

  // --- Volume TTS: 1..100 -> 0,1..1,0 ---
  static const double volumeInternalMin = 0.1;
  static const double volumeInternalMax = 1.0;

  static double volumeToInternal(int n) {
    final int c = n.clamp(minNumber, maxNumber);
    return volumeInternalMin +
        (c - 1) * (volumeInternalMax - volumeInternalMin) / (maxNumber - 1);
  }

  static int volumeToNumber(double v) {
    final double c = v.clamp(volumeInternalMin, volumeInternalMax);
    return (((c - volumeInternalMin) /
                    (volumeInternalMax - volumeInternalMin) *
                    (maxNumber - 1))
                .round() +
            1)
        .clamp(minNumber, maxNumber);
  }

  // --- Nada: angka 50..150 (persen dari normal) -> 0,5..1,5 ---
  static const int pitchMinNumber = 50;
  static const int pitchMaxNumber = 150;

  static List<int> get pitchNumbers => List<int>.generate(
        pitchMaxNumber - pitchMinNumber + 1,
        (int i) => pitchMinNumber + i,
      );

  static double pitchToInternal(int n) =>
      n.clamp(pitchMinNumber, pitchMaxNumber) / 100.0;

  static int pitchToNumber(double v) =>
      (v * 100).round().clamp(pitchMinNumber, pitchMaxNumber);

  // --- Volume Musik: 1..100 -> 1..100 (persen SoundPool) ---
  static int musicToInternal(int n) => n.clamp(minNumber, maxNumber);

  static int musicToNumber(int v) => v.clamp(minNumber, maxNumber);
}
