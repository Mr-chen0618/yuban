import 'dart:math' as math;

import 'package:flutter/cupertino.dart';

import '../../../app/theme/community_colors.dart';
import 'figma_selector_layout_widget.dart';

/// 生日使用三列日期轮，活动日期另有小时和分钟列。
class FigmaDatePage extends StatefulWidget {
  const FigmaDatePage({
    required this.title,
    required this.initial,
    required this.minimum,
    required this.isBirthday,
    required this.iconOffset,
    super.key,
  });

  final String title;
  final DateTime initial;
  final DateTime minimum;
  final bool isBirthday;
  final Offset iconOffset;

  @override
  State<FigmaDatePage> createState() => _FigmaDatePageState();
}

class _FigmaDatePageState extends State<FigmaDatePage> {
  late final int _firstYear = widget.isBirthday ? 1906 : widget.minimum.year;
  late final int _lastYear = widget.isBirthday
      ? widget.minimum.year
      : math.max(widget.minimum.year + 2, widget.initial.year);
  late int _year = widget.initial.year.clamp(_firstYear, _lastYear);
  late int _month = widget.initial.month;
  late int _day = widget.initial.day;
  late int _hour = widget.initial.hour;
  late int _minute = widget.initial.minute;
  late final FixedExtentScrollController _dayWheel =
      FixedExtentScrollController(initialItem: _day - 1);

  int get _daysInMonth => DateTime(_year, _month + 1, 0).day;
  DateTime get _selected => DateTime(_year, _month, _day, _hour, _minute);

  @override
  void dispose() {
    _dayWheel.dispose();
    _yearWheel.dispose();
    _monthWheel.dispose();
    _hourWheel.dispose();
    _minuteWheel.dispose();
    super.dispose();
  }

  /// 翻到短月份时夹紧日期，并避免滚轮展示不存在的那一天。
  void _selectMonthOrYear({int? month, int? year}) {
    setState(() {
      _month = month ?? _month;
      _year = year ?? _year;
      _day = math.min(_day, _daysInMonth);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _dayWheel.hasClients &&
          _dayWheel.selectedItem != _day - 1) {
        _dayWheel.jumpToItem(_day - 1);
      }
    });
  }

  /// 使用原稿 42 点间距和选中文字样式构建独立滚轮。
  Widget _buildWheel({
    required int first,
    required int last,
    required int selected,
    required String unit,
    required ValueChanged<int> onSelected,
    FixedExtentScrollController? controller,
  }) => Expanded(
    child: CupertinoPicker.builder(
      itemExtent: 42,
      diameterRatio: 4,
      magnification: 1,
      selectionOverlay: const SizedBox.shrink(),
      scrollController: controller,
      childCount: last - first + 1,
      onSelectedItemChanged: (index) => onSelected(index + first),
      itemBuilder: (context, index) {
        final value = index + first;
        return Center(
          child: Text(
            '${value.toString().padLeft(2, '0')}$unit',
            style: TextStyle(
              fontSize: 13,
              color: value == selected ? const Color(0xff152720) : muted,
              fontWeight: value == selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        );
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final valid = widget.isBirthday
        ? !_selected.isAfter(widget.minimum)
        : !_selected.isBefore(widget.minimum);
    return FigmaSelectorLayout(
      title: widget.title,
      iconOffset: widget.iconOffset,
      isCalendar: true,
      onConfirm: valid ? () => Navigator.pop(context, _selected) : null,
      // 原稿的日期面板由各列独立滚动，选择未确认前不会修改上页。
      child: SizedBox(
        height: 210,
        child: Row(
          children: [
            _buildWheel(
              first: _firstYear,
              last: _lastYear,
              selected: _year,
              unit: '年',
              controller: _yearWheel,
              onSelected: (value) => _selectMonthOrYear(year: value),
            ),
            _buildWheel(
              first: 1,
              last: 12,
              selected: _month,
              unit: '月',
              controller: _monthWheel,
              onSelected: (value) => _selectMonthOrYear(month: value),
            ),
            _buildWheel(
              first: 1,
              last: _daysInMonth,
              selected: _day,
              unit: '日',
              controller: _dayWheel,
              onSelected: (value) => setState(() => _day = value),
            ),
            if (!widget.isBirthday) ...[
              _buildWheel(
                first: 0,
                last: 23,
                selected: _hour,
                unit: '时',
                controller: _hourWheel,
                onSelected: (value) => setState(() => _hour = value),
              ),
              _buildWheel(
                first: 0,
                last: 59,
                selected: _minute,
                unit: '分',
                controller: _minuteWheel,
                onSelected: (value) => setState(() => _minute = value),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // 每列在同一路由内保留滚动位置，重建时不复用其他列的选择。
  late final _yearWheel = FixedExtentScrollController(
    initialItem: _year - _firstYear,
  );
  late final _monthWheel = FixedExtentScrollController(initialItem: _month - 1);
  late final _hourWheel = FixedExtentScrollController(initialItem: _hour);
  late final _minuteWheel = FixedExtentScrollController(initialItem: _minute);
}
