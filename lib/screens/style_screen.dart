import 'dart:io';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../models/style_config.dart';
import 'generating_screen.dart';

class StyleScreen extends StatelessWidget {
  final File photo;

  const StyleScreen({super.key, required this.photo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Column(
            children: [
              // 顶栏
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.textDark),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text('选择风格',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                  ],
                ),
              ),

              // 照片预览
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.file(photo, fit: BoxFit.cover),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text('选择漫画风格', style: TextStyle(fontSize: 14, color: AppTheme.textGray)),

              // 风格列表
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  itemCount: StyleConfig.presets.length,
                  itemBuilder: (context, index) {
                    final style = StyleConfig.presets[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _styleCard(context, style),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _styleCard(BuildContext context, StyleConfig style) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GeneratingScreen(photo: photo, style: style),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Row(
          children: [
            // 风格图标
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: style.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(style.icon, color: style.color, size: 28),
            ),
            const SizedBox(width: 16),
            // 风格信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(style.name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                  const SizedBox(height: 4),
                  Text(style.description,
                    style: const TextStyle(fontSize: 13, color: AppTheme.textGray)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: AppTheme.textGray.withValues(alpha: 0.5), size: 18),
          ],
        ),
      ),
    );
  }
}
