import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/refreshable_feed_widget.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('空列表可下拉刷新并展示重新读取的结果', (tester) async {
    var count = 0;
    var refreshCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => RefreshableFeed(
              itemCount: count,
              empty: const Center(child: Text('暂无数据')),
              onRefresh: () async {
                refreshCount++;
                setState(() => count = 1);
                return true;
              },
              builder: (context, visibleCount) => ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: visibleCount,
                itemBuilder: (context, index) => const Text('最新数据'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
    await tester.pumpAndSettle();

    expect(refreshCount, 1);
    expect(find.text('最新数据'), findsOneWidget);
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('$platform 推荐页抵达末尾后上拉追加整屏卡片', (tester) async {
      final controller = PageController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: platform),
          home: Scaffold(
            body: RefreshableFeed(
              itemCount: 14,
              empty: const SizedBox(),
              onRefresh: () async => true,
              builder: (context, visibleCount) => PageView.builder(
                controller: controller,
                scrollDirection: Axis.vertical,
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: visibleCount,
                itemBuilder: (context, index) =>
                    Center(child: Text('推荐 ${index + 1}')),
              ),
            ),
          ),
        ),
      );
      controller.jumpToPage(5);
      await tester.pumpAndSettle();
      expect(find.text('推荐 6'), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(0, -400));
      await tester.pumpAndSettle();

      final pages = tester.widget<PageView>(find.byType(PageView));
      expect(pages.childrenDelegate.estimatedChildCount, 12);
      controller.jumpToPage(6);
      await tester.pumpAndSettle();
      expect(find.text('推荐 7'), findsOneWidget);

      controller.jumpToPage(0);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(PageView), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<PageView>(find.byType(PageView))
            .childrenDelegate
            .estimatedChildCount,
        6,
      );
    });
  }
}
