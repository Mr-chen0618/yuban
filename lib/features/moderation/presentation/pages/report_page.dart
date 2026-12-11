import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/shared/form/widgets/rounded_field_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/app_toast.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/primary_button_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/card_panel_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 收集举报原因并写入本地记录。
class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({
    required this.targetId,
    required this.isContent,
    super.key,
  });

  final String targetId;
  final bool isContent;

  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  static const _reasons = ['骚扰或辱骂', '广告或诈骗', '不当内容', '其他'];
  final _detail = TextEditingController();
  String? _reason;
  bool _isSending = false;

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  /// 提交前校验分类，其他类必须填写说明。
  Future<void> _submit() async {
    final reason = _reason;
    if (reason == null || _isSending) return;
    final detail = _detail.text.trim();
    if (reason == '其他' && detail.isEmpty) {
      AppToast.show('请填写举报说明');
      return;
    }
    final text = [reason, if (detail.isNotEmpty) detail].join('\n');
    setState(() => _isSending = true);
    final saved = await perform(
      ref,
      (repo) => repo.submit('report:${widget.targetId}', text),
    );
    if (!mounted) return;
    if (saved) {
      AppToast.show('举报已在本设备记录');
      Navigator.pop(context);
    } else {
      setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) => CommunityPage(
    title: widget.isContent ? '举报内容' : '举报用户',
    bottom: Primary('提交举报', _reason == null || _isSending ? null : _submit),
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              const Text('举报原因'),
              Wrap(
                spacing: 8,
                children: [
                  for (final reason in _reasons)
                    ChoiceChip(
                      label: Text(reason),
                      selected: _reason == reason,
                      onSelected: _isSending
                          ? null
                          : (selected) => setState(
                              () => _reason = selected ? reason : null,
                            ),
                    ),
                ],
              ),
              Field(_detail, '举报说明', lines: 4, max: 200),
            ],
          ),
        ),
      ],
    ),
  );
}
