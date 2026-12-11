import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/shared/form/widgets/app_text_field.dart';

/// 复用输入底层并应用现有圆角表单样式。
class Field extends StatelessWidget {
  const Field(
    this.controller,
    this.hint, {
    this.lines = 1,
    this.max,
    this.keyboard,
    super.key,
  });
  final TextEditingController controller;
  final String hint;
  final int lines;
  final int? max;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) => AppTextField(
    controller: controller,
    maxLines: lines,
    maxLength: max,
    keyboardType: keyboard,
    inputStyle: const TextStyle(color: ink),
    inputDecoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: muted),
      filled: true,
      fillColor: const Color(0xfff1f1f1),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      counterText: '',
    ),
  );
}
