import 'package:flutter/widgets.dart';
import 'package:flutter_ios_youbanliao2/app/navigation/open_page.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/app_web_page.dart';

/// 登录和设置共用的协议地址及打开方式。
enum LegalDocument {
  privacyPolicy('隐私政策', 'https://docs.qq.com/doc/DYXVFTFdLakpkbm9z'),
  userAgreement('用户协议', 'https://docs.qq.com/doc/DYXp6TWZQQW5XVVB2');

  const LegalDocument(this.title, this._url);

  final String title;
  final String _url;

  /// 通过应用自己的导航打开协议。
  Future<void> open(BuildContext context) async {
    await openPage<void>(
      context,
      AppWebPage(title: title, uri: Uri.parse(_url)),
    );
  }
}
