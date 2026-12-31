import 'package:flutter_ios_youbanliao2/app/config/app_globals.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/app_router.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/data/mock/community_mock_repository.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/session_gate_page.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('活动报名从首页联动至我的活动并跨 Repository 保留', (tester) async {
    await tester.binding.setSurfaceSize(const Size(375, 812));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final directory = Directory.systemTemp.createTempSync();
    addTearDown(() => directory.deleteSync(recursive: true));
    final seed = File('assets/community/seed.json').readAsStringSync();
    final file = File('${directory.path}/state.json');
    final repository = DiskCommunityRepository(file, () async => seed);
    await tester.runAsync(() => repository.signIn('18800000000'));
    final container = ProviderContainer(
      overrides: [
        communityRepositoryProvider.overrideWith((ref) async => repository),
      ],
    );
    addTearDown(container.dispose);
    await tester.runAsync(() => container.read(communityProvider.future));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: CommunityHome(),
          onGenerateRoute: AppRouter.onGenerateRoute,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('此刻有局'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('报名').first);
      final controller = container.read(communityProvider.notifier);
      await controller.run((repo) => repo.read());
    });
    await tester.pumpAndSettle();
    expect(find.text('已报名'), findsOneWidget);
    await tester.tap(find.text('我的').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('我的活动'));
    await tester.pumpAndSettle();
    expect(find.text('周末爬山，爱好者速来！'), findsOneWidget);
    expect(find.text('已完成'), findsOneWidget);
    final loaded = await tester.runAsync(
      () => DiskCommunityRepository(file, () async => seed).read(),
    );
    expect(loaded!.has(Reaction.join, 'hike'), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('登录后发布动态并在详情中添加评论', (tester) async {
    await tester.binding.setSurfaceSize(const Size(375, 812));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final directory = Directory.systemTemp.createTempSync();
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/state.json');
    final seed = File('assets/community/seed.json').readAsStringSync();
    final repository = DiskCommunityRepository(file, () async => seed);
    final container = ProviderContainer(
      overrides: [
        communityRepositoryProvider.overrideWith((ref) async => repository),
      ],
    );
    addTearDown(container.dispose);
    await tester.runAsync(() => container.read(communityProvider.future));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: globalKeyNavigatorKey,
          home: const CommunityHome(),
          onGenerateRoute: AppRouter.onGenerateRoute,
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> persistedTap(Finder button) async {
      await tester.runAsync(() async {
        await tester.tap(button);
        await container
            .read(communityProvider.notifier)
            .run((repo) => repo.read());
      });
      await tester.pumpAndSettle();
    }

    expect(find.text('此刻有局'), findsOneWidget);
    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('发送验证码'));
    await tester.pump();
    expect(find.text('请输入有效的手机号'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '18800000000');
    await tester.tap(find.text('发送验证码'));
    await tester.pump();
    expect(find.text('验证码发送成功'), findsOneWidget);
    expect(find.text('60秒后重发'), findsOneWidget);
    expect(find.text('发送验证码'), findsNothing);

    await tester.tap(find.text('60秒后重发'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('59秒后重发'), findsOneWidget);
    await tester.pump(const Duration(seconds: 59));
    expect(find.text('验证码发送成功'), findsNothing);
    expect(find.text('发送验证码'), findsOneWidget);
    await tester.tap(find.text('发送验证码'));
    await tester.pump();
    expect(find.text('验证码发送成功'), findsOneWidget);
    expect(find.text('60秒后重发'), findsOneWidget);
    expect(find.textContaining('8888'), findsNothing);
    final codeField = find.byType(TextField).last;
    await tester.enterText(codeField, '88888');
    expect(tester.widget<TextField>(codeField).controller!.text, '8888');
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await persistedTap(find.text('登录'));
    expect(find.text('我的活动'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));

    await tester.tap(find.text('发现'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('发布动态'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '测试动态发布');
    await persistedTap(find.byKey(const ValueKey('entry-editor-submit')));
    await tester.tap(find.text('广场'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('测试动态发布'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '测试评论联动');
    await persistedTap(find.text('发送'));
    expect(find.text('测试评论联动'), findsOneWidget);

    final loaded = await tester.runAsync(
      () => DiskCommunityRepository(file, () async => seed).read(),
    );
    final entry = loaded!.entries.firstWhere(
      (entry) => entry.title == '测试动态发布',
    );
    expect(loaded.comments.last.target, entry.id);
    expect(loaded.comments.last.text, '测试评论联动');
    expect(tester.takeException(), isNull);
  });
}
