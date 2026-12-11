/// 把日期格式转为业务展示文本。
String readableDate(String value, {bool dateOnly = false}) {
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return value;
  final date = '${parsed.year}年${parsed.month}月${parsed.day}日';
  if (dateOnly) return date;
  return '$date ${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}';
}
