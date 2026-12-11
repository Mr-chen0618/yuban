import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';

/// 搭子资料页的邀请、喜欢和消息操作。
class PersonActions extends StatelessWidget {
  const PersonActions({
    required this.followed,
    required this.onInvite,
    required this.onFollow,
    required this.onMessage,
    super.key,
  });

  final bool followed;
  final VoidCallback onInvite;
  final VoidCallback onFollow;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: Color(0xffe8eee9))),
    ),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          spacing: 10,
          children: [
            Expanded(
              flex: 106,
              child: _buildPill(
                '发起邀请',
                onInvite,
                color: const Color(0xff192d23),
              ),
            ),
            Expanded(
              flex: 98,
              child: _buildPill(
                followed ? '已喜欢' : '喜欢',
                onFollow,
                color: const Color(0xffea69bb),
              ),
            ),
            Expanded(
              flex: 127,
              child: _buildPill(
                '发消息',
                onMessage,
                foreground: const Color(0xff10271d),
                gradient: const LinearGradient(
                  colors: [Color(0xff12ffc0), Color(0xff15ff48)],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  /// 保留原稿各按钮底色，实际点击走公共触控。
  Widget _buildPill(
    String label,
    VoidCallback action, {
    Color? color,
    Gradient? gradient,
    Color foreground = Colors.white,
  }) => Semantics(
    button: true,
    child: AppTapArea(
      onTap: action,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          gradient: gradient,
          borderRadius: BorderRadius.circular(58),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: foreground,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}
