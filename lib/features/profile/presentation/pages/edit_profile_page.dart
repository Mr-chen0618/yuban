import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/open_page.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/core/storage/local_media_service.dart';
import 'package:flutter_ios_youbanliao2/core/utils/display_date.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/pages/tags_page.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/pages/text_profile_editor_page.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/app_confirmation.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/app_toast.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/option_sheet_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 编辑个人资料及管理个人账号。
class EditProfilePage extends ConsumerWidget {
  const EditProfilePage({super.key});

  // 个人资料字段与标签。
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(communityProvider).value?.me;
    if (profile == null) return const SizedBox.shrink();
    return CommunityPage(
      title: '编辑资料',
      useTranslucentHeader: true,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: _buildAvatar(context, ref, profile)),
          const SizedBox(height: 22),
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              '基本信息',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: muted,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xfff1f1f1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildItem(
                  '昵称',
                  profile.name,
                  () => openPage(
                    context,
                    const TextProfileEditor(nickname: true),
                  ),
                ),
                const Divider(height: 1, color: Color(0xffe8eee9)),
                _buildItem(
                  '简介',
                  profile.bio,
                  () => openPage(
                    context,
                    const TextProfileEditor(nickname: false),
                  ),
                ),
                const Divider(height: 1, color: Color(0xffe8eee9)),
                _buildItem('性别', profile.gender, () async {
                  final gender = await pickOption(context, '选择性别', [
                    '不公开',
                    '女',
                    '男',
                    '其他',
                  ], profile.gender);
                  if (context.mounted && gender != null) {
                    await perform(
                      ref,
                      (r) => r.saveProfile(profile.copyWith(gender: gender)),
                    );
                  }
                }),
                const Divider(height: 1, color: Color(0xffe8eee9)),
                _buildItem(
                  '生日',
                  profile.birthday.isEmpty
                      ? '选择生日'
                      : readableDate(profile.birthday, dateOnly: true),
                  () async {
                    final date = await pickDate(
                      context,
                      '你的出生日期',
                      birthday: true,
                      initial: DateTime.tryParse(profile.birthday),
                    );
                    if (context.mounted && date != null) {
                      await perform(
                        ref,
                        (r) => r.saveProfile(
                          profile.copyWith(birthday: date.toIso8601String()),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppTapArea(
            onTap: () => openPage(context, TagsPage(profile.tags)),
            child: const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                '个人标签',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: muted,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xfff1f1f1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                if (profile.tags.isNotEmpty)
                  Text(
                    profile.tags.join('、'),
                    style: const TextStyle(fontSize: 14, color: muted),
                  ),
                AppTapArea(
                  onTap: () => openPage(context, TagsPage(profile.tags)),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xff12ffc0), Color(0xff15ff48)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Text(
                        '去选择',
                        style: TextStyle(
                          color: ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          // 个人资料页提供账号删除入口；确认时说明实际删除范围。
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => _deleteAccount(context, ref, profile.id),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('删除账号'),
            ),
          ),
        ],
      ),
    );
  }

  /// 确认删除范围，成功提交后返回登录入口。
  Future<void> _deleteAccount(
    BuildContext context,
    WidgetRef ref,
    String profileId,
  ) async {
    final accepted = await confirmAction(
      context,
      '删除账号及此设备上的资料、发布内容和互动记录？此操作无法撤销。',
      '确认删除',
    );
    if (accepted &&
        context.mounted &&
        await perform(ref, (repo) => repo.deleteLocalAccount(profileId)) &&
        context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  /// 保留头像上原稿的右下角编辑贴片及相册选择能力。
  Widget _buildAvatar(BuildContext context, WidgetRef ref, Profile profile) =>
      SizedBox.square(
        dimension: 126,
        child: Stack(
          children: [
            Avatar(profile, size: 126),
            Positioned(
              right: 0,
              bottom: 0,
              child: AppTapArea(
                onTap: () async {
                  try {
                    final path = await const LocalMedia().pickPhoto();
                    if (path != null && context.mounted) {
                      final current = ref.read(communityProvider).value?.me;
                      if (current != null) {
                        await perform(
                          ref,
                          (r) => r.saveProfile(current.copyWith(photo: path)),
                        );
                      }
                    }
                  } catch (error) {
                    AppToast.showError(error);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xff202622),
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Text(
                    '编辑',
                    style: TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  /// 标签左对齐，当前值和箭头右对齐。
  Widget _buildItem(String name, String value, VoidCallback tap) => AppTapArea(
    onTap: tap,
    child: SizedBox(
      height: 46,
      child: Row(
        children: [
          Text(name, style: const TextStyle(color: muted, fontSize: 14)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: ink, fontSize: 14),
            ),
          ),
          const SizedBox(width: 3),
          const Icon(Icons.chevron_right, size: 13, color: ink),
        ],
      ),
    ),
  );
}
