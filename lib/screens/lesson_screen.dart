import 'package:flutter/material.dart';
import 'package:pla_pembaca_layar/screens/gestures_screen.dart';
import 'package:pla_pembaca_layar/widgets/jieshuo_list.dart';


class LessonScreen extends StatelessWidget {
  const LessonScreen({
    super.key,
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Text(
            body,
            style: const TextStyle(fontSize: 18, height: 1.7),
          ),
        ],
      ),
    );
  }
}
