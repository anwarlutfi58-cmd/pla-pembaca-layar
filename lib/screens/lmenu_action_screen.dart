import 'package:flutter/material.dart';

import 'lmenu_editor.dart';

/// Layar pengatur isi menu gestur L action (satu berkas sendiri).
class LMenuActionScreen extends StatelessWidget {
  const LMenuActionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LMenuEditor(kind: 'action', title: 'Menu atas kanan');
  }
}
