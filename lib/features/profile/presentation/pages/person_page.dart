import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/entity_routes.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/open_page.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/features/activity/presentation/pages/invite_editor_page.dart';
import 'package:flutter_ios_youbanliao2/core/logger/app_logger.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/enum/entry_kind.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/model/entry_model.dart';
import 'package:flutter_ios_youbanliao2/features/moderation/presentation/widgets/content_actions_widget.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/demo_badge_widget.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/person_actions_widget.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/person_gallery_widget.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/enum/reaction.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/empty_content_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/design_icon_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/app_scaffold.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 按搭子资料原稿展示相册、公开信息、活动动态及操作。
class PersonPage extends ConsumerStatefulWidget {
  const PersonPage(this.id, {super.key});
  final String id;

  @override
  ConsumerState<PersonPage> createState() => _PersonPageState();
}

class _PersonPageState extends ConsumerState<PersonPage> {
  String get id => widget.id;

  @override
  void initState() {
    super.initState();
    // 导航的首帧后记录此次访问，滚动与相册切换不重复留痕。
    WidgetsBinding.instance.addPostFrameCallback((_) => _recordVisit());
  }

  Future<void> _recordVisit() async {
    if (!mounted) return;
    final state = ref.read(communityProvider).value;
    if (state == null ||
        state.currentId == id ||
        state.profile(id) == null ||
        state.has(Reaction.block, id) ||
        state.has(Reaction.block, state.currentId ?? '', id)) {
      return;
    }
    try {
      await ref
          .read(communityProvider.notifier)
          .run((repo) => repo.recordProfileVisit(id));
    } catch (error, stackTrace) {
      AppLogger.warning('访客记录写入失败', error, stackTrace);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(communityProvider).value;
    final profile = state?.profile(id);
    if (state == null || profile == null || state.has(Reaction.block, id)) {
      return const CommunityPage(title: '搭子资料', child: Empty('该资料已不可见'));
    }
    final followed = state.has(Reaction.follow, id);
    final entries = state.entries
        .where((entry) => entry.owner == id && state.canSee(entry))
        .toList();
    final showcase = profile.showcase;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: AppScaffold(
        isAppBar: false,
        scaffoldBackgroundColor: Colors.white,
        body: Semantics(
          label: '搭子资料',
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // 全幅相册和图上导航。
              PersonGallery(
                photos: [
                  if (profile.photo.isNotEmpty) profile.photo,
                  ...?showcase?.gallery,
                ],
                labels: [
                  if (profile.photo.isNotEmpty) '${profile.name}的头像',
                  ...?showcase?.galleryLabels,
                ],
                onMore: () => showMore(context, ref, owner: id),
              ),
              // 原稿白色圆角资料区向上覆盖相册底边。
              Transform.translate(
                offset: const Offset(0, -13),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(21),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                      _buildIdentity(profile, state.hasDemoVerification(id)),
                      if (profile.bio.isNotEmpty || profile.tags.isNotEmpty)
                        _buildPanel(
                          children: [
                            if (profile.bio.isNotEmpty)
                              Text(
                                profile.bio,
                                style: const TextStyle(
                                  color: ink,
                                  fontSize: 13,
                                  height: 1.55,
                                ),
                              ),
                            if (profile.tags.isNotEmpty)
                              _buildTags(profile.tags, filled: true),
                          ],
                        ),
                      _buildPanel(
                        title: '基本资料',
                        children: [
                          _buildTags(
                            showcase?.basics.isNotEmpty == true
                                ? showcase!.basics
                                : ['现居 · ${profile.city}'],
                          ),
                        ],
                      ),
                      if (showcase != null &&
                          (showcase.preferences.isNotEmpty ||
                              showcase.preferenceNote.isNotEmpty))
                        _buildPanel(
                          title: '想找怎样的搭子',
                          children: [
                            _buildTags(showcase.preferences),
                            if (showcase.preferenceNote.isNotEmpty)
                              Text(
                                showcase.preferenceNote,
                                style: const TextStyle(
                                  color: ink,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                          ],
                        ),
                      _buildPanel(
                        title: 'Ta 发起的活动',
                        children: [
                          if (!entries.any(
                            (entry) => entry.kind == EntryKind.activity,
                          ))
                            const Text('暂无内容', style: TextStyle(color: muted))
                          else
                            for (final entry in entries.where(
                              (entry) => entry.kind == EntryKind.activity,
                            ))
                              _buildActivity(context, profile, entry),
                        ],
                      ),
                      _buildPanel(
                        title: '近期动态',
                        children: [
                          if (!entries.any(
                            (entry) => entry.kind == EntryKind.post,
                          ))
                            const Text('暂无内容', style: TextStyle(color: muted))
                          else
                            for (final entry in entries.where(
                              (entry) => entry.kind == EntryKind.post,
                            ))
                              _buildPost(context, profile, entry),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        // 底栏仍分别走邀请、关注和消息的真实业务入口。
        scaffoldBottomNavigationBar: PersonActions(
          followed: followed,
          onInvite: () => openPage(context, InviteEditor(id)),
          onFollow: () => perform(
            ref,
            (r) => r.setReaction(Reaction.follow, id, !followed),
          ),
          onMessage: () => openChat(context, id),
        ),
      ),
    );
  }

  /// 姓名、可约状态及认证信息分开呈现。
  Widget _buildIdentity(Profile profile, bool demoVerified) {
    final showcase = profile.showcase;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.name,
                    style: const TextStyle(
                      fontSize: 22,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                  if (showcase?.verified == true)
                    Semantics(
                      label: '已认证',
                      child: const SizedBox(
                        width: 58,
                        height: 19,
                        child: Art(
                          'profile_verified_badge.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    )
                  else if (demoVerified)
                    const DemoBadge(),
                ],
              ),
            ),
            if (showcase?.availability.isNotEmpty == true)
              _buildTags([showcase!.availability], filled: true),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          [
            profile.city,
            if (showcase?.ageLabel.isNotEmpty == true) showcase!.ageLabel,
          ].join(' · '),
          style: const TextStyle(
            color: Color(0xff56685b),
            fontSize: 12,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  /// 原稿灰底资料区的统一分组。
  Widget _buildPanel({String? title, required List<Widget> children}) =>
      Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: const Color(0xfff4f7f5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            if (title != null)
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.35,
                  color: ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ...children,
          ],
        ),
      );

  /// 原稿信息标签保留主题色和紧凑行高。
  Widget _buildTags(List<String> tags, {bool filled = false}) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final text in tags)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: filled ? const Color(0xffe1f7ec) : Colors.white,
            border: filled ? null : Border.all(color: const Color(0xffe0e9e3)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: filled ? const Color(0xff116747) : const Color(0xff526159),
            ),
          ),
        ),
    ],
  );

  /// 活动卡展示当前用户实际发布的活动。
  Widget _buildActivity(BuildContext context, Profile profile, Entry entry) =>
      AppTapArea(
        onTap: () => openEntry(context, entry.id),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Row(
            spacing: 8,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 69,
                  height: 72,
                  child: Art(
                    profile.showcase?.cardImages[entry.id] ??
                        entry.images.firstOrNull ??
                        '',
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                    ),
                    _buildActivityLine(
                      const DesignIcon('profile_activity_clock', size: 13),
                      entry.time,
                    ),
                    _buildActivityLine(
                      const DesignIcon('profile_activity_location', size: 13),
                      entry.place,
                    ),
                    _buildActivityLine(
                      Avatar(profile, size: 15),
                      '${profile.name} 发起',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  /// 活动时间、位置和发起方信息行。
  Widget _buildActivityLine(Widget icon, String value) => Row(
    spacing: 4,
    children: [
      icon,
      Expanded(
        child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            height: 1.4,
            color: Color(0xff526159),
          ),
        ),
      ),
    ],
  );

  /// 短动态卡片保留原稿缩略图与时间地点行，跳转真实动态。
  Widget _buildPost(BuildContext context, Profile profile, Entry entry) {
    final showcase = profile.showcase;
    final place = showcase?.cardPlaces[entry.id] ?? entry.place;
    return AppTapArea(
      onTap: () => openEntry(context, entry.id),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(
                  showcase?.cardTitles[entry.id] ?? entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: ink, fontSize: 14),
                ),
                Text(
                  [
                    entry.date,
                    place,
                  ].where((text) => text.isNotEmpty).join(' · '),
                  style: const TextStyle(
                    color: Color(0xff636e67),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: SizedBox(
              width: 55,
              height: 47,
              child: Art(
                showcase?.cardImages[entry.id] ??
                    entry.images.firstOrNull ??
                    '',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
