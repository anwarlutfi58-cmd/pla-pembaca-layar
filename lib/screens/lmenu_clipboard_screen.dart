import 'package:flutter/material.dart';

import 'lmenu_editor.dart';

/// Layar pengatur isi menu gestur L clipboard (satu berkas sendiri).
class LMenuClipboardScreen extends StatelessWidget {
  const LMenuClipboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LMenuEditor(kind: 'clipboard', title: 'Menu bawah kiri');
  }
}
