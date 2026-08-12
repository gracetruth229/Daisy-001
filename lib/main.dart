import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const ToeicVocabApp());
}

class ToeicVocabApp extends StatelessWidget {
  const ToeicVocabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TOEIC 단어장',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
