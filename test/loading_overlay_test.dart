import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/loading_overlay.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final shouldFail in [false, true]) {
    testWidgets('提交期间拦截重复点击，结束后清除加载框（失败 $shouldFail）', (tester) async {
      final request = Completer<void>();
      var calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  calls++;
                  try {
                    await LoadingOverlay.during(
                      context,
                      () => request.future,
                      label: '正在保存…',
                    );
                  } on StateError {
                    // 失败提示由业务调用方展示。
                  }
                },
                child: const Text('保存'),
              ),
            ),
          ),
        ),
      );

      final button = find.text('保存');
      await tester.tap(button);
      await tester.pump();
      expect(find.text('正在保存…'), findsOneWidget);
      await tester.tap(button, warnIfMissed: false);
      expect(calls, 1);

      if (shouldFail) {
        request.completeError(StateError('保存失败'));
      } else {
        request.complete();
      }
      await tester.pumpAndSettle();
      expect(find.text('正在保存…'), findsNothing);
      expect(button.hitTestable(), findsOneWidget);
    });
  }
}
