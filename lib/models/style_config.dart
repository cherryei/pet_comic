import 'package:flutter/material.dart';

/// 漫画风格配置
class StyleConfig {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final String promptPrefix;  // 图像生成 prompt 前缀
  final String promptSuffix;  // 图像生成 prompt 后缀

  StyleConfig({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.promptPrefix,
    required this.promptSuffix,
  });

  /// 预设风格列表
  static List<StyleConfig> get presets => [
    StyleConfig(
      id: 'cartoon',
      name: '卡通可爱',
      description: 'Q版大头、圆润线条、鲜艳配色',
      icon: Icons.emoji_emotions_rounded,
      color: const Color(0xFFFF6B9D),
      promptPrefix: 'A cute cartoon illustration, chibi style, big head, round lines, bright colors, ',
      promptSuffix: ', adorable, kawaii, high quality, detailed',
    ),
    StyleConfig(
      id: 'manga',
      name: '日漫风格',
      description: '日式漫画、表情符号、对话气泡',
      icon: Icons.auto_stories_rounded,
      color: const Color(0xFF6C5CE7),
      promptPrefix: 'A Japanese manga style illustration, anime style, expressive eyes, ',
      promptSuffix: ', manga art, clean lines, high quality',
    ),
    StyleConfig(
      id: 'realistic',
      name: '写实插画',
      description: '保留宠物特征、艺术化处理',
      icon: Icons.brush_rounded,
      color: const Color(0xFF00B894),
      promptPrefix: 'A realistic illustration, artistic style, detailed fur texture, ',
      promptSuffix: ', painterly, artistic, high quality, detailed',
    ),
    StyleConfig(
      id: 'doodle',
      name: '简笔涂鸦',
      description: '简单线条、童趣风格',
      icon: Icons.edit_rounded,
      color: const Color(0xFFFFB347),
      promptPrefix: 'A simple doodle illustration, minimal lines, childish style, ',
      promptSuffix: ', sketch, simple, cute, playful',
    ),
  ];

  /// 根据 ID 获取风格
  static StyleConfig getById(String id) {
    return presets.firstWhere(
      (s) => s.id == id,
      orElse: () => presets.first,
    );
  }
}
