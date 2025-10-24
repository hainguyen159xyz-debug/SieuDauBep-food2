// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_2/screens/main_menu_screen.dart'; // Đổi tên package nếu cần

void main() {
  runApp(const SieuDauBepApp());
}

class SieuDauBepApp extends StatelessWidget {
  const SieuDauBepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Siêu Đầu Bếp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        fontFamily: 'Roboto',
      ),
      // Màn hình chính của bạn
      home: const MainMenuScreen(),
    );
  }
}
