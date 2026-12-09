import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pla_pembaca_layar/models/menu200_registry.dart';
import 'package:pla_pembaca_layar/screens/features3/features3_screens.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/services/reader_channel.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';
part 'm000_atas.dart';
part 'm001_bawah.dart';
part 'm002_kiri.dart';
part 'm003_kanan.dart';
part 'm004_kirikanan.dart';
part 'm005_kanankiri.dart';
part 'm006_atasbawah.dart';
part 'm007_bawahatas.dart';
part 'm008_kiriatas.dart';
part 'm009_kiribawah.dart';
part 'm010_kananatas.dart';
part 'm011_kananbawah.dart';
part 'm012_ataskiri.dart';
part 'm013_ataskanan.dart';
part 'm014_bawahkiri.dart';
part 'm015_bawahkanan.dart';
part 'm016_ganda.dart';
part 'm017_default.dart';
part 'm018_karakter.dart';
part 'm019_kata.dart';
part 'm020_paragraf.dart';
part 'm021_salin.dart';
part 'm022_terjemahan.dart';
part 'm023_kalimat.dart';
part 'm024_baris.dart';
part 'm025_judul.dart';
part 'm026_tautan.dart';
part 'm027_tombol.dart';
part 'm028_daftar.dart';
part 'm029_kontrol.dart';
part 'm030_gamelan.dart';
part 'm031_ketuk.dart';
part 'm032_melodi.dart';
part 'm033_campuran.dart';
part 'm034_atassuara.dart';
part 'm035_bawahsuara.dart';
part 'm036_kirisuara.dart';
part 'm037_kanansuara.dart';
part 'm038_lanjutsuara.dart';
part 'm039_baliksuara.dart';
part 'm040_pilihsuara.dart';
part 'm041_tekansuara.dart';
part 'm042_salahsuara.dart';
part 'm043_kembalisuara.dart';
part 'm044_notifsuara.dart';
part 'm045_fokussuara.dart';
part 'm046_guliratassuara.dart';
part 'm047_gulirbawahsuara.dart';
part 'm048_halamansuara.dart';
part 'm049_dialogsuara.dart';
part 'm050_salinbunyisuara.dart';
part 'm051_tempelsuara.dart';
part 'm052_kerassuara.dart';
part 'm053_pelansuara.dart';
part 'm054_mulaisuara.dart';
part 'm055_berhentisuara.dart';
part 'm056_casmasuksuara.dart';
part 'm057_cascabutsuara.dart';
part 'm058_bateraisuara.dart';
part 'm059_papansuara.dart';
part 'm060_gestursuara.dart';
part 'm061_terjemahsuara.dart';
part 'm062_atasbunyi.dart';
part 'm063_bawahbunyi.dart';
part 'm064_kiribunyi.dart';
part 'm065_kananbunyi.dart';
part 'm066_lanjutbunyi.dart';
part 'm067_balikbunyi.dart';
part 'm068_pilihbunyi.dart';
part 'm069_tekanbunyi.dart';
part 'm070_salahbunyi.dart';
part 'm071_kembalibunyi.dart';
part 'm072_notifbunyi.dart';
part 'm073_fokusbunyi.dart';
part 'm074_guliratasbunyi.dart';
part 'm075_gulirbawahbunyi.dart';
part 'm076_halamanbunyi.dart';
part 'm077_dialogbunyi.dart';
part 'm078_salinbunyibunyi.dart';
part 'm079_tempelbunyi.dart';
part 'm080_kerasbunyi.dart';
part 'm081_pelanbunyi.dart';
part 'm082_mulaibunyi.dart';
part 'm083_berhentibunyi.dart';
part 'm084_casmasukbunyi.dart';
part 'm085_cascabutbunyi.dart';
part 'm086_bateraibunyi.dart';
part 'm087_papanbunyi.dart';
part 'm088_gesturbunyi.dart';
part 'm089_terjemahbunyi.dart';
part 'm090_getargeser.dart';
part 'm091_getarpilih.dart';
part 'm092_getarkembali.dart';
part 'm093_getarsalah.dart';
part 'm094_getarnotif.dart';
part 'm095_getarfokus.dart';
part 'm096_getarklik.dart';
part 'm097_getartekan.dart';
part 'm098_getargulir.dart';
part 'm099_getarjendela.dart';
part 'm100_kapital.dart';
part 'm101_tandabaca.dart';
part 'm102_angka.dart';
part 'm103_uang.dart';
part 'm104_persen.dart';
part 'm105_url.dart';
part 'm106_surel.dart';
part 'm107_tagar.dart';
part 'm108_sebut.dart';
part 'm109_kurung.dart';
part 'm110_kutip.dart';
part 'm111_miring.dart';
part 'm112_titik.dart';
part 'm113_koma.dart';
part 'm114_singkatan.dart';
part 'm115_emojinama.dart';
part 'm116_emojihapus.dart';
part 'm117_telepon.dart';
part 'm118_tanggalucap.dart';
part 'm119_jamucap.dart';
part 'm120_barisbaru.dart';
part 'm121_spasi.dart';
part 'm122_panjang.dart';
part 'm123_ulangi.dart';
part 'm124_cepatutama.dart';
part 'm125_nadautama.dart';
part 'm126_volumeutama.dart';
part 'm127_cepatnotif.dart';
part 'm128_nadanotif.dart';
part 'm129_volumenotif.dart';
part 'm130_cepatobrolan.dart';
part 'm131_nadaobrolan.dart';
part 'm132_volumeobrolan.dart';
part 'm133_cepatpanggilan.dart';
part 'm134_nadapanggilan.dart';
part 'm135_volumepanggilan.dart';
part 'm136_cepatjudul.dart';
part 'm137_nadajudul.dart';
part 'm138_volumejudul.dart';
part 'm139_cepatdaftar.dart';
part 'm140_nadadaftar.dart';
part 'm141_volumedaftar.dart';
part 'm142_posisi.dart';
part 'm143_jumlah.dart';
part 'm144_peran.dart';
part 'm145_centang.dart';
part 'm146_terpilih.dart';
part 'm147_terbuka.dart';
part 'm148_aktifinfo.dart';
part 'm149_fokusinfo.dart';
part 'm150_klikinfo.dart';
part 'm151_tekaninfo.dart';
part 'm152_gulirinfo.dart';
part 'm153_editinfo.dart';
part 'm154_sandiinfo.dart';
part 'm155_tingkat.dart';
part 'm156_koleksi.dart';
part 'm157_barisinfo.dart';
part 'm158_kolominfo.dart';
part 'm159_petunjukinfo.dart';
part 'm160_salahinfo.dart';
part 'm161_idinfo.dart';
part 'm162_jendela.dart';
part 'm163_konten.dart';
part 'm164_gulir.dart';
part 'm165_fokus.dart';
part 'm166_klik.dart';
part 'm167_tekan.dart';
part 'm168_tulis.dart';
part 'm169_pesan.dart';
part 'm170_panggilan.dart';
part 'm171_sistem.dart';
part 'm172_media.dart';
part 'm173_promosi.dart';
part 'm174_sosial.dart';
part 'm175_berita.dart';
part 'm176_belanja.dart';
part 'm177_bank.dart';
part 'm178_baterai.dart';
part 'm179_cas.dart';
part 'm180_waktu.dart';
part 'm181_paket.dart';
part 'm182_salinklip.dart';
part 'm183_salinlayar.dart';
part 'm184_ucapakhir.dart';
part 'm185_ejaakhir.dart';
part 'm186_ulangakhir.dart';
part 'm187_tempel.dart';
part 'm188_potong.dart';
part 'm189_bersihklip.dart';
part 'm190_layarjudul.dart';
part 'm191_layartautan.dart';
part 'm192_layartombol.dart';
part 'm193_layardaftar.dart';
part 'm194_layarkontrol.dart';
part 'm195_layargambar.dart';
part 'm196_layartext.dart';
part 'm197_layarsaklar.dart';
part 'm198_layartab.dart';
part 'm199_layarbilah.dart';

/// Daftar 200 menu ronde 2. Ketuk satu nama untuk membuka layarnya.
class Menu200ListScreen extends StatelessWidget {
  const Menu200ListScreen({super.key, required this.settings, required this.onSettingsChanged});
  final ReaderSettings settings; final Future<void> Function() onSettingsChanged;
  @override Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Ekstra'), actions: <Widget>[TextButton(onPressed: () { Navigator.of(context).push(MaterialPageRoute<void>(builder: (BuildContext x) => const Features3ListScreen())); }, child: const Text('Ronde 3'))]), body: ListView.separated(
      itemCount: menu200Defs.length,
      separatorBuilder: (BuildContext c, int i) => const Divider(height: 1),
      itemBuilder: (BuildContext c, int i) => JieshuoRow(title: menu200Defs[i].name, onTap: () { Navigator.of(c).push(MaterialPageRoute<void>(builder: (BuildContext x) => menu200Screen(i))); }),
    ));
  }
}

Widget menu200Screen(int index) => Menu200Screen(index);

/// Layar satu menu ronde 2: memuat nilai dari SharedPreferences,
/// mengubahnya, menyimpan, lalu mengirim ke layanan lewat setPref.
/// Untuk menu grup suara: menerapkan grup (kunci sound_group) dan
/// mempratinjau arah atas/bawah/kiri/kanan/pilih grup itu.
class Menu200Screen extends StatefulWidget {
  const Menu200Screen(this.index, {super.key}); final int index;
  @override State<Menu200Screen> createState() => _Menu200ScreenState();
}
class _Menu200ScreenState extends State<Menu200Screen> {
  Object? _value; bool _ready = false;
  Menu200Def get def => menu200Defs[widget.index];
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async { final SharedPreferences p = await SharedPreferences.getInstance(); Object? v;
    if (def.kind == 'bool') { v = p.getBool(def.key); } else if (def.kind == 'slider') { v = p.getInt(def.key); } else { v = p.getString(def.key); }
    if (def.kind == 'choice' && def.defaultValue is int) { v = p.getInt(def.key)?.toString() ?? v; if (v == null) { final int? iv = p.getInt(def.key); v = iv?.toString(); } }
    if (mounted) { setState(() { _value = v ?? def.defaultValue; _ready = true; }); } }
  Future<void> _save(Object v) async { final SharedPreferences p = await SharedPreferences.getInstance();
    if (v is bool) { await p.setBool(def.key, v); } else if (v is int) { await p.setInt(def.key, v); } else { await p.setString(def.key, v.toString()); }
    try { await ReaderChannel.setPref(def.key, v); } catch (_) {}
    if (def.kind == 'group') { await p.setString('sound_group', def.defaultValue.toString()); try { await ReaderChannel.setPref('sound_group', def.defaultValue); } catch (_) {} }
    if (mounted) { setState(() { _value = v; }); } }
  Future<void> _previewGroup() async { const List<String> kinds = <String>['up', 'down', 'left', 'right', 'select'];
    for (final String k in kinds) { try { await ReaderChannel.testSound(k); } catch (_) {} await Future<void>.delayed(const Duration(milliseconds: 700)); } }
  @override Widget build(BuildContext context) {
    if (!_ready) { return Scaffold(appBar: AppBar(title: Text(def.name)), body: const Center(child: CircularProgressIndicator())); }
    final List<Widget> children = <Widget>[JieshuoRow(title: def.name, subtitle: def.description)];
    if (def.kind == 'bool') { final bool v = _value == true; children.add(JieshuoRow(title: v ? 'Hidup' : 'Mati', checked: v, onTap: () => _save(!v), onChecked: (bool x) => _save(x))); }
    else if (def.kind == 'slider') { final int v = (_value is int) ? _value as int : 100; children.add(JieshuoRow(title: 'Nilai', value: '$v', onTap: () async { final double? r = await showNumberEditor(context, title: def.name, current: v.toDouble(), min: 25, max: 200, divisions: 35, format: (double x) => '${x.round()}'); if (r != null) { await _save(r.round()); } })); }
    else if (def.kind == 'group') { children.add(JieshuoRow(title: 'Pakai grup ini', onTap: () async { await _save(def.defaultValue); await _previewGroup(); })); children.add(JieshuoRow(title: 'Dengar grup ini', onTap: _previewGroup)); }
    else if (def.kind == 'sound') { final String cur = _value?.toString() ?? ''; final String ev = def.key.replaceFirst('m200_snd_', '');
      children.add(JieshuoRow(title: 'Berkas', value: cur == 'custom' ? 'impor' : (cur.isEmpty ? 'bawaan grup' : 'snd_$cur.ogg'), subtitle: 'Ketuk Dengar untuk mempratinjau berkas ini'));
      children.add(JieshuoRow(title: 'Dengar', onTap: () async { try { if (cur == 'custom') { await ReaderChannel.previewCustomSound(ev); } else if (cur.isNotEmpty) { await ReaderChannel.previewSound(cur); } else { await ReaderChannel.testSound(ev); } } catch (_) {} }));
      children.add(JieshuoRow(title: 'Impor', subtitle: 'Pilih berkas suara dari penyimpanan untuk kejadian ini', onTap: () async { try { final String? nm = await ReaderChannel.importSound(ev); if (nm != null) { await _save('custom'); } } catch (_) {} }));
      for (final String o in <String>['', ...def.options]) { final String label = o.isEmpty ? 'Bawaan grup' : (def.optionLabels[o] ?? o); children.add(JieshuoRow(title: label, checked: cur == o, onTap: () async { await _save(o); if (o.isNotEmpty) { try { await ReaderChannel.previewSound(o); } catch (_) {} } else { try { await ReaderChannel.testSound(ev); } catch (_) {} } }, onChecked: (bool x) async { await _save(o); })); } }
    else { final String cur = _value?.toString() ?? ''; final List<String> opts = def.kind == 'sound' ? <String>['', ...def.options] : def.options;
      for (final String o in opts) { final String label = o.isEmpty ? 'Bawaan grup' : (def.optionLabels[o] ?? o); children.add(JieshuoRow(title: label, checked: cur == o, onTap: () async { await _save(def.kind == 'choice' && def.defaultValue is int ? int.parse(o) : o); if (def.kind == 'sound' && o.isNotEmpty) { try { await ReaderChannel.previewSound(o); } catch (_) {} } }, onChecked: (bool x) async { await _save(def.kind == 'choice' && def.defaultValue is int ? int.parse(o) : o); })); } }
    return JieshuoPage(title: def.name, children: children);
  }
}
