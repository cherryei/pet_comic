import 'comic_panel.dart';

/// 四格漫画故事
class ComicStory {
  final String title;           // 故事标题
  final List<ComicPanel> panels; // 4格内容
  final String style;           // 风格
  final String? petDescription; // 宠物描述

  ComicStory({
    required this.title,
    required this.panels,
    required this.style,
    this.petDescription,
  });

  factory ComicStory.fromJson(Map<String, dynamic> json) => ComicStory(
    title: json['title'] as String? ?? '无题',
    panels: (json['panels'] as List?)
        ?.map((p) => ComicPanel.fromJson(p as Map<String, dynamic>))
        .toList() ?? [],
    style: json['style'] as String? ?? 'cartoon',
    petDescription: json['pet_description'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'panels': panels.map((p) => p.toJson()).toList(),
    'style': style,
    'pet_description': petDescription,
  };
}
