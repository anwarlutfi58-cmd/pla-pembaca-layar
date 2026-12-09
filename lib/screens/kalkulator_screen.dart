import 'package:flutter/material.dart';

import '../services/reader_channel.dart';

/// Kalkulator bicara (ekstensi): evaluasi ekspresi + - * / ( )
/// dengan parser sederhana, hasil ditampilkan dan diucapkan.
class KalkulatorScreen extends StatefulWidget {
  const KalkulatorScreen({super.key});

  @override
  State<KalkulatorScreen> createState() => _KalkulatorScreenState();
}

class _KalkulatorScreenState extends State<KalkulatorScreen> {
  final TextEditingController _input = TextEditingController();
  String _result = '';

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _hitung() {
    try {
      final double v = _Parser(_input.text).parse();
      final String text = v == v.roundToDouble()
          ? v.toInt().toString()
          : v.toString();
      setState(() => _result = 'Hasil: $text');
      ReaderChannel.speak('Hasilnya $text');
    } catch (_) {
      setState(() => _result = 'Ekspresi tidak dikenal.');
      ReaderChannel.speak('Ekspresi tidak dikenal.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kalkulator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _input,
            keyboardType: TextInputType.text,
            decoration: const InputDecoration(
              labelText: 'Ekspresi, contoh 12*3+4',
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _hitung,
            child: const Text('Hitung'),
          ),
          ListTile(title: Text(_result)),
        ],
      ),
    );
  }
}

class _Parser {
  _Parser(String input) : _s = input.replaceAll(' ', '').replaceAll(',', '.');

  final String _s;
  int _i = 0;

  double parse() {
    final double v = _expr();
    if (_i != _s.length) {
      throw const FormatException('sisa');
    }
    return v;
  }

  double _expr() {
    double v = _term();
    while (_i < _s.length && (_s[_i] == '+' || _s[_i] == '-')) {
      final String op = _s[_i++];
      final double r = _term();
      v = op == '+' ? v + r : v - r;
    }
    return v;
  }

  double _term() {
    double v = _factor();
    while (_i < _s.length && (_s[_i] == '*' || _s[_i] == '/')) {
      final String op = _s[_i++];
      final double r = _factor();
      v = op == '*' ? v * r : v / r;
    }
    return v;
  }

  double _factor() {
    if (_i < _s.length && _s[_i] == '(') {
      _i++;
      final double v = _expr();
      if (_i >= _s.length || _s[_i] != ')') {
        throw const FormatException('kurung');
      }
      _i++;
      return v;
    }
    if (_i < _s.length && _s[_i] == '-') {
      _i++;
      return -_factor();
    }
    final int start = _i;
    while (_i < _s.length &&
        '0123456789.'.contains(_s[_i])) {
      _i++;
    }
    if (start == _i) {
      throw const FormatException('angka');
    }
    return double.parse(_s.substring(start, _i));
  }
}
