import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/loading_overlay.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/legal_document.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/core/utils/input_validator.dart';
import 'package:flutter_ios_youbanliao2/shared/form/widgets/app_text_field.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/app_toast.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 手机号验证码登录入口。
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

/// 持有页面局部交互状态和输入控制器。
class _LoginPageState extends ConsumerState<LoginPage> {
  static const _resendDelaySeconds = 60;

  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _hasAgreed = false;
  String? _issuedFor;
  Timer? _resendTimer;
  int _resendSeconds = 0;
  bool _isSendingCode = false;
  bool _isSigningIn = false;
  bool get _isBusy => _isSendingCode || _isSigningIn;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  /// 请求当前手机号的登录验证码。
  Future<void> _issue() async {
    if (_isBusy || _resendSeconds > 0) return;
    final number = _phone.text.trim();
    if (!InputValidator.isPhoneNumber(number)) {
      AppToast.show('请输入有效的手机号');
      return;
    }
    setState(() => _isSendingCode = true);
    try {
      final repositoryFuture = ref.read(communityRepositoryProvider.future);
      final repository =
          ref.read(communityRepositoryProvider).value ?? await repositoryFuture;
      if (!mounted) return;
      await LoadingOverlay.during(
        context,
        () => repository.requestLoginCode(number),
        label: '正在发送验证码…',
      );
      if (!mounted) return;
      setState(() {
        _issuedFor = number;
        _code.clear();
        _resendSeconds = _resendDelaySeconds;
      });
      _resendTimer = Timer.periodic(
        const Duration(seconds: 1),
        _updateResendCountdown,
      );
      AppToast.show('验证码发送成功');
    } catch (error) {
      if (mounted) AppToast.showError(error);
    } finally {
      if (mounted) setState(() => _isSendingCode = false);
    }
  }

  /// 按已过去的计时周期刷新剩余秒数，倒计时结束后恢复发送。
  void _updateResendCountdown(Timer timer) {
    final remaining = (_resendDelaySeconds - timer.tick).clamp(
      0,
      _resendDelaySeconds,
    );
    if (remaining == 0) timer.cancel();
    setState(() => _resendSeconds = remaining);
  }

  /// 提交手机号与验证码以建立登录会话。
  Future<void> _login() async {
    if (_isBusy) return;
    if (!_hasAgreed) {
      AppToast.show('请先阅读并同意用户协议和隐私政策');
      return;
    }
    final phone = _phone.text.trim();
    final code = _code.text;
    if (_issuedFor != phone) {
      AppToast.show('请先获取验证码');
      return;
    }
    if (code.length != 4) {
      AppToast.show('请输入4位验证码');
      return;
    }
    setState(() => _isSigningIn = true);
    try {
      final signedIn = await perform(
        ref,
        (repository) => repository.verifyLoginCode(phone, code),
        loadingLabel: '正在登录…',
      );
      if (signedIn) {
        AppToast.show('登录成功');
        if (mounted && ModalRoute.isCurrentOf(context) == true) {
          final navigator = Navigator.of(context);
          // 新账号的资料流程在根页面，先关闭其上的公开详情。
          if (ref.read(communityProvider).value?.me?.name.isEmpty == true) {
            navigator.popUntil((route) => route.isFirst);
          } else {
            navigator.pop(true);
          }
        }
      }
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      PopScope(canPop: !_isSigningIn, child: _buildForm(context));

  /// 登录表单与协议入口。
  Widget _buildForm(BuildContext context) => CommunityPage(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(23, 4, 23, 24),
      children: [
        const Align(alignment: Alignment.centerLeft, child: BackButton()),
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
        const Text(
          '欢迎来到趣约聊',
          style: TextStyle(
            fontSize: 22,
            height: 1.3,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '未注册手机号验证后将自动注册',
          style: TextStyle(color: muted, fontSize: 12),
        ),
        const SizedBox(height: 46),
        _buildInputRow([
          const Text('+86', style: TextStyle(color: ink, fontSize: 14)),
          Container(
            width: 2,
            height: 20,
            color: Colors.white,
            margin: const EdgeInsets.symmetric(horizontal: 10),
          ),
          Expanded(
            child: _buildInput(_phone, '请输入手机号', 11, TextInputType.phone),
          ),
        ]),
        const SizedBox(height: 13),
        _buildInputRow([
          Expanded(child: _buildInput(_code, '输入验证码', 4, TextInputType.number)),
          _buildCodeAction(),
        ]),
        const SizedBox(height: 27),
        _buildLoginAction(
          _isSigningIn ? '登录中…' : '登录',
          isLoading: _isSigningIn,
          _isBusy ? null : _login,
          height: 44,
          enabledLook: !_isBusy && _hasAgreed && _issuedFor != null,
        ),
        const SizedBox(height: 12),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 28,
              height: 37,
              child: Transform.scale(
                scale: .8,
                child: Checkbox(
                  value: _hasAgreed,
                  activeColor: forest,
                  onChanged: (value) =>
                      setState(() => _hasAgreed = value ?? false),
                ),
              ),
            ),
            const Text('我已阅读并同意', style: TextStyle(color: muted, fontSize: 11)),
            _buildLegalLink(context, LegalDocument.userAgreement),
            const Text('与', style: TextStyle(color: muted, fontSize: 11)),
            _buildLegalLink(context, LegalDocument.privacyPolicy),
          ],
        ),
      ],
    ),
  );

  /// 组合登录输入与附加操作。
  Widget _buildInputRow(List<Widget> children) => Container(
    height: 49,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: const Color(0xfff1f1f1),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Row(children: children),
  );

  /// 复用公共输入并保留登录样式。
  Widget _buildInput(
    TextEditingController controller,
    String hint,
    int limit,
    TextInputType type,
  ) => AppTextField(
    controller: controller,
    maxLength: limit,
    formatter: [FilteringTextInputFormatter.digitsOnly],
    keyboardType: type,
    inputStyle: const TextStyle(fontSize: 14, color: ink),
    inputDecoration: InputDecoration(
      filled: false,
      counterText: '',
      isDense: true,
      border: InputBorder.none,
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xff777f79), fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(vertical: 9),
    ),
  );

  /// 显示验证码发送状态，倒计时期间禁用重复发送。
  Widget _buildCodeAction() {
    final canSend = !_isBusy && _resendSeconds == 0;
    final label = _isSendingCode
        ? '发送中…'
        : _resendSeconds > 0
        ? '$_resendSeconds秒后重发'
        : '发送验证码';
    return _buildLoginAction(
      label,
      canSend ? _issue : null,
      height: 33,
      enabledLook: canSend,
      isLoading: _isSendingCode,
    );
  }

  /// 渲染登录页的渐变操作按钮。
  Widget _buildLoginAction(
    String label,
    VoidCallback? action, {
    required double height,
    bool enabledLook = true,
    bool isLoading = false,
  }) => Opacity(
    opacity: enabledLook || isLoading ? 1 : .48,
    child: Material(
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff12ffc0), Color(0xff15ff48)],
          ),
        ),
        child: InkWell(
          onTap: action,
          child: Container(
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                if (isLoading)
                  const SizedBox.square(
                    dimension: 13,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ink,
                    ),
                  ),
                Text(
                  label,
                  style: TextStyle(
                    color: ink,
                    fontSize: height == 44 ? 14 : 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  /// 展示协议入口。
  Widget _buildLegalLink(BuildContext context, LegalDocument document) =>
      InkWell(
        onTap: () => document.open(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            '《${document.title}》',
            style: const TextStyle(
              color: forest,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
}
