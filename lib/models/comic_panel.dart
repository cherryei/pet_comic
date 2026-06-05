/// 单格漫画数据
class ComicPanel {
  final String scene;      // 场景描述
  final String action;     // 动作描述
  final String dialogue;   // 对话文字（可选）
  final String emotion;    // 情绪
  final String imagePrompt; // 图像生成 prompt

  ComicPanel({
    required this.scene,
    required this.action,
    this.dialogue = '',
    required this.emotion,
    required this.imagePrompt,
  });

  factory ComicPanel.fromJson(Map<String, dynamic> json) => ComicPanel(
    scene: json['scene'] as String? ?? '',
    action: json['action'] as String? ?? '',
    dialogue: json['dialogue'] as String? ?? '',
    emotion: json['emotion'] as String? ?? '',
    imagePrompt: json['image_prompt'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'scene': scene,
    'action': action,
    'dialogue': dialogue,
    'emotion': emotion,
    'image_prompt': imagePrompt,
  };
}
