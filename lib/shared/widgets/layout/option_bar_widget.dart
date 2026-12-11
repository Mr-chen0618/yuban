import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';

/// 横向展示可切换的筛选选项。
class OptionBar extends StatelessWidget {
  const OptionBar(this.options, this.selected, this.change, {super.key});
  final List<String> options;
  final int selected;
  final ValueChanged<int> change;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 46,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      scrollDirection: Axis.horizontal,
      itemCount: options.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, index) => ChoiceChip(
        selected: index == selected,
        label: Text(options[index]),
        onSelected: (_) => change(index),
        showCheckmark: false,
        selectedColor: pale,
        backgroundColor: Colors.white,
        side: BorderSide.none,
      ),
    ),
  );
}
