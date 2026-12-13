import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/features/support/data/request-model/support_request_model.dart';
import 'package:flutter_ios_youbanliao2/shared/form/widgets/rounded_field_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/app_toast.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/card_panel_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/option_sheet_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 提交本地咨询或意见反馈。
class SupportPage extends ConsumerStatefulWidget {
  const SupportPage({this.feedback = false, super.key});
  final bool feedback;
  @override
  ConsumerState<SupportPage> createState() => _SupportPageState();
}

/// 持有页面局部交互状态和输入控制器。
class _SupportPageState extends ConsumerState<SupportPage> {
  final _details = TextEditingController();
  final _contact = TextEditingController();
  String _type = '功能建议';
  bool _isSending = false;

  @override
  void dispose() {
    _details.dispose();
    _contact.dispose();
    super.dispose();
  }

  /// 提交当前本地记录。
  Future<void> _submit() async {
    if (_details.text.trim().isEmpty) {
      AppToast.show('请输入内容');
      return;
    }
    setState(() => _isSending = true);
    final request = SupportRequestModel(
      message: _details.text,
      contact: _contact.text,
      feedbackType: widget.feedback ? _type : null,
    );
    final done = await perform(ref, (r) => r.submitSupport(request));
    if (!mounted) return;
    if (done) {
      AppToast.show('记录已保存到本设备');
      Navigator.pop(context);
    } else {
      setState(() => _isSending = false);
    }
  }

  // 原稿将表单提交按钮放在卡片内部。
  @override
  Widget build(BuildContext context) => CommunityPage(
    title: widget.feedback ? '意见反馈' : '联系客服',
    useTranslucentHeader: true,
    child: ListView(
      padding: EdgeInsets.fromLTRB(12, widget.feedback ? 7 : 18, 12, 12),
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              if (widget.feedback) ...[
                AppTapArea(onTap: _chooseType, child: const Text('反馈类型')),
                AppTapArea(
                  onTap: _chooseType,
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xffeef2ef),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_type, style: const TextStyle(color: ink)),
                        const Icon(Icons.chevron_right, size: 16, color: muted),
                      ],
                    ),
                  ),
                ),
                const Text('反馈内容'),
              ] else
                const Text(
                  '本机咨询记录',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              const Text('此表单仅在本设备保存。'),
              Field(
                _details,
                widget.feedback ? '请描述遇到的问题或建议' : '请描述需要帮助的问题',
                lines: widget.feedback ? 5 : 4,
                max: 400,
              ),
              if (widget.feedback) ...[
                const Text('联系方式（选填）'),
                Field(_contact, '邮箱或手机号', max: 100),
              ],
              AppTapArea(
                onTap: _isSending ? null : _submit,
                child: Container(
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      colors: [Color(0xff12ffc0), Color(0xff15ff48)],
                    ),
                  ),
                  child: Text(
                    widget.feedback ? '保存反馈' : '保存咨询',
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  /// 原稿的反馈类型选择会回填到表单。
  Future<void> _chooseType() async {
    final next = await pickOption(context, '选择反馈类型', [
      '功能建议',
      '使用问题',
      '活动体验',
    ], _type);
    if (mounted && next != null) setState(() => _type = next);
  }
}
