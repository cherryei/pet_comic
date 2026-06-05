import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pet_comic/screens/home_screen.dart';

void main() {
  testWidgets('首页能正常加载', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump();

    expect(find.text('🎨 宠物漫画'), findsOneWidget);
    expect(find.text('点击上传宠物照片'), findsOneWidget);
  });
}
