import 'package:flutter/material.dart';

import 'screens/diary_screen.dart';

void main() => runApp(const PhotoDiaryApp());

class PhotoDiaryApp extends StatelessWidget {
  const PhotoDiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Narxoz Photo Journal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const DiaryScreen(),
    );
  }
}
