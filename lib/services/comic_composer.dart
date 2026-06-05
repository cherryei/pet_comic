import 'dart:typed_data';
import 'package:image/image.dart' as img;

/// 四宫格合成服务
class ComicComposer {
  /// 合成四宫格（2x2 布局）
  static Future<Uint8List> composeGrid({
    required List<Uint8List> images,
    int padding = 20,
    int borderRadius = 16,
    int gap = 12,
  }) async {
    if (images.length != 4) {
      throw Exception('需要恰好 4 张图片');
    }

    // 解码所有图片
    final decoded = images.map((bytes) => img.decodeImage(bytes)!).toList();

    // 统一尺寸（使用第一张图的尺寸）
    final cellWidth = decoded[0].width;
    final cellHeight = decoded[0].height;

    // 计算总画布尺寸
    final canvasWidth = cellWidth * 2 + gap + padding * 2;
    final canvasHeight = cellHeight * 2 + gap + padding * 2;

    // 创建画布
    final canvas = img.Image(
      width: canvasWidth,
      height: canvasHeight,
      numChannels: 4,
    );

    // 填充白色背景
    img.fill(canvas, color: img.ColorRgb8(255, 255, 255));

    // 放置 4 张图片
    for (int i = 0; i < 4; i++) {
      final row = i ~/ 2;
      final col = i % 2;
      final x = padding + col * (cellWidth + gap);
      final y = padding + row * (cellHeight + gap);

      // 缩放到统一尺寸
      final resized = img.copyResize(
        decoded[i],
        width: cellWidth,
        height: cellHeight,
        interpolation: img.Interpolation.linear,
      );

      // 绘制圆角
      final rounded = _roundCorners(resized, borderRadius);

      // 合成到画布
      img.compositeImage(canvas, rounded, dstX: x, dstY: y);
    }

    return img.encodePng(canvas);
  }

  /// 添加圆角
  static img.Image _roundCorners(img.Image image, int radius) {
    final result = img.Image(
      width: image.width,
      height: image.height,
      numChannels: 4,
    );

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);

        // 检查是否在圆角区域
        bool inCorner = false;
        double dist = 0;

        // 左上角
        if (x < radius && y < radius) {
          dist = _distance(x, y, radius, radius);
          inCorner = true;
        }
        // 右上角
        else if (x >= image.width - radius && y < radius) {
          dist = _distance(x, y, image.width - radius - 1, radius);
          inCorner = true;
        }
        // 左下角
        else if (x < radius && y >= image.height - radius) {
          dist = _distance(x, y, radius, image.height - radius - 1);
          inCorner = true;
        }
        // 右下角
        else if (x >= image.width - radius && y >= image.height - radius) {
          dist = _distance(x, y, image.width - radius - 1, image.height - radius - 1);
          inCorner = true;
        }

        if (inCorner && dist > radius) {
          // 圆角外区域设为透明
          result.setPixelRgba(x, y, 255, 255, 255, 0);
        } else {
          result.setPixel(x, y, pixel);
        }
      }
    }

    return result;
  }

  static double _distance(int x1, int y1, int x2, int y2) {
    return ((x1 - x2) * (x1 - x2) + (y1 - y2) * (y1 - y2)).toDouble().sqrt();
  }
}

extension on double {
  double sqrt() {
    double guess = this / 2;
    for (int i = 0; i < 20; i++) {
      guess = (guess + this / guess) / 2;
    }
    return guess;
  }
}
