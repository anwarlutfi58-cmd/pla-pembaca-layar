import 'package:flutter/material.dart';
import 'package:pla_pembaca_layar/models/menu200_registry.dart';
import 'package:pla_pembaca_layar/models/reader_settings.dart';
import 'package:pla_pembaca_layar/screens/menu200/menu200_screens.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';

/// Layar Cari: mencari di antara 200 menu Ekstra menurut namanya,
/// lalu membuka layar menu yang dipilih. Pencarian nyata terhadap
/// registry menu, bukan pajangan.
class MenuSearchScreen extends StatefulWidget {
  const MenuSearchScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final ReaderSettings settings;
  final Future<void> Function() onSettingsChanged;

  @override
  State<MenuSearchScreen> createState() => _MenuSearchScreenState();
}

class _MenuSearchScreenState extends State<MenuSearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final String q = _query.trim().toLowerCase();
    final List<int> hits = <int>[
      for (int i = 0; i < menu200Defs.length; i++)
        if (q.isEmpty || menu200Defs[i].name.toLowerCase().contains(q)) i,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Cari')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Cari menu',
                border: OutlineInputBorder(),
              ),
              onChanged: (String v) {
                setState(() {
                  _query = v;
                });
              },
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: hits.length,
              separatorBuilder: (BuildContext c, int i) =>
                  const Divider(height: 1),
              itemBuilder: (BuildContext c, int i) {
                final int index = hits[i];
                return JieshuoRow(
                  title: menu200Defs[index].name,
                  onTap: () {
                    Navigator.of(c).push(
                      MaterialPageRoute<void>(
                        builder: (BuildContext x) => menu200Screen(index),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
