import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/shared/form/widgets/app_text_field.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('装饰分支应跟随外部控制器和焦点节点的替换', (tester) async {
    final first = TextEditingController(text: 'first');
    final second = TextEditingController(text: 'second');
    final firstFocus = FocusNode();
    final secondFocus = FocusNode();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    addTearDown(firstFocus.dispose);
    addTearDown(secondFocus.dispose);
    Widget host(TextEditingController controller, FocusNode node) =>
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              focusNode: node,
              inputDecoration: const InputDecoration(),
            ),
          ),
        );
    await tester.pumpWidget(host(first, firstFocus));
    await tester.pumpWidget(host(second, secondFocus));
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.controller.text, 'second');
    expect(field.focusNode, same(secondFocus));
  });

  testWidgets('点击输入框外的空白区域时关闭软键盘', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppTextField(inputDecoration: InputDecoration()),
              Expanded(child: SizedBox.expand()),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tapAt(const Offset(100, 200));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
