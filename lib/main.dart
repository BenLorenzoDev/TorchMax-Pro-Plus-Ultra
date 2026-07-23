import 'package:flutter/material.dart';

import 'flashlight_screen.dart';

void main() {
  runApp(const FlashOnSaleApp());
}

class FlashOnSaleApp extends StatelessWidget {
  const FlashOnSaleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TorchMax Pro+ Ultra',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFFFFC107),
        scaffoldBackgroundColor: const Color(0xFF0A0A0F),
      ),
      home: const FlashlightScreen(),
    );
  }
}
