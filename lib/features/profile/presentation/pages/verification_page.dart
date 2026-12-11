import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/shared/form/widgets/rounded_field_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/figma_gradient_action_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/card_panel_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 提交认证资料并查看认证状态。
class VerificationPage extends ConsumerStatefulWidget {
  const VerificationPage({super.key});
  @override
  ConsumerState<VerificationPage> createState() => _VerificationState();
}

/// 持有页面局部交互状态和输入控制器。
class _VerificationState extends ConsumerState<VerificationPage> {
  final _name = TextEditingController();
  final _id = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _name.dispose();
    _id.dispose();
    super.dispose();
  }

  /// 提交姓名与证件号码。
  Future<void> _submit() async {
    if (_isSaving) return;
    final name = _name.text.trim();
    final idNumber = _id.text.trim();
    setState(() => _isSaving = true);
    final done = await perform(
      ref,
      (repository) => repository.verifyIdentity(name: name, idNumber: idNumber),
    );
    if (!mounted) return;
    if (done) {
      Navigator.pop(context);
    } else {
      setState(() => _isSaving = false);
    }
  }

  // 认证资料与提交入口。
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(communityProvider).value!;
    final verified = state.hasDemoVerification(state.currentId ?? '');
    return CommunityPage(
      title: '真人认证',
      useTranslucentHeader: true,
      // 底部确认操作。
      bottom: verified
          ? null
          : FigmaGradientAction('提交认证', _isSaving ? null : _submit, height: 44),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
        children: [
          _buildBanner(),
          const SizedBox(height: 10),
          if (verified)
            const Panel(child: Text('已完成认证'))
          else
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '填写认证资料',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  const Text('姓名'),
                  Field(_name, '请输入姓名', max: 20),
                  const SizedBox(height: 8),
                  const Text('身份证号'),
                  Field(
                    _id,
                    '18 位身份证号码',
                    max: 18,
                    keyboard: TextInputType.text,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// 原稿认证介绍覆盖在盾牌插画的左侧。
  Widget _buildBanner() => const ClipRRect(
    borderRadius: BorderRadius.all(Radius.circular(16)),
    child: SizedBox(
      height: 137,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Art('verification_hero.png'),
          Padding(
            padding: EdgeInsets.fromLTRB(12, 14, 12, 10),
            child: FractionallySizedBox(
              widthFactor: .55,
              alignment: Alignment.topLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '真人认证',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '让搭子在相约前，多一份了解。完成认证后，资料页会展示认证徽章。',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.7,
                      color: Color(0xff526159),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
