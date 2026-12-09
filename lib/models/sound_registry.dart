/// Daftar suara efek (rekaman asli, lihat SOUND_SOURCES.md).
class SoundChoice {
  const SoundChoice(this.id, this.label);
  final String id;
  final String label;
}

class SoundRegistry {
  static const List<SoundChoice> sounds = <SoundChoice>[
  SoundChoice('gong', 'Gong'),
  SoundChoice('bonang', 'Bonang'),
  SoundChoice('kenong', 'Kenong'),
  SoundChoice('kethuk', 'Kethuk'),
  SoundChoice('kempyang', 'Kempyang'),
  SoundChoice('gambang', 'Gambang'),
  SoundChoice('gender', 'Gender'),
  SoundChoice('saron', 'Saron'),
  SoundChoice('kendang', 'Kendang'),
  SoundChoice('ketipung', 'Ketipung'),
  SoundChoice('ciblon', 'Ciblon'),
  SoundChoice('kempul', 'Kempul'),
  SoundChoice('demung', 'Demung'),
  SoundChoice('selentem', 'Selentem'),
  SoundChoice('peking', 'Peking'),
  SoundChoice('kecrek', 'Kecrek'),
  SoundChoice('bende', 'Bende'),
  SoundChoice('jenglong', 'Jenglong'),
  SoundChoice('kecapi', 'Kecapi'),
  SoundChoice('rincik', 'Rincik'),
  SoundChoice('suling', 'Suling'),
  SoundChoice('rebab', 'Rebab'),
  SoundChoice('terompet', 'Terompet'),
  SoundChoice('angklung', 'Angklung'),
  SoundChoice('lonceng', 'Lonceng'),
  SoundChoice('gangsa', 'Gangsa'),
  SoundChoice('talempong', 'Talempong'),
  SoundChoice('sasando', 'Sasando'),
  SoundChoice('bedug', 'Bedug'),
  SoundChoice('rebana', 'Rebana'),
  SoundChoice('kentongan', 'Kentongan'),
  SoundChoice('kolintang', 'Kolintang'),
  SoundChoice('tifa', 'Tifa')
  ];

  static List<String> get ids =>
      sounds.map((SoundChoice s) => s.id).toList();
}
