import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../models/style_config.dart';
import '../models/comic_story.dart';
import '../services/ai_service.dart';
import '../services/image_gen_service.dart';
import 'result_screen.dart';

class GeneratingScreen extends StatefulWidget {
  final File photo;
  final StyleConfig style;

  const GeneratingScreen({super.key, required this.photo, required this.style});

  @override
  State<GeneratingScreen> createState() => _GeneratingScreenState();
}

class _GeneratingScreenState extends State<GeneratingScreen> {
  String _status = '正在分析宠物...';
  double _progress = 0;
  String? _error;
  ComicStory? _story;
  List<Uint8List>? _images;

  // API 配置
  static const _llmBaseUrl = 'https://token-plan-cn.xiaomimimo.com/v1';
  static const _llmApiKey = 'tp-caddnxry1hwbs9505771k79bch9ic0wbxs0dbvn9jmuil6zs';
  static const _llmModel = 'mimo-v2.5-pro';

  static const _imgBaseUrl = 'https://aiinterface.site/v1';
  static const _imgApiKey = 'sk-mQ9tfhuB1ApLha0MTBE5pCxIZmbCei3Spg4VSS0NY4xrTvEX';
  static const _imgModel = 'gpt-5-mini-image';

  @override
  void initState() {
    super.initState();
    _generate();
  }

  Future<void> _generate() async {
    try {
      final aiService = AiService(baseUrl: _llmBaseUrl, apiKey: _llmApiKey, model: _llmModel);
      final imgService = ImageGenService(baseUrl: _imgBaseUrl, apiKey: _imgApiKey, model: _imgModel);

      // Step 1: 分析宠物照片
      setState(() => _status = '正在分析宠物特征...');
      final petDesc = await aiService.analyzePhoto(widget.photo);
      if (!mounted) return;

      // Step 2: 生成故事
      setState(() => _status = '正在创作故事...');
      _story = await aiService.generateStory(
        petDescription: petDesc,
        style: widget.style.name,
      );
      if (!mounted) return;

      // Step 3: 生成图片
      setState(() => _status = '正在生成漫画...');
      _images = await imgService.generateComicPanels(
        prompts: _story!.panels.map((p) => '${widget.style.promptPrefix}${p.imagePrompt}${widget.style.promptSuffix}').toList(),
        onProgress: (current, total) {
          if (mounted) {
            setState(() {
              _progress = current / total;
              _status = '正在生成第 $current/$total 格...';
            });
          }
        },
      );
      if (!mounted) return;

      // Step 4: 完成
      setState(() {
        _progress = 1.0;
        _status = '生成完成！';
      });

      // 跳转结果页
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            story: _story!,
            images: _images!,
            style: widget.style,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '生成失败: $e';
          _status = '出错了';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 动画图标
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.3),
                        blurRadius: 30,
                        offset: const Offset(0, 15),
                      )],
                    ),
                    child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 60),
                  ),
                  const SizedBox(height: 32),

                  // 状态文字
                  Text(_status,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                  const SizedBox(height: 24),

                  // 进度条
                  if (_error == null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _progress,
                        minHeight: 10,
                        backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
                        valueColor: const AlwaysStoppedAnimation(AppTheme.primary),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('${(_progress * 100).toInt()}%',
                      style: const TextStyle(fontSize: 14, color: AppTheme.textGray)),
                  ],

                  // 错误信息
                  if (_error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(_error!, style: const TextStyle(color: Colors.red)),
                    ),
                    const SizedBox(height: 24),
                    TextButton.icon(
                      onPressed: () {
                        setState(() { _error = null; _progress = 0; });
                        _generate();
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('重试'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
