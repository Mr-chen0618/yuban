import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';

import 'figma_date_page.dart';
import 'figma_option_page.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/primary_button_widget.dart';

/// 从底部弹层确认单个选项。
class OptionSheet extends StatefulWidget {
  const OptionSheet(this.title, this.options, this.initial, {super.key});
  final String title;
  final List<String> options;
  final String initial;
  @override
  State<OptionSheet> createState() => _OptionSheetState();
}

/// 保留用户尚未确认的单选项。
class _OptionSheetState extends State<OptionSheet> {
  late String _value = widget.options.contains(widget.initial)
      ? widget.initial
      : widget.options.first;

  // 选择项与确认操作。
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final option in widget.options)
                  ListTile(
                    title: Text(option),
                    onTap: () => setState(() => _value = option),
                    trailing: _value == option
                        ? const Icon(Icons.check_circle, color: forest)
                        : null,
                  ),
              ],
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: Primary('确认', () => Navigator.pop(context, _value)),
          ),
        ],
      ),
    ),
  );
}

/// 原稿有独立页面的选择进入全屏，其他通用选择保留弹层。
Future<String?> pickOption(
  BuildContext context,
  String title,
  List<String> options,
  String current,
) {
  final icon = switch (title) {
    '选择性别' || '你的性别' => const Offset(-50.59, -10),
    '选择活动类型' => const Offset(-86, -10),
    '选择可见范围' => const Offset(-50.09, -43),
    '选择反馈类型' => const Offset(-86.09, -43.19),
    _ => null,
  };
  if (icon == null) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      builder: (_) => OptionSheet(title, options, current),
    );
  }
  return Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) => FigmaOptionPage(
        title: title,
        options: options,
        initial: current,
        iconOffset: icon,
      ),
    ),
  );
}

/// 使用原稿的三列生日滚轮或五列活动时间滚轮。
Future<DateTime?> pickDate(
  BuildContext context,
  String title, {
  DateTime? initial,
  bool birthday = false,
}) {
  final now = DateTime.now();
  var value =
      initial ??
      (birthday
          ? DateTime(now.year - 26, 1, 1)
          : now.add(const Duration(days: 1)));
  if (birthday && value.isAfter(now)) value = now;
  if (!birthday && value.isBefore(now)) {
    value = now.add(const Duration(minutes: 1));
  }
  final icon = birthday
      ? const Offset(-14.19, -9)
      : title == '选择报名截止时间'
      ? const Offset(-14.19, -42.5)
      : const Offset(-122.3, -10);
  return Navigator.of(context).push<DateTime>(
    MaterialPageRoute(
      builder: (_) => FigmaDatePage(
        title: title,
        initial: value,
        minimum: now,
        isBirthday: birthday,
        iconOffset: icon,
      ),
    ),
  );
}
