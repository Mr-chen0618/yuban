import 'package:flutter/material.dart';

/// 跨原稿内表单共用的绿渐变确认按钮。
class FigmaGradientAction extends StatelessWidget {
  const FigmaGradientAction(
    this.label,
    this.onTap, {
    this.height = 48,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    borderRadius: BorderRadius.circular(height / 2),
    clipBehavior: Clip.antiAlias,
    child: Ink(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: onTap == null
              ? const [Color(0xffcff4e8), Color(0xffd6f4d4)]
              : const [Color(0xff12ffc0), Color(0xff15ff48)],
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xff10271d),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
