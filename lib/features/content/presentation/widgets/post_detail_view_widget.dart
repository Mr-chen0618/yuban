import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/core/utils/display_date.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/features/social/data/model/contact_model.dart';
import 'package:flutter_ios_youbanliao2/shared/form/widgets/app_text_field.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/design_icon_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/app_scaffold.dart';

import '../../data/model/entry_model.dart';
import 'post_photo_carousel_widget.dart';

/// 动态原稿的作者工具栏、配图与单行评论操作。
class PostDetailView extends StatelessWidget {
  const PostDetailView({
    required this.entry,
    required this.author,
    required this.comments,
    required this.profileOf,
    required this.commentInput,
    required this.liked,
    required this.likeCount,
    required this.saved,
    required this.following,
    required this.onMore,
    required this.onLike,
    required this.onSave,
    this.onCommentTap,
    this.onSend,
    this.onAuthor,
    this.onFollow,
    super.key,
  });

  final Entry entry;
  final Profile? author;
  final List<Contact> comments;
  final Profile? Function(String) profileOf;
  final TextEditingController commentInput;
  final bool liked;
  final int likeCount;
  final bool saved;
  final bool following;
  final VoidCallback onMore;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback? onCommentTap;
  final VoidCallback? onSend;
  final VoidCallback? onAuthor;
  final VoidCallback? onFollow;

  static const _background = Color(0xfff7f7f7);
  static const _separator = Color(0xffe5ebe7);

  @override
  Widget build(BuildContext context) => AppScaffold(
    isAppBar: false,
    scaffoldBackgroundColor: _background,
    appBarOverride: _buildToolbar(context),
    body: Semantics(
      label: '动态详情',
      child: ListView(
        children: [
          // 全幅动态照片按业务顺序滑动。
          if (entry.images.isNotEmpty) PostPhotoCarousel(entry.images),
          _buildContent(),
          const Divider(height: 1, color: _separator),
          _buildComments(),
        ],
      ),
    ),
    scaffoldBottomNavigationBar: _buildComposer(),
  );

  /// 作者区兼顾跳转资料、关注及更多操作。
  PreferredSizeWidget _buildToolbar(BuildContext context) => AppBar(
    toolbarHeight: 55,
    automaticallyImplyLeading: false,
    scrolledUnderElevation: 0,
    backgroundColor: _background,
    titleSpacing: 5,
    title: Row(
      children: [
        IconButton(
          tooltip: '返回',
          onPressed: () => Navigator.maybePop(context),
          icon: const DesignIcon('post_detail_back_icon', size: 20),
        ),
        Expanded(
          child: InkWell(
            onTap: onAuthor,
            child: Row(
              children: [
                Avatar(author, size: 32),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    author?.name ?? '用户',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (onFollow != null)
          OutlinedButton(
            onPressed: onFollow,
            style: OutlinedButton.styleFrom(
              foregroundColor: forest,
              side: const BorderSide(color: Color(0xff0caa73)),
              padding: const EdgeInsets.symmetric(horizontal: 13),
              minimumSize: const Size(0, 31),
            ),
            child: Text(
              following ? '已关注' : '关注',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        IconButton(
          tooltip: '更多',
          onPressed: onMore,
          icon: const DesignIcon('post_detail_more_icon', size: 28),
        ),
        const SizedBox(width: 3),
      ],
    ),
  );

  /// 图片下方的原文、地理文案与日期保留内容顺序。
  Widget _buildContent() => Padding(
    padding: const EdgeInsets.fromLTRB(14, 29, 14, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          entry.title,
          style: const TextStyle(fontSize: 14, color: ink, height: 1.45),
        ),
        if (entry.body != entry.title)
          Text(
            entry.body,
            style: const TextStyle(fontSize: 14, color: ink, height: 1.45),
          ),
        const SizedBox(height: 10),
        Text(
          readableDate(entry.date),
          style: const TextStyle(fontSize: 12, color: muted),
        ),
      ],
    ),
  );

  /// 评论数量及评论列表使用同一份数据。
  Widget _buildComments() => Padding(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '评论 ${comments.length}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
        ),
        const SizedBox(height: 6),
        if (comments.isEmpty)
          const Text('暂无评论', style: TextStyle(color: muted)),
        for (final item in comments)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Avatar(profileOf(item.author), size: 24),
            horizontalTitleGap: 10,
            minLeadingWidth: 24,
            title: Text(
              profileOf(item.author)?.name ?? '用户',
              style: const TextStyle(fontSize: 12, color: muted),
            ),
            subtitle: Text(
              item.text,
              style: const TextStyle(fontSize: 13, color: ink),
            ),
          ),
      ],
    ),
  );

  /// 将输入、发送、点赞与收藏保留在单行底栏。
  Widget _buildComposer() => Material(
    color: Colors.white,
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 1, color: _separator),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: commentInput,
                    maxLength: 200,
                    readOnly: onCommentTap != null,
                    onTap: onCommentTap,
                    inputStyle: const TextStyle(color: ink, fontSize: 14),
                    inputDecoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xfff0f5f1),
                      isDense: true,
                      counterText: '',
                      hintText: '说说你的想法…',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                _buildTextAction('发送', onSend, color: forest),
                _buildTextAction(
                  '喜欢 $likeCount',
                  onLike,
                  color: liked ? forest : ink,
                ),
                _buildTextAction(
                  saved ? '已收藏' : '收藏',
                  onSave,
                  color: saved ? forest : ink,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  /// 视觉字号对齐原稿，保留按钮完整触控高度。
  Widget _buildTextAction(
    String label,
    VoidCallback? action, {
    required Color color,
  }) => TextButton(
    style: TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      minimumSize: const Size(0, 40),
      foregroundColor: color,
    ),
    onPressed: action,
    child: Text(label, style: const TextStyle(fontSize: 12)),
  );
}
