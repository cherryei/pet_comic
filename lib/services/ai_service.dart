import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/comic_story.dart';

/// AI 服务：负责照片分析和故事生成
class AiService {
  final String baseUrl;
  final String apiKey;
  final String model;

  AiService({
    required this.baseUrl,
    required this.apiKey,
    required this.model,
  });

  /// 分析宠物照片，返回宠物描述
  Future<String> analyzePhoto(File photo) async {
    final bytes = await photo.readAsBytes();
    final base64Image = base64Encode(bytes);

    final url = '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/chat/completions';
    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': model,
        'messages': [
          {
            'role': 'system',
            'content': '你是一位宠物专家。请仔细观察这张宠物照片，描述宠物的品种、颜色、姿态、表情和周围环境。用中文回答，简洁明了。'
          },
          {
            'role': 'user',
            'content': [
              {
                'type': 'text',
                'text': '请描述这张宠物照片中的宠物特征。'
              },
              {
                'type': 'image_url',
                'image_url': {
                  'url': 'data:image/jpeg;base64,$base64Image',
                },
              },
            ],
          },
        ],
        'max_tokens': 500,
      }),
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception('API 错误: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final content = data['choices']?[0]?['message']?['content'] as String? ?? '';
    final reasoning = data['choices']?[0]?['message']?['reasoning_content'] as String? ?? '';

    // 优先使用 content，如果没有则使用 reasoning
    return content.isNotEmpty ? content : reasoning;
  }

  /// 根据宠物描述生成四格漫画故事
  Future<ComicStory> generateStory({
    required String petDescription,
    required String style,
  }) async {
    final url = '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/chat/completions';
    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': model,
        'messages': [
          {
            'role': 'system',
            'content': '你是一位创意漫画编剧。根据宠物的描述，创作一个有趣的四格漫画故事。'
                '每格需要：场景描述、动作描述、对话文字（可选）、情绪、图像生成 prompt（英文）。'
                '故事要可爱、有趣、有连贯性。'
                '严格输出 JSON 格式：\n'
                '{"title":"故事标题","panels":['
                '{"scene":"场景","action":"动作","dialogue":"对话","emotion":"情绪","image_prompt":"英文prompt"},'
                '{"scene":"场景","action":"动作","dialogue":"对话","emotion":"情绪","image_prompt":"英文prompt"},'
                '{"scene":"场景","action":"动作","dialogue":"对话","emotion":"情绪","image_prompt":"英文prompt"},'
                '{"scene":"场景","action":"动作","dialogue":"对话","emotion":"情绪","image_prompt":"英文prompt"}'
                ']}'
          },
          {
            'role': 'user',
            'content': '宠物描述：$petDescription\n\n风格：$style\n\n请创作一个四格漫画故事。'
          },
        ],
        'max_tokens': 2000,
        'temperature': 0.8,
      }),
    ).timeout(const Duration(seconds: 60));

    if (response.statusCode != 200) {
      throw Exception('API 错误: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final content = data['choices']?[0]?['message']?['content'] as String? ?? '';
    final reasoning = data['choices']?[0]?['message']?['reasoning_content'] as String? ?? '';

    // 优先使用 content，如果没有则使用 reasoning
    final text = content.isNotEmpty ? content : reasoning;

    try {
      return ComicStory.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } catch (_) {
      final match = RegExp(r'\{.*\}', dotAll: true).firstMatch(text);
      if (match != null) {
        return ComicStory.fromJson(jsonDecode(match.group(0)!) as Map<String, dynamic>);
      }
      throw Exception('无法解析故事');
    }
  }
}
