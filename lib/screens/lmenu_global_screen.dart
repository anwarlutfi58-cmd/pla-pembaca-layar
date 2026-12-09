import 'package:flutter/material.dart';

import 'lmenu_editor.dart';

/// Layar pengatur isi menu gestur L global (satu berkas sendiri).
class LMenuGlobalScreen extends StatelessWidget {
  const LMenuGlobalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LMenuEditor(kind: 'global', title: 'Menu bawah kanan');
  }
}
