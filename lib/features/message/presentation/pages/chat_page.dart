import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/open_page.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/core/utils/display_date.dart';
import 'package:flutter_ios_youbanliao2/core/logger/app_logger.dart';
import 'package:flutter_ios_youbanliao2/features/activity/data/model/invitation_model.dart';
import 'package:flutter_ios_youbanliao2/features/activity/presentation/pages/invitation_page.dart';
import 'package:flutter_ios_youbanliao2/features/activity/presentation/pages/invite_editor_page.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/model/entry_model.dart';
import 'package:flutter_ios_youbanliao2/features/moderation/presentation/widgets/content_actions_widget.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/form/widgets/rounded_field_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/empty_content_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/design_icon_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/app_scaffold.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 按原稿展示单个会话、活动邀请卡和输入操作。
class ChatPage extends ConsumerStatefulWidget {
  const ChatPage(this.peer, {super.key});
  final String peer;

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _markRead());
  }

  Future<void> _markRead() async {
    if (!mounted) return;
    final state = ref.read(communityProvider).value;
    if (state == null || state.unreadFrom(widget.peer) == 0) {
      return;
    }
    try {
      await ref
          .read(communityProvider.notifier)
          .run((repo) => repo.markConversationRead(widget.peer));
    } catch (error, stackTrace) {
      AppLogger.warning('会话阅读状态写入失败', error, stackTrace);
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// 落盘成功后清空输入并滚动到新消息。
  Future<void> _send() async {
    if (_input.text.trim().isEmpty || _saving) return;
    setState(() => _saving = true);
    final done = await perform(
      ref,
      (r) => r.sendMessage(widget.peer, _input.text),
    );
    if (!mounted) return;
    if (done) {
      _input.clear();
      _scrollToLatest();
    }
    setState(() => _saving = false);
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(communityProvider).value!;
    final me = state.currentId;
    final peer = state.profile(widget.peer);
    final blocked = state.isBlockedWith(widget.peer);
    final messages = state.messages
        .where(
          (message) =>
              (message.author == me && message.target == widget.peer) ||
              (message.author == widget.peer && message.target == me),
        )
        .toList();
    final invitations = state.invitations
        .where(
          (invite) =>
              ((invite.sender == widget.peer && invite.recipient == me) ||
                  (invite.sender == me && invite.recipient == widget.peer)) &&
              state.entry(invite.entry) != null,
        )
        .toList();
    final timeline =
        <(int, int, Widget)>[
          for (final (index, message) in messages.indexed)
            (
              DateTime.tryParse(message.date)?.millisecondsSinceEpoch ??
                  index * 2,
              index,
              _buildBubble(
                message.text,
                message.author == me,
                message.author == me ? state.me : peer,
                time: DateTime.tryParse(message.date),
              ),
            ),
          for (final (index, invitation) in invitations.indexed)
            (
              invitation.createdAt?.millisecondsSinceEpoch ?? index * 2 + 1,
              index,
              _buildInvitation(
                state.entry(invitation.entry)!,
                invitation,
                invitation.sender == me ? state.me : peer,
                invitation.sender == me,
              ),
            ),
        ]..sort(
          (left, right) => left.$1 != right.$1
              ? left.$1.compareTo(right.$1)
              : left.$2.compareTo(right.$2),
        );
    return AppScaffold(
      isAppBar: false,
      scaffoldBackgroundColor: paper,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Art('page_background.png'),
          SafeArea(
            bottom: blocked,
            child: Column(
              children: [
                // 会话头部占满可用宽度，返回按钮贴左，标题居中。
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 60),
                        child: Text(
                          blocked ? '会话' : peer?.name ?? '会话',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        child: SizedBox.square(
                          dimension: 36,
                          child: BackButton(
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0x99ffffff),
                            ),
                          ),
                        ),
                      ),
                      if (!blocked && peer != null && peer.id != me)
                        Positioned(
                          right: 16,
                          child: SizedBox.square(
                            dimension: 36,
                            child: IconButton(
                              tooltip: '更多',
                              padding: EdgeInsets.zero,
                              style: IconButton.styleFrom(
                                backgroundColor: const Color(0x99ffffff),
                              ),
                              onPressed: () =>
                                  showMore(context, ref, owner: widget.peer),
                              icon: const Icon(Icons.more_horiz, color: ink),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: blocked
                      ? const Empty('该用户当前不可联系')
                      : ListView(
                          controller: _scroll,
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
                          children: [
                            if (timeline.isEmpty) const Empty('暂时没有消息'),
                            if (messages.isNotEmpty &&
                                messages.first.date.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  readableDate(
                                    messages.first.date,
                                    dateOnly: true,
                                  ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            for (final event in timeline)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: event.$3,
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
      scaffoldBottomNavigationBar: blocked
          ? null
          : Material(
              color: Colors.white,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(12, 9, 12, 10),
                child: Row(
                  spacing: 8,
                  children: [
                    AppTapArea(
                      onTap: () async {
                        await openPage(context, InviteEditor(widget.peer));
                        if (mounted) _scrollToLatest();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: pale,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          '发起邀请',
                          style: TextStyle(fontSize: 10, color: forest),
                        ),
                      ),
                    ),
                    Expanded(child: Field(_input, '发消息…', max: 500)),
                    AppTapArea(
                      onTap: _saving ? null : _send,
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xff12ffc0), Color(0xff15ff48)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          '发送',
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  /// 双方对话气泡按时间从上到下排列。
  Widget _buildBubble(
    String text,
    bool own,
    Profile? author, {
    DateTime? time,
  }) => Row(
    mainAxisAlignment: own ? MainAxisAlignment.end : MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 7,
    children: [
      if (!own) Avatar(author, size: 30),
      Flexible(
        child: Column(
          crossAxisAlignment: own
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: own ? const Color(0xffd8f9e9) : Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                text,
                style: const TextStyle(color: ink, fontSize: 14),
              ),
            ),
            if (time != null)
              Text(
                TimeOfDay.fromDateTime(time).format(context),
                style: const TextStyle(color: muted, fontSize: 10),
              ),
          ],
        ),
      ),
      if (own) Avatar(author, size: 30),
    ],
  );

  /// 邀请记录在会话内可打开详情，已发出和已回应的邀请仍可查询。
  Widget _buildInvitation(
    Entry entry,
    Invitation invite,
    Profile? author,
    bool own,
  ) => Row(
    mainAxisAlignment: own ? MainAxisAlignment.end : MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 7,
    children: [
      if (!own) Avatar(author, size: 30),
      Flexible(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Row(
                spacing: 10,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 68,
                      height: 68,
                      child: Art(
                        entry.id == 'exhibit'
                            ? 'profile_breeze_exhibit.png'
                            : entry.images.firstOrNull ?? '',
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 3,
                      children: [
                        Text(
                          entry.title,
                          maxLines: 2,
                          style: const TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        _buildInvitationLine(
                          'profile_activity_clock',
                          readableDate(entry.time),
                        ),
                        _buildInvitationLine(
                          'profile_activity_location',
                          entry.place,
                        ),
                        Text(
                          '${author?.name ?? '用户'} 发起',
                          style: const TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              AppTapArea(
                onTap: () => openPage(
                  context,
                  InvitationPage(
                    initialTab: own ? 1 : 0,
                    focusInvitationId: invite.id,
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: pale,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    '查看活动邀请',
                    style: TextStyle(color: forest, fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      if (own) Avatar(author, size: 30),
    ],
  );

  Widget _buildInvitationLine(String icon, String value) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      DesignIcon(icon, size: 13),
      Expanded(
        child: Text(value, style: const TextStyle(color: muted, fontSize: 12)),
      ),
    ],
  );
}
