import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

/// 图像生成服务
class ImageGenService {
  final String baseUrl;
  final String apiKey;
  final String model;

  ImageGenService({
    required this.baseUrl,
    required this.apiKey,
    required this.model,
  });

  /// 生成单张图片，返回 base64 编码的图片数据
  Future<Uint8List> generateImage({
    required String prompt,
  }) async {
    String url = baseUrl.replaceAll(RegExp(r'/+$'), '');
    url += '/chat/completions';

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
            'role': 'user',
            'content': 'Generate an image: $prompt',
          },
        ],
        'max_tokens': 4096,
      }),
    ).timeout(const Duration(seconds: 120));

    if (response.statusCode != 200) {
      throw Exception('图像生成失败: ${response.statusCode} ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final content = data['choices']?[0]?['message']?['content'];

    // 解析响应内容
    if (content is List) {
      // 多模态响应：提取图片
      for (final item in content) {
        if (item is Map && item['type'] == 'image_url') {
          final imageUrl = item['image_url']?['url'] as String?;
          if (imageUrl != null && imageUrl.startsWith('data:image')) {
            // 提取 base64 数据
            final parts = imageUrl.split(',');
            if (parts.length >= 2) {
              return base64Decode(parts[1]);
            }
          }
        }
      }
    } else if (content is String) {
      // 尝试解析为 base64
      if (content.startsWith('data:image')) {
        final parts = content.split(',');
        if (parts.length >= 2) {
          return base64Decode(parts[1]);
        }
      }
    }

    throw Exception('未找到图片数据');
  }

  /// 批量生成 4 张图片
  Future<List<Uint8List>> generateComicPanels({
    required List<String> prompts,
    Function(int, int)? onProgress,
  }) async {
    final images = <Uint8List>[];
    for (int i = 0; i < prompts.length; i++) {
      onProgress?.call(i + 1, prompts.length);
      final image = await generateImage(prompt: prompts[i]);
      images.add(image);
    }
    return images;
  }
}
