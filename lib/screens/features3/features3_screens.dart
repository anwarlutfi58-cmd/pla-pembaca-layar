import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pla_pembaca_layar/models/features3_registry.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

part 'f000_aturanaplikasi.dart';
part 'f001_aturanaplikasihidup.dart';
part 'f002_kecualiaplikasi.dart';
part 'f003_cepataplikasi.dart';
part 'f004_nadaaplikasi.dart';
part 'f005_volumeaplikasi.dart';
part 'f006_modeaplikasi.dart';
part 'f007_suaraaplikasi.dart';
part 'f008_bahasaaplikasi.dart';
part 'f009_kamusaplikasi.dart';
part 'f010_fokusawalaplikasi.dart';
part 'f011_urutanaplikasi.dart';
part 'f012_bacaotp.dart';
part 'f013_otpulang.dart';
part 'f014_otpdigit.dart';
part 'f015_aturannotif.dart';
part 'f016_ringkasannotif.dart';
part 'f017_ringkasanmenit.dart';
part 'f018_notifdiam.dart';
part 'f019_notiflewati.dart';
part 'f020_notifjudulsaja.dart';
part 'f021_notifisisaja.dart';
part 'f022_notifpengirim.dart';
part 'f023_notifgrup.dart';
part 'f024_notifpanjang.dart';
part 'f025_notifkatakunci.dart';
part 'f026_notifulangsimpan.dart';
part 'f027_suarakontak.dart';
part 'f028_notifprioritas.dart';
part 'f029_notifmalam.dart';
part 'f030_fonetik.dart';
part 'f031_fonetikkapital.dart';
part 'f032_telepongrup.dart';
part 'f033_angkaribuan.dart';
part 'f034_angkadesimal.dart';
part 'f035_uangformat.dart';
part 'f036_uangdesimal.dart';
part 'f037_persendesimal.dart';
part 'f038_jedakoma.dart';
part 'f039_jedatitik.dart';
part 'f040_jedabaris.dart';
part 'f041_singkatanluas.dart';
part 'f042_singkatantambah.dart';
part 'f043_emojilengkap.dart';
part 'f044_emojinada.dart';
part 'f045_lewatitautan.dart';
part 'f046_tautansingkat.dart';
part 'f047_waktuformat.dart';
part 'f048_tanggalformat.dart';
part 'f049_angkaromawi.dart';
part 'f050_pecahankata.dart';
part 'f051_satuanukur.dart';
part 'f052_hurufbesarkata.dart';
part 'f053_ejacampuran.dart';
part 'f054_ulangkatasama.dart';
part 'f055_tandakurungisi.dart';
part 'f056_kutipisi.dart';
part 'f057_urldomain.dart';
part 'f058_sureleja.dart';
part 'f059_nolawal.dart';
part 'f060_pangkatkata.dart';
part 'f061_simbolbaca.dart';
part 'f062_tandaiposisi.dart';
part 'f063_lanjutposisi.dart';
part 'f064_carilayar.dart';
part 'f065_carilompat.dart';
part 'f066_hitungfokus.dart';
part 'f067_posisielemen.dart';
part 'f068_urutanbaca.dart';
part 'f069_modeartikel.dart';
part 'f070_modetabel.dart';
part 'f071_tabelkepala.dart';
part 'f072_barisgulir.dart';
part 'f073_cepatgulir.dart';
part 'f074_gulirhalus.dart';
part 'f075_fokusawal.dart';
part 'f076_lewatiiklan.dart';
part 'f077_lewatigambar.dart';
part 'f078_bacatersembunyi.dart';
part 'f079_ulangbaris.dart';
part 'f080_jedaelemen.dart';
part 'f081_bacadarifokus.dart';
part 'f082_berhentitautan.dart';
part 'f083_ringkasdaftar.dart';
part 'f084_jumlahdaftar.dart';
part 'f085_bacakode.dart';
part 'f086_hurufperkata.dart';
part 'f087_kalimatmaks.dart';
part 'f088_arahbaca.dart';
part 'f089_sorotkata.dart';
part 'f090_bacaulangotomatis.dart';
part 'f091_jedaulang.dart';
part 'f092_ingatbaterai.dart';
part 'f093_ambangbaterai.dart';
part 'f094_caspenuh.dart';
part 'f095_ambangpenuh.dart';
part 'f096_bateraiulang.dart';
part 'f097_modesaku.dart';
part 'f098_sakusensor.dart';
part 'f099_kuncigestur.dart';
part 'f100_kuncikode.dart';
part 'f101_volumeumum.dart';
part 'f102_deringumum.dart';
part 'f103_putarlayar.dart';
part 'f104_jaringanumum.dart';
part 'f105_headsetumum.dart';
part 'f106_profiljam.dart';
part 'f107_profilmulai.dart';
part 'f108_profilselesai.dart';
part 'f109_profilcepat.dart';
part 'f110_profilvolume.dart';
part 'f111_dndhidup.dart';
part 'f112_dndmulai.dart';
part 'f113_dndselesai.dart';
part 'f114_dndnotif.dart';
part 'f115_dndpenting.dart';
part 'f116_profilaplikasiotomatis.dart';
part 'f117_jadwalbaca.dart';
part 'f118_jadwalmenit.dart';
part 'f119_profilnama.dart';
part 'f120_senyapakhirpekan.dart';
part 'f121_bisulayarmati.dart';
part 'f122_cepatindonesia.dart';
part 'f123_cepatinggris.dart';
part 'f124_cepatcampur.dart';
part 'f125_deteksibahasa.dart';
part 'f126_kamusprioritas.dart';
part 'f127_nadaindonesia.dart';
part 'f128_nadainggris.dart';
part 'f129_ejainggris.dart';
part 'f130_angkainggris.dart';
part 'f131_campursuara.dart';
part 'f132_singkataninggris.dart';
part 'f133_istilahasing.dart';
part 'f134_kapitalbahasa.dart';
part 'f135_hurufarab.dart';
part 'f136_huruflatineja.dart';
part 'f137_tandaaksen.dart';
part 'f138_riwayatucapan.dart';
part 'f139_riwayatsimpan.dart';
part 'f140_salinriwayat.dart';
part 'f141_tandaiwaktu.dart';
part 'f142_caririwayat.dart';
part 'f143_hitungucapan.dart';
part 'f144_batasriwayatnotif.dart';
part 'f145_jamberbicara.dart';
part 'f146_ulangnotifgestur.dart';
part 'f147_posisisimpanotomatis.dart';
part 'f148_pulihposisi.dart';
part 'f149_ringkasharian.dart';

Widget features3Screen(int index) => Features3Screen(index);

/// Daftar 150 fitur ronde 3 dengan pencarian nama.
class Features3ListScreen extends StatefulWidget {
  const Features3ListScreen({super.key});
  @override State<Features3ListScreen> createState() => _Features3ListScreenState();
}
class _Features3ListScreenState extends State<Features3ListScreen> {
  String _query = '';
  @override Widget build(BuildContext context) {
    final String q = _query.trim().toLowerCase();
    final List<int> hits = <int>[
      for (int i = 0; i < features3Defs.length; i++)
        if (q.isEmpty || features3Defs[i].name.toLowerCase().contains(q)) i,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Fitur Ronde 3')),
      body: Column(children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: const InputDecoration(labelText: 'Cari fitur', border: OutlineInputBorder()),
            onChanged: (String v) { setState(() { _query = v; }); },
          ),
        ),
        Expanded(child: ListView.separated(
          itemCount: hits.length,
          separatorBuilder: (BuildContext c, int i) => const Divider(height: 1),
          itemBuilder: (BuildContext c, int i) {
            final int index = hits[i];
            return JieshuoRow(title: features3Defs[index].name, onTap: () {
              Navigator.of(c).push(MaterialPageRoute<void>(builder: (BuildContext x) => features3Screen(index)));
            });
          },
        )),
      ]),
    );
  }
}

/// Layar satu fitur ronde 3: memuat nilai dari SharedPreferences,
/// mengubahnya, menyimpan, lalu mengirim ke layanan lewat setPref.
class Features3Screen extends StatefulWidget {
  const Features3Screen(this.index, {super.key}); final int index;
  @override State<Features3Screen> createState() => _Features3ScreenState();
}
class _Features3ScreenState extends State<Features3Screen> {
  Object? _value; bool _ready = false;
  Features3Def get def => features3Defs[widget.index];
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    Object? v;
    if (def.kind == 'bool') { v = p.getBool(def.key); }
    else if (def.kind == 'slider') { v = p.getInt(def.key); }
    else { v = p.getString(def.key); }
    if (mounted) { setState(() { _value = v ?? def.defaultValue; _ready = true; }); }
  }
  Future<void> _save(Object v) async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    if (v is bool) { await p.setBool(def.key, v); }
    else if (v is int) { await p.setInt(def.key, v); }
    else { await p.setString(def.key, v.toString()); }
    try { await ReaderChannel.setPref(def.key, v); } catch (_) {}
    if (mounted) { setState(() { _value = v; }); }
  }
  Future<void> _editText() async {
    final TextEditingController ctl = TextEditingController(text: _value?.toString() ?? '');
    final String? r = await showDialog<String>(context: context, builder: (BuildContext c) {
      return AlertDialog(
        title: Text(def.name),
        content: TextField(controller: ctl, decoration: InputDecoration(hintText: def.description), maxLines: 3),
        actions: <Widget>[
          TextButton(onPressed: () { Navigator.of(c).pop(); }, child: const Text('Batal')),
          TextButton(onPressed: () { Navigator.of(c).pop(ctl.text.trim()); }, child: const Text('Simpan')),
        ],
      );
    });
    if (r != null) { await _save(r); }
  }
  @override Widget build(BuildContext context) {
    if (!_ready) { return Scaffold(appBar: AppBar(title: Text(def.name)), body: const Center(child: CircularProgressIndicator())); }
    final List<Widget> children = <Widget>[JieshuoRow(title: def.name, subtitle: def.description)];
    if (def.kind == 'bool') {
      final bool v = _value == true;
      children.add(JieshuoRow(title: v ? 'Hidup' : 'Mati', checked: v, onTap: () => _save(!v), onChecked: (bool x) => _save(x)));
    } else if (def.kind == 'slider') {
      final int v = (_value is int) ? _value as int : (def.defaultValue as int);
      children.add(JieshuoRow(title: 'Nilai', value: '$v', onTap: () async {
        final double? r = await showNumberEditor(context, title: def.name, current: v.toDouble(), min: def.min.toDouble(), max: def.max.toDouble(), divisions: (def.max - def.min).clamp(1, 500), format: (double x) => '${x.round()}');
        if (r != null) { await _save(r.round()); }
      }));
    } else if (def.kind == 'text') {
      final String v = _value?.toString() ?? '';
      children.add(JieshuoRow(title: 'Isi', value: v.isEmpty ? 'kosong' : v, onTap: _editText));
      if (v.isNotEmpty) { children.add(JieshuoRow(title: 'Kosongkan', onTap: () => _save(''))); }
    } else {
      final String cur = _value?.toString() ?? '';
      for (final String o in def.options) {
        final String label = def.optionLabels[o] ?? o;
        children.add(JieshuoRow(title: label, checked: cur == o, onTap: () => _save(o), onChecked: (bool x) => _save(o)));
      }
    }
    return JieshuoPage(title: def.name, children: children);
  }
}

