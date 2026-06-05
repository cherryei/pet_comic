import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../models/comic_story.dart';
import '../models/style_config.dart';
import '../services/comic_composer.dart';

class ResultScreen extends StatefulWidget {
  final ComicStory story;
  final List<Uint8List> images;
  final StyleConfig style;

  const ResultScreen({
    super.key,
    required this.story,
    required this.images,
    required this.style,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _showGrid = true; // true=四宫格, false=单张
  Uint8List? _gridImage;
  bool _composing = false;

  @override
  void initState() {
    super.initState();
    _composeGrid();
  }

  Future<void> _composeGrid() async {
    setState(() => _composing = true);
    try {
      final grid = await ComicComposer.composeGrid(images: widget.images);
      if (mounted) setState(() { _gridImage = grid; _composing = false; });
    } catch (e) {
      if (mounted) setState(() => _composing = false);
    }
  }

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
                    Expanded(
                      child: Text(widget.story.title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                        overflow: TextOverflow.ellipsis),
                    ),
                    // 切换按钮
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _viewModeButton('四宫格', _showGrid, () => setState(() => _showGrid = true)),
                          _viewModeButton('单张', !_showGrid, () => setState(() => _showGrid = false)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 内容区
              Expanded(
                child: _showGrid ? _gridView() : _singleView(),
              ),

              // 底部按钮
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            foregroundColor: AppTheme.primary,
                          ),
                          onPressed: () {
                            // TODO: 保存到相册
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('保存功能开发中'), behavior: SnackBarBehavior.floating),
                            );
                          },
                          icon: const Icon(Icons.save_alt_rounded),
                          label: const Text('保存'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: AppTheme.softShadow,
                        ),
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            // TODO: 分享功能
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('分享功能开发中'), behavior: SnackBarBehavior.floating),
                            );
                          },
                          icon: const Icon(Icons.share_rounded),
                          label: const Text('分享'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _viewModeButton(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppTheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppTheme.textGray,
          )),
      ),
    );
  }

  Widget _gridView() {
    if (_composing) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_gridImage == null) {
      return const Center(child: Text('合成失败'));
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.memory(_gridImage!, fit: BoxFit.contain),
      ),
    );
  }

  Widget _singleView() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.images.length,
      itemBuilder: (context, index) {
        final panel = widget.story.panels[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 图片
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Image.memory(
                    widget.images[index],
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                // 文字
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('第 ${index + 1} 格',
                        style: TextStyle(fontSize: 12, color: widget.style.color, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(panel.scene,
                        style: const TextStyle(fontSize: 14, color: AppTheme.textDark)),
                      if (panel.dialogue.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: widget.style.color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('💬 ${panel.dialogue}',
                            style: TextStyle(fontSize: 13, color: widget.style.color)),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
