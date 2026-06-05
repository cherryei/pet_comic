import 'package:flutter/material.dart';
import 'theme.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const PetComicApp());
}

class PetComicApp extends StatelessWidget {
  const PetComicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '宠物漫画',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const HomeScreen(),
    );
  }
}
