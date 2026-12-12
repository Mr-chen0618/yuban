import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/core/utils/display_date.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/model/entry_model.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/person_gallery_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/photo_strip_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/app_scaffold.dart';

/// 活动详情画板的全幅封面、活动参数与报名操作。
class ActivityDetailView extends StatelessWidget {
  const ActivityDetailView({
    required this.entry,
    required this.author,
    required this.saved,
    required this.registrationLabel,
    required this.onSave,
    required this.onMore,
    this.onAuthor,
    this.onChat,
    this.onRegister,
    super.key,
  });

  final Entry entry;
  final Profile? author;
  final bool saved;
  final String registrationLabel;
  final VoidCallback onSave;
  final VoidCallback onMore;
  final VoidCallback? onAuthor;
  final VoidCallback? onChat;
  final VoidCallback? onRegister;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: AppScaffold(
      isAppBar: false,
      scaffoldBackgroundColor: Colors.white,
      body: Semantics(
        label: '活动详情',
        child: Stack(
          fit: StackFit.expand,
          children: [
            ListView(
              padding: EdgeInsets.zero,
              children: [
                // 封面与活动资料一起滚动。
                PersonGallery(
                  photos: [if (entry.images.isNotEmpty) entry.images.first],
                  labels: const [],
                  onMore: onMore,
                  coverHeight: 339,
                  showThumbnails: false,
                  showNavigation: false,
                ),
                // 白色资料面板与封面的交接保留 20dp 重叠。
                Transform.translate(
                  offset: const Offset(0, -20),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(15, 15, 15, 24),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(22),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 9,
                      children: [
                        Text(
                          entry.title,
                          style: const TextStyle(
                            color: ink,
                            fontSize: 22,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (entry.category.isNotEmpty)
                          Container(
                            decoration: BoxDecoration(
                              color: pale,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            child: Text(
                              entry.category,
                              style: const TextStyle(
                                color: forest,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        Text(
                          entry.body,
                          style: const TextStyle(
                            color: Color(0xff526159),
                            height: 1.5,
                            fontSize: 14,
                          ),
                        ),
                        AppTapArea(
                          onTap: onAuthor,
                          child: Row(
                            spacing: 5,
                            children: [
                              Avatar(author, size: 15),
                              Text(
                                '${author?.name ?? '用户'} 发起',
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // 活动规则与线性原稿图标。
                        Column(
                          children: [
                            _buildField('活动时间', readableDate(entry.time), 1),
                            _buildField('活动地点', entry.place, 2),
                            _buildField('费用方式', entry.cost, 3),
                            _buildField(
                              '同行名额',
                              entry.capacity == 0
                                  ? '不限'
                                  : '${entry.capacity} 位搭子',
                              4,
                            ),
                            _buildField(
                              '报名截止',
                              readableDate(entry.deadline),
                              5,
                            ),
                            if (entry.cancellation.isNotEmpty)
                              _buildField('取消说明', entry.cancellation),
                          ],
                        ),
                        if (entry.images.length > 1) ...[
                          const Row(
                            spacing: 7,
                            children: [
                              SizedBox(
                                width: 3,
                                height: 22,
                                child: ColoredBox(color: Color(0xff12c57d)),
                              ),
                              Text(
                                '活动图片',
                                style: TextStyle(
                                  color: ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          PhotoStrip(entry.images.skip(1).toList()),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // 导航独立覆盖在滚动区域顶部，保留封面上的按钮样式。
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x9915241f), Colors.transparent],
                  ),
                ),
                child: PersonGalleryNavigation(onMore: onMore),
              ),
            ),
          ],
        ),
      ),
      scaffoldBottomNavigationBar: _buildActions(),
    ),
  );

  /// 原图为 4×2 格图标，按画板中实际格位裁剪。
  Widget _buildField(String label, String value, [int? spriteIndex]) =>
      Container(
        constraints: const BoxConstraints(minHeight: 43),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xffe8eee9))),
        ),
        child: Row(
          spacing: 6,
          children: [
            if (spriteIndex != null)
              SizedBox.square(
                dimension: 25,
                child: ClipRect(
                  child: Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Positioned(
                        left: -(spriteIndex % 4) * 25,
                        top: -(spriteIndex ~/ 4) * 25,
                        width: 100,
                        height: 50,
                        child: const Art(
                          'activity_exhibit_gallery_a.png',
                          fit: BoxFit.fill,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              const SizedBox(width: 25),
            SizedBox(
              width: 68,
              child: Text(
                label,
                style: const TextStyle(color: muted, fontSize: 12),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  color: ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );

  /// 收藏和咨询遵从画板，报名状态作为同一底栏里的补充操作。
  Widget _buildActions() => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: Color(0xffe8eee9))),
    ),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      child: Row(
        spacing: 10,
        children: [
          SizedBox(
            width: 40,
            child: AppTapArea(
              onTap: onSave,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  Icon(
                    saved ? Icons.favorite : Icons.favorite_border,
                    color: forest,
                    size: 17,
                  ),
                  Text(
                    saved ? '已收藏' : '收藏',
                    style: const TextStyle(color: forest, fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
          if (onChat != null)
            Expanded(
              flex: 2,
              child: _buildAction('私聊咨询', onChat, primary: true),
            ),
          Expanded(
            child: _buildAction(
              registrationLabel,
              onRegister,
              primary: onChat == null,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildAction(
    String text,
    VoidCallback? onTap, {
    required bool primary,
  }) => AppTapArea(
    onTap: onTap,
    child: Container(
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: primary ? null : pale,
        gradient: primary
            ? const LinearGradient(
                colors: [Color(0xff12ffc0), Color(0xff15ff48)],
              )
            : null,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: ink,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
