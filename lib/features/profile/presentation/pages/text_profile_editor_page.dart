import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/shared/form/widgets/rounded_field_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/figma_gradient_action_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/card_panel_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 编辑昵称或个人简介。
class TextProfileEditor extends ConsumerStatefulWidget {
  const TextProfileEditor({required this.nickname, super.key});
  final bool nickname;
  @override
  ConsumerState<TextProfileEditor> createState() => _TextProfileEditorState();
}

/// 持有页面局部交互状态和输入控制器。
class _TextProfileEditorState extends ConsumerState<TextProfileEditor> {
  late final _input = TextEditingController(
    text: widget.nickname
        ? ref.read(communityProvider).value!.me!.name
        : ref.read(communityProvider).value!.me!.bio,
  );
  bool _isBusy = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  /// 验证并提交当前编辑内容。
  Future<void> _save() async {
    final profile = ref.read(communityProvider).value!.me!;
    setState(() => _isBusy = true);
    final done = await perform(
      ref,
      (r) => r.saveProfile(
        widget.nickname
            ? profile.copyWith(name: _input.text.trim())
            : profile.copyWith(bio: _input.text.trim()),
      ),
    );
    if (!mounted) return;
    if (done) {
      Navigator.pop(context);
    } else {
      setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) => CommunityPage(
    title: widget.nickname ? '修改昵称' : '修改简介',
    useTranslucentHeader: true,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 14),
      children: [
        // 原稿将输入与保存合在同一张表单卡内。
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Text(widget.nickname ? '昵称' : '简介'),
              Field(
                _input,
                widget.nickname ? '输入昵称' : '输入简介',
                max: widget.nickname ? 20 : 120,
                lines: widget.nickname ? 1 : 4,
              ),
              FigmaGradientAction('保存', _isBusy ? null : _save, height: 40),
            ],
          ),
        ),
      ],
    ),
  );
}
