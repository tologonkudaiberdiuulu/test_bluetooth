import 'package:flutter/material.dart';

import 'transfer/home_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Переводы рядом',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF12B76A)),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}
