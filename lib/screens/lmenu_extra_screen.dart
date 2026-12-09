import 'package:flutter/material.dart';

import 'lmenu_editor.dart';

/// Layar pengatur isi menu gestur L extra (satu berkas sendiri).
class LMenuExtraScreen extends StatelessWidget {
  const LMenuExtraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LMenuEditor(kind: 'extra', title: 'Menu atas kiri');
  }
}
