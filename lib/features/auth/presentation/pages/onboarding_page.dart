import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/login_access.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/core/storage/local_media_service.dart';
import 'package:flutter_ios_youbanliao2/core/utils/display_date.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';
import 'package:flutter_ios_youbanliao2/features/profile/presentation/widgets/avatar_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/form/widgets/app_text_field.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/app_toast.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/figma_gradient_action_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/design_icon_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/option_sheet_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 新用户完善资料。
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage(this.profile, {super.key});
  final Profile profile;
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingState();
}

/// 持有页面局部交互状态和输入控制器。
class _OnboardingState extends ConsumerState<OnboardingPage> {
  final _name = TextEditingController();
  String _birthday = '';
  String _gender = '';
  String _photo = '';
  bool _isBusy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// 选择并保存待提交的头像。
  Future<void> _image() async {
    try {
      final selected = await const LocalMedia().pickPhoto();
      if (mounted && selected != null) setState(() => _photo = selected);
    } catch (error) {
      AppToast.showError(error);
    }
  }

  /// 验证并提交当前编辑内容。
  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _birthday.isEmpty || _gender.isEmpty) {
      AppToast.show('请填写昵称、生日和性别');
      return;
    }
    setState(() => _isBusy = true);
    await perform(
      ref,
      (repository) => repository.saveProfile(
        widget.profile.copyWith(
          name: _name.text,
          birthday: _birthday,
          gender: _gender,
          photo: _photo,
        ),
      ),
    );
    if (mounted) setState(() => _isBusy = false);
  }

  /// 选择出生日期，取消时保留编辑中的值。
  Future<void> _pickBirthday() async {
    final selected = await pickDate(
      context,
      '你的出生日期',
      birthday: true,
      initial: DateTime.tryParse(_birthday),
    );
    if (mounted && selected != null) {
      setState(() => _birthday = selected.toIso8601String());
    }
  }

  /// 选择新用户性别，确认后才回写表单。
  Future<void> _pickGender() async {
    final selected = await pickOption(context, '你的性别', [
      '男',
      '女',
      '不公开',
    ], _gender);
    if (mounted && selected != null) setState(() => _gender = selected);
  }

  /// 中止完善资料并返回登录入口，仍可从登录页返回游客首页。
  Future<void> _returnToLogin() async {
    final navigator = Navigator.of(context);
    if (await perform(ref, (repository) => repository.signOut()) &&
        navigator.mounted) {
      await openLogin(navigator.context);
    }
  }

  @override
  Widget build(BuildContext context) => CommunityPage(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(23, 0, 23, 24),
      children: [
        // 原稿返回按钮在完善资料根页复用已有退出会话入口。
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            alignment: Alignment.centerLeft,
            padding: EdgeInsets.zero,
            tooltip: '返回登录',
            onPressed: _isBusy ? null : _returnToLogin,
            icon: const DesignIcon('auth_onboarding_back_icon', size: 20),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Hello',
          style: TextStyle(
            fontSize: 30,
            height: 1.15,
            letterSpacing: -1.2,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          '完善资料，让同频的搭子认识你',
          style: TextStyle(fontSize: 12, color: muted),
        ),
        const SizedBox(height: 17),
        // 相册选择贴在原稿头像的下缘。
        _buildAvatar(),
        const SizedBox(height: 8),
        const Text('昵称', style: TextStyle(fontSize: 14, color: ink)),
        const SizedBox(height: 7),
        _buildNameField(),
        const SizedBox(height: 13),
        const Text('生日', style: TextStyle(fontSize: 14, color: ink)),
        const SizedBox(height: 7),
        _buildOption(
          _birthday.isEmpty
              ? '请选择你的出生日期'
              : readableDate(_birthday, dateOnly: true),
          _birthday.isNotEmpty,
          _pickBirthday,
          height: 49,
        ),
        const SizedBox(height: 13),
        _buildOption(
          _gender.isEmpty ? '请选择你的性别' : _gender,
          _gender.isNotEmpty,
          _pickGender,
          height: 44,
        ),
        const SizedBox(height: 35),
        FigmaGradientAction('进入趣约聊', _isBusy ? null : _save, height: 44),
      ],
    ),
  );

  /// 只用原稿默认头像做占位，保存时仍按用户选择提交。
  Widget _buildAvatar() => Align(
    alignment: Alignment.centerLeft,
    child: SizedBox(
      width: 83,
      height: 90,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Avatar(
            widget.profile.copyWith(
              photo: _photo.isEmpty ? 'my_avatar.png' : _photo,
            ),
            size: 83,
          ),
          Positioned(
            bottom: 0,
            child: Material(
              color: const Color(0xff12624e),
              shape: const StadiumBorder(
                side: BorderSide(color: Colors.white, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _image,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text(
                    '换头像',
                    style: TextStyle(fontSize: 10, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  /// 昵称输入与当前字符计数。
  Widget _buildNameField() => Container(
    height: 49,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: const Color(0xfff1f1f1),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Row(
      children: [
        Expanded(
          child: AppTextField(
            controller: _name,
            maxLength: 20,
            inputStyle: const TextStyle(fontSize: 14, color: ink),
            inputDecoration: const InputDecoration(
              border: InputBorder.none,
              counterText: '',
              filled: false,
              isDense: true,
              hintText: '输入昵称',
              hintStyle: TextStyle(color: Color(0xff828b85), fontSize: 14),
            ),
          ),
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _name,
          builder: (_, value, _) => Text(
            '${value.text.characters.length}/20',
            style: const TextStyle(fontSize: 11, color: muted),
          ),
        ),
      ],
    ),
  );

  /// 显示当前表单选择，并进入对应的原稿选择页。
  Widget _buildOption(
    String label,
    bool hasValue,
    VoidCallback onTap, {
    required double height,
  }) => Material(
    color: const Color(0xfff1f1f1),
    borderRadius: BorderRadius.circular(13),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: hasValue ? ink : const Color(0xff828b85),
                ),
              ),
            ),
            const DesignIcon('auth_onboarding_chevron_icon', size: 14),
          ],
        ),
      ),
    ),
  );
}
