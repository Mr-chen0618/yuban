import 'package:flutter/material.dart';

import '../../../app/theme/community_colors.dart';
import 'figma_selector_layout_widget.dart';

/// 编辑性别与多种业务筛选使用同一 Figma 全屏单选样式。
class FigmaOptionPage extends StatefulWidget {
  const FigmaOptionPage({
    required this.title,
    required this.options,
    required this.initial,
    required this.iconOffset,
    super.key,
  });

  final String title;
  final List<String> options;
  final String initial;
  final Offset iconOffset;

  @override
  State<FigmaOptionPage> createState() => _FigmaOptionPageState();
}

class _FigmaOptionPageState extends State<FigmaOptionPage> {
  late String? _selected = widget.options.contains(widget.initial)
      ? widget.initial
      : null;

  @override
  Widget build(BuildContext context) => FigmaSelectorLayout(
    title: widget.title,
    iconOffset: widget.iconOffset,
    onConfirm: _selected == null
        ? null
        : () => Navigator.pop(context, _selected),
    // 选择卡片颜色随当前选中项更新，返回时不会提交。
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        for (final option in widget.options)
          Semantics(
            selected: _selected == option,
            button: true,
            child: Material(
              color: _selected == option
                  ? const Color(0xffe1f7ec)
                  : const Color(0xfff4f6f4),
              borderRadius: BorderRadius.circular(13),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => setState(() => _selected = option),
                child: SizedBox(
                  height: 44,
                  child: Center(
                    child: Text(
                      option,
                      style: TextStyle(
                        fontSize: 14,
                        color: _selected == option
                            ? const Color(0xff116747)
                            : ink,
                        fontWeight: _selected == option
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
