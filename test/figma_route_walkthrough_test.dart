import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/data/mock/community_mock_repository.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/app_router.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/session_gate_page.dart';
import 'package:flutter_ios_youbanliao2/features/activity/data/enum/invitation_status.dart';
import 'package:flutter_ios_youbanliao2/features/moderation/presentation/pages/report_page.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/app_web_page.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<({ProviderContainer scope, DiskCommunityRepository repo})> start(
  WidgetTester tester, {
  String? phone = '18800000000',
}) async {
  await tester.binding.setSurfaceSize(const Size(375, 812));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final directory = Directory.systemTemp.createTempSync('figma-routes-');
  addTearDown(() => directory.deleteSync(recursive: true));
  final seed = File('assets/community/seed.json').readAsStringSync();
  final repo = DiskCommunityRepository(
    File('${directory.path}/state.json'),
    () async => seed,
  );
  if (phone != null) await tester.runAsync(() => repo.signIn(phone));
  final scope = ProviderContainer(
    overrides: [communityRepositoryProvider.overrideWith((_) async => repo)],
  );
  addTearDown(scope.dispose);
  await tester.runAsync(() => scope.read(communityProvider.future));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: scope,
      child: const MaterialApp(
        home: CommunityHome(),
        onGenerateRoute: AppRouter.onGenerateRoute,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        locale: Locale('zh', 'CN'),
        supportedLocales: [Locale('zh', 'CN')],
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (scope: scope, repo: repo);
}

Future<void> tap(WidgetTester tester, String text) async {
  final target = find.text(text).hitTestable();
  expect(target, findsWidgets, reason: '需要可点击入口：$text');
  await tester.tap(target.first);
  await tester.pumpAndSettle();
}

Future<void> tapWithPostFrameWrite(WidgetTester tester, String name) async {
  // 资料与会话路由首帧会写访客或已读记录，在真实异步区驱动该帧。
  await tester.runAsync(() => tap(tester, name));
  await tester.pumpAndSettle();
}

Future<void> back(WidgetTester tester) async {
  final standard = find.byType(BackButton).hitTestable();
  final custom = find.byTooltip('返回').hitTestable();
  await tester.tap(
    standard.evaluate().isNotEmpty ? standard.first : custom.first,
  );
  await tester.pumpAndSettle();
}

Future<void> cancelSelector(WidgetTester tester) async {
  final originalBack = find.byTooltip('返回').hitTestable();
  if (originalBack.evaluate().isNotEmpty) {
    await tester.tap(originalBack.first);
  } else {
    await tester.tapAt(const Offset(10, 10));
  }
  await tester.pumpAndSettle();
}

void verify(String text) => expect(find.text(text), findsWidgets);

Future<void> openReport(
  WidgetTester tester, {
  required String targetId,
  required bool isContent,
}) async {
  await tester.tap(find.byTooltip('更多').hitTestable());
  await tester.pumpAndSettle();
  verify('拉黑');
  await tap(tester, '举报');
  verify(isContent ? '举报内容' : '举报用户');
  final report = tester.widget<ReportPage>(find.byType(ReportPage));
  expect(report.targetId, targetId);
  expect(report.isContent, isContent);
}

void main() {
  testWidgets('登录和设置在应用内打开相同的腾讯文档', (tester) async {
    Future<void> checkDocument(String label, String title, String url) async {
      await tap(tester, label);
      final page = tester.widget<AppWebPage>(find.byType(AppWebPage));
      expect(page.title, title);
      expect(page.uri, Uri.parse(url));
      await back(tester);
      expect(find.byType(AppWebPage), findsNothing);
    }

    const privacy = 'https://docs.qq.com/doc/DYXVFTFdLakpkbm9z';
    const agreement = 'https://docs.qq.com/doc/DYXp6TWZQQW5XVVB2';
    await start(tester, phone: null);
    await tap(tester, '我的');
    await checkDocument('《隐私政策》', '隐私政策', privacy);
    await checkDocument('《用户协议》', '用户协议', agreement);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    await start(tester);
    await tap(tester, '我的');
    await tap(tester, '设置');
    await checkDocument('隐私政策', '隐私政策', privacy);
    await checkDocument('用户协议', '用户协议', agreement);
  });

  testWidgets('设置无删除入口，个人资料中确认删除后结束会话', (tester) async {
    final fixture = await start(tester);
    final account = fixture.scope.read(communityProvider).value!.currentId!;
    await tap(tester, '我的');
    await tap(tester, '设置');
    expect(find.textContaining('删除'), findsNothing);
    await back(tester);

    await tap(tester, '编辑资料');
    await tester.ensureVisible(find.text('删除账号'));
    await tap(tester, '删除账号');
    verify('删除账号及此设备上的资料、发布内容和互动记录？此操作无法撤销。');
    await tap(tester, '取消');
    expect(fixture.scope.read(communityProvider).value!.currentId, account);

    await tester.runAsync(() async {
      await tap(tester, '删除账号');
      await tester.tap(find.text('确认删除').hitTestable());
      await fixture.scope
          .read(communityProvider.notifier)
          .run((repo) => repo.read());
    });
    await tester.pumpAndSettle();
    verify('此刻有局');
    expect(
      fixture.scope.read(communityProvider).value!.profile(account),
      isNull,
    );
  });

  testWidgets('登录与新用户资料画板的实际入口', (tester) async {
    final fixture = await start(tester, phone: null);
    await tap(tester, '周末爬山，爱好者速来！');
    await tap(tester, '报名');
    verify('欢迎来到趣约聊');
    await tester.enterText(find.byType(TextField).first, '13900139000');
    await tap(tester, '发送验证码');
    await tester.enterText(find.byType(TextField).last, '8888');
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('登录').hitTestable());
      await fixture.scope
          .read(communityProvider.notifier)
          .run((repo) => repo.read());
    });
    await tester.pumpAndSettle();
    verify('完善资料，让同频的搭子认识你');
    expect(find.text('活动地点'), findsNothing);
    await tester.enterText(find.byType(TextField), '新搭子');
    await tap(tester, '请选择你的出生日期');
    verify('你的出生日期');
    expect(find.byType(CupertinoPicker), findsNWidgets(3));
    await tap(tester, '确认');
    await tap(tester, '请选择你的性别');
    verify('你的性别');
    await tap(tester, '女');
    await tap(tester, '确认');
    await tester.runAsync(() async {
      await tester.tap(find.text('进入趣约聊').hitTestable());
      await fixture.scope
          .read(communityProvider.notifier)
          .run((repo) => repo.read());
    });
    await tester.pumpAndSettle();
    verify('此刻有局');
    final saved = await tester.runAsync(
      () => DiskCommunityRepository(
        fixture.repo.file,
        () async => throw StateError('不应重新加载种子'),
      ).read(),
    );
    expect(saved?.me?.name, '新搭子');
    expect(saved?.me?.gender, '女');
    expect(saved?.me?.birthday, isNotEmpty);
  });

  testWidgets('游客浏览首页和发现，账号操作统一进入可返回的登录页', (tester) async {
    final fixture = await start(tester, phone: null);
    final initial = fixture.scope.read(communityProvider).value!;

    Future<void> expectLogin(Finder action) async {
      expect(action.hitTestable(), findsWidgets);
      await tester.tap(action.hitTestable().first);
      await tester.pumpAndSettle();
      verify('欢迎来到趣约聊');
      expect(fixture.scope.read(communityProvider).value!.me, isNull);
      await back(tester);
      expect(find.text('欢迎来到趣约聊'), findsNothing);
    }

    verify('周末爬山，爱好者速来！');
    for (final label in ['消息', '我的', '发布', '报名']) {
      await expectLogin(find.text(label));
      verify('此刻有局');
    }
    await tap(tester, '周末爬山，爱好者速来！');
    verify('活动地点');
    for (final label in ['报名', '收藏', '私聊咨询']) {
      await expectLogin(find.text(label));
      verify('活动地点');
    }
    await expectLogin(find.byTooltip('更多'));
    await back(tester);
    await tap(tester, '附近搭子');
    await expectLogin(find.text('发起邀请'));
    await tap(tester, '晚风寄信');
    verify('基本资料');
    await expectLogin(find.text('发消息'));
    await back(tester);

    await tap(tester, '发现');
    await expectLogin(find.text('喜欢'));
    await expectLogin(find.byTooltip('发布动态'));
    await tap(tester, '广场');
    await expectLogin(find.text('关注'));
    await expectLogin(find.byTooltip('通知'));
    await tap(tester, '看完展，沿街慢慢走了一圈');
    await expectLogin(find.byType(TextField));
    await expectLogin(find.text('发送'));
    await expectLogin(find.text('收藏'));
    await expectLogin(find.textContaining('喜欢 '));
    await back(tester);
    verify('看完展，沿街慢慢走了一圈');

    final current = fixture.scope.read(communityProvider).value!;
    expect(current.toJson(), initial.toJson());
    expect(tester.takeException(), isNull);
  });

  testWidgets('首页、附近搭子、搭子资料、更多、聊天和邀请', (tester) async {
    await start(tester);
    verify('此刻有局');
    await tap(tester, '周末爬山，爱好者速来！');
    verify('活动地点');
    await tester.binding.setSurfaceSize(const Size(375, 600));
    await tester.pumpAndSettle();
    final backButton = find.byTooltip('返回').hitTestable();
    final moreButton = find.byTooltip('更多').hitTestable();
    final backPosition = tester.getTopLeft(backButton);
    final morePosition = tester.getTopLeft(moreButton);
    final activityTitle = find.text('周末爬山，爱好者速来！').hitTestable();
    final titlePosition = tester.getTopLeft(activityTitle);
    await tester.drag(activityTitle, const Offset(0, -180));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(activityTitle).dy, lessThan(titlePosition.dy));
    expect(tester.getTopLeft(backButton), backPosition);
    expect(tester.getTopLeft(moreButton), morePosition);
    await openReport(tester, targetId: 'hike', isContent: true);
    await back(tester);
    await tester.tap(backButton);
    await tester.binding.setSurfaceSize(const Size(375, 812));
    await tester.pumpAndSettle();
    await tap(tester, '附近搭子');
    expect(find.textContaining('在线'), findsNothing);
    expect(find.text('演示标记'), findsNothing);
    await tapWithPostFrameWrite(tester, '晚风寄信');
    verify('晚风寄信');
    verify('发消息');
    await openReport(tester, targetId: 'breeze', isContent: false);
    await back(tester);
    await tapWithPostFrameWrite(tester, '发消息');
    verify('发起邀请');
    await tap(tester, '发起邀请');
    verify('我发布的活动');
    await back(tester);
    await back(tester);
    await back(tester);
    await tap(tester, '消息');
    await tap(tester, '活动邀请');
    verify('收到的');
    await tap(tester, '发出的');
    verify('暂无活动邀请');
    await back(tester);
    await tap(tester, '互动消息');
    verify('互动通知');
    await back(tester);
    await tap(tester, '通知');
    verify('系统通知');
  });

  testWidgets('发现、动态详情与发布表单的实际入口', (tester) async {
    await start(tester);
    await tap(tester, '发布');
    verify('发布活动');
    await tap(tester, '活动类型');
    verify('选择活动类型');
    await cancelSelector(tester);
    await tap(tester, '活动时间');
    verify('选择活动时间');
    expect(find.byType(CupertinoPicker), findsNWidgets(5));
    await cancelSelector(tester);
    await tester.scrollUntilVisible(
      find.text('报名截止'),
      190,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(
      find.byType(ListView).hitTestable().first,
      const Offset(0, -280),
    );
    await tester.pumpAndSettle();
    await tap(tester, '报名截止');
    verify('选择报名截止时间');
    expect(find.byType(CupertinoPicker), findsNWidgets(5));
    await cancelSelector(tester);
    await back(tester);
    await tap(tester, '发现');
    verify('推荐');
    final recommendations = find.byType(PageView);
    final videoFeed = tester.widget<PageView>(recommendations);
    expect(videoFeed.childrenDelegate.estimatedChildCount, 6);
    expect(videoFeed.controller!.page, 0);
    await tester.drag(recommendations, const Offset(0, -440));
    await tester.pumpAndSettle();
    expect(videoFeed.controller!.page, 1);
    await tap(tester, '关注');
    await tap(tester, '广场');
    await tap(tester, '看完展，沿街慢慢走了一圈');
    verify('看完展，沿街慢慢走了一圈');
    await openReport(tester, targetId: 'post-exhibit', isContent: true);
    await back(tester);
    await back(tester);
    await tester.tap(find.byTooltip('发布动态').hitTestable());
    await tester.pumpAndSettle();
    verify('发布动态');
    await tap(tester, '可见范围');
    verify('选择可见范围');
  });

  testWidgets('我的页面、资料编辑和设置保留可用入口', (tester) async {
    await start(tester);
    await tap(tester, '我的');
    expect(find.text('认证演示'), findsNothing);
    expect(find.text('联系客服'), findsNothing);
    expect(find.text('意见反馈'), findsNothing);
    await tap(tester, '编辑资料');
    for (final (entry, title, isSheet) in [
      ('昵称', '修改昵称', false),
      ('简介', '修改简介', false),
      ('性别', '选择性别', true),
      ('生日', '你的出生日期', true),
      ('个人标签', '个人标签', false),
    ]) {
      await tap(tester, entry);
      verify(title);
      if (isSheet) {
        await cancelSelector(tester);
      } else {
        await back(tester);
      }
    }
    await back(tester);
    for (final (entry, title) in [
      ('关注', '我的关系'),
      ('我的活动', '我的活动'),
      ('我的动态', '我的动态'),
      ('我的收藏', '我的收藏'),
      ('设置', '设置与隐私'),
      ('黑名单', '黑名单'),
      ('通知中心', '系统通知'),
    ]) {
      await tap(tester, entry);
      verify(title);
      if (entry == '设置') {
        expect(find.text('重置应用数据'), findsNothing);
        expect(find.text('联系客服'), findsNothing);
        expect(find.text('显示在线状态'), findsNothing);
        verify('活动通知');
        verify('在通知中心显示活动邀请结果');
        verify('退出登录');
      }
      await back(tester);
    }
  });

  testWidgets('邀请接受、消息发送、取消报名与重新读取联动', (tester) async {
    final fixture = await start(tester);
    Future<void> action(String label) async {
      final target = find.text(label).hitTestable();
      expect(target, findsWidgets);
      await tester.runAsync(() async {
        await tester.tap(target.first);
        await fixture.scope
            .read(communityProvider.notifier)
            .run((repo) => repo.read());
      });
      await tester.pumpAndSettle();
    }

    await tap(tester, '消息');
    await tap(tester, '活动邀请');
    await action('接受邀请');
    verify('已确认');
    await tapWithPostFrameWrite(tester, '打开会话');
    final backButton = find.byType(BackButton).hitTestable();
    expect(tester.getTopLeft(backButton).dx, 16);
    expect(tester.getCenter(find.text('晚风寄信')).dx, 187.5);
    await tester.enterText(find.byType(TextField), '收到，我们周六见。');
    await action('发送');
    verify('收到，我们周六见。');
    await back(tester);
    await back(tester);
    await tap(tester, '我的');
    await tap(tester, '我的活动');
    await tap(tester, '周六一起去看摄影展');
    await action('取消报名');
    final saved = await tester.runAsync(
      () => DiskCommunityRepository(
        fixture.repo.file,
        () async => throw StateError('不应重新加载种子'),
      ).read(),
    );
    expect(saved!.invitations.first.status, InvitationStatus.withdrawn);
    expect(saved.has(Reaction.join, 'exhibit'), isFalse);
    expect(saved.latestConversations['breeze']?.text, '收到，我们周六见。');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Figma 4359:17755 资料页展示全幅图库并可切换照片', (tester) async {
    await start(tester);
    await tap(tester, '附近搭子');
    await tapWithPostFrameWrite(tester, '晚风寄信');

    Iterable<Image> visibleImages() =>
        tester.widgetList<Image>(find.byType(Image));
    Image? hero() => visibleImages().where((image) {
      final rect = tester.getRect(find.byWidget(image));
      return rect.width >= 365 &&
          rect.height >= 300 &&
          rect.height <= 390 &&
          rect.top < 60;
    }).firstOrNull;

    final original = hero();
    expect(original, isNotNull, reason: '原稿要求顶部为约 330 高的全宽用户图片');
    final thumbnails = visibleImages().where((image) {
      final rect = tester.getRect(find.byWidget(image));
      return rect.width >= 35 &&
          rect.width <= 52 &&
          rect.height >= 35 &&
          rect.height <= 52 &&
          rect.top >= 230 &&
          rect.bottom <= 350;
    }).toList();
    expect(thumbnails, hasLength(4), reason: '原稿展示四张图库缩略图');
    await tester.tap(find.byWidget(thumbnails[1]));
    await tester.pumpAndSettle();
    expect(hero()?.image, isNot(original!.image), reason: '点按缩略图应切换主图');
    verify('发起邀请');
    verify('发消息');
  });

  testWidgets('聊天更多菜单可举报和拉黑用户', (tester) async {
    final fixture = await start(tester);
    await tap(tester, '消息');
    await tapWithPostFrameWrite(tester, '晚风寄信');
    await openReport(tester, targetId: 'breeze', isContent: false);
    await tap(tester, '其他');
    await tap(tester, '提交举报');
    verify('举报用户');
    final withoutDetail = await tester.runAsync(fixture.repo.read);
    expect(
      withoutDetail!.submissions.any(
        (record) => record.target == 'report:breeze',
      ),
      isFalse,
    );
    await tester.enterText(find.byType(TextField), '测试报告的完整原因');
    await tester.runAsync(() async {
      await tester.tap(find.text('提交举报').hitTestable());
      await fixture.scope
          .read(communityProvider.notifier)
          .run((repo) => repo.read());
    });
    await tester.pumpAndSettle();
    verify('晚风寄信');
    await tester.runAsync(() async {
      await tester.tap(find.byTooltip('更多').hitTestable());
      await tester.pumpAndSettle();
      await tap(tester, '拉黑');
      verify('拉黑该用户？');
      await tester.tap(find.text('拉黑').hitTestable());
      await fixture.scope
          .read(communityProvider.notifier)
          .run((repo) => repo.read());
    });
    await tester.pumpAndSettle();
    expect(find.text('晚风寄信'), findsNothing);
    final saved = await tester.runAsync(
      () => DiskCommunityRepository(
        fixture.repo.file,
        () async => throw StateError('不应重新加载种子'),
      ).read(),
    );
    expect(saved?.has(Reaction.block, 'breeze'), isTrue);
    expect(saved?.submissions.last.target, 'report:breeze');
    expect(saved?.submissions.last.text, '其他\n测试报告的完整原因');
  });

  testWidgets('被对方拉黑后隐藏附近资料、会话与互动通知', (tester) async {
    final fixture = await start(tester);
    final account = fixture.scope.read(communityProvider).value!.currentId!;
    const peerPhone = '13900139000';
    const peerName = '测试观察用户';
    final peerLabel = find.byWidgetPredicate(
      (widget) => widget is Text && widget.data == peerName,
    );
    const message = '屏蔽前的私信';
    const comment = '屏蔽前的评论';
    final peer = (await tester.runAsync(() async {
      final state = await fixture.repo.signIn(peerPhone);
      await fixture.repo.saveProfile(state.me!.copyWith(name: peerName));
      await fixture.repo.sendMessage(account, message);
      await fixture.repo.comment('review-coffee-notes', comment);
      await fixture.scope
          .read(communityProvider.notifier)
          .run((_) => fixture.repo.signIn('18800000000'));
      return state.currentId!;
    }))!;
    await tester.pumpAndSettle();

    await tap(tester, '附近搭子');
    await tester.enterText(find.byType(TextField), peerName);
    await tester.pumpAndSettle();
    expect(peerLabel, findsOneWidget);
    await tap(tester, '消息');
    verify(message);
    await tap(tester, '互动消息');
    verify(comment);

    await tester.runAsync(() async {
      await fixture.repo.signIn(peerPhone);
      await fixture.repo.setReaction(Reaction.block, account, true);
      await fixture.scope
          .read(communityProvider.notifier)
          .run((_) => fixture.repo.signIn('18800000000'));
    });
    await tester.pumpAndSettle();
    verify('互动通知');
    expect(find.text(comment), findsNothing);
    await back(tester);
    expect(find.text(message), findsNothing);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('person/$peer');
    await tester.pumpAndSettle();
    verify('该资料已不可见');
    await back(tester);
    navigator.pushNamed('chat/$peer');
    await tester.pumpAndSettle();
    verify('该用户当前不可联系');
    expect(peerLabel, findsNothing);
    expect(find.byTooltip('更多'), findsNothing);
    await back(tester);
    await tap(tester, '首页');
    await tester.enterText(find.byType(TextField), peerName);
    await tester.pumpAndSettle();
    expect(peerLabel, findsNothing);
  });

  testWidgets('访客入口显示其他本地账号真实访问并可打开其资料', (tester) async {
    final fixture = await start(tester);
    Future<void> changeAccount(String phone, {String? name}) async {
      await tester.runAsync(
        () => fixture.scope.read(communityProvider.notifier).run((repo) async {
          await repo.requestLoginCode(phone);
          final state = await repo.verifyLoginCode(phone, '8888');
          return name == null
              ? state
              : repo.saveProfile(state.me!.copyWith(name: name));
        }),
      );
      await tester.pumpAndSettle();
    }

    await changeAccount('13900139000', name: '访客测试搭子');
    await changeAccount('18800000000');
    await tap(tester, '附近搭子');
    final search = find.byType(TextField);
    await tester.enterText(search, '13900139000');
    await tester.pumpAndSettle();
    expect(find.text('访客测试搭子'), findsNothing);

    final snapshot = fixture.scope.read(communityProvider).value!;
    final publicCode = snapshot.profile('local-13900139000')!.publicCode;
    await tester.enterText(search, publicCode);
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tapWithPostFrameWrite(tester, '访客测试搭子');
    await tester.runAsync(
      () => fixture.scope
          .read(communityProvider.notifier)
          .run((repo) => repo.read()),
    );
    await tester.pumpAndSettle();
    await back(tester);
    await changeAccount('13900139000');
    await tap(tester, '消息');
    await tap(tester, '谁看过我');
    verify('迟遇');
    await tapWithPostFrameWrite(tester, '迟遇');
    verify('发消息');
    final reopened = await tester.runAsync(
      () => DiskCommunityRepository(
        fixture.repo.file,
        () async => throw StateError('不应重新加载种子'),
      ).read(),
    );
    expect(
      reopened?.visitorsFor('local-13900139000').single.author,
      'local-18800000000',
    );
  });
}
