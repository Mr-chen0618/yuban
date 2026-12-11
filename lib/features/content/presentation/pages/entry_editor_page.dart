import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/di/community_provider.dart';
import 'package:flutter_ios_youbanliao2/app/presentation/perform_action.dart';
import 'package:flutter_ios_youbanliao2/core/storage/local_media_service.dart';
import 'package:flutter_ios_youbanliao2/core/utils/display_date.dart';
import 'package:flutter_ios_youbanliao2/features/activity/presentation/constant/activity_categories.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/enum/entry_kind.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/model/entry_model.dart';
import 'package:flutter_ios_youbanliao2/shared/form/widgets/app_text_field.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/feedback/app_toast.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/gestures/app_tap_area.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/figma_sprite_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/card_panel_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/community_scaffold_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/option_sheet_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// 复用活动和动态的编辑表单。
class EntryEditor extends ConsumerStatefulWidget {
  const EntryEditor(this.kind, {this.entry, super.key});
  final EntryKind kind;
  final Entry? entry;
  @override
  ConsumerState<EntryEditor> createState() => _EntryEditorState();
}

/// 持有页面局部交互状态和输入控制器。
class _EntryEditorState extends ConsumerState<EntryEditor> {
  late final _title = TextEditingController(text: widget.entry?.title);
  late final _body = TextEditingController(text: widget.entry?.body);
  late final _place = TextEditingController(text: widget.entry?.place);
  late final _cancellation = TextEditingController(
    text: widget.entry?.cancellation,
  );
  late final _images = <String>[...?widget.entry?.images];
  late String _category = widget.entry?.category ?? '运动';
  late String _time = widget.entry?.time ?? '';
  late String _deadline = widget.entry?.deadline ?? '';
  late String _cost = widget.entry?.cost ?? '免费';
  late int _capacity = widget.entry?.capacity ?? 1;
  late bool _isPrivate = widget.entry?.private ?? false;
  bool _isSaving = false;
  bool _isChoosingImage = false;
  bool get _isActivity => widget.kind == EntryKind.activity;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _place.dispose();
    _cancellation.dispose();
    super.dispose();
  }

  /// 选择相册图片并更新当前编辑草稿。
  Future<void> _pickImage({bool cover = false}) async {
    if (_isChoosingImage) return;
    setState(() => _isChoosingImage = true);
    try {
      final result = await const LocalMedia().pickPhoto();
      if (mounted && result != null) {
        setState(() {
          if (cover && _images.isNotEmpty) {
            _images[0] = result;
          } else {
            _images.add(result);
          }
        });
      }
    } catch (error) {
      AppToast.showError(error);
    } finally {
      if (mounted) setState(() => _isChoosingImage = false);
    }
  }

  /// 打开字段选项并应用确认值。
  Future<void> _choose(
    String label,
    List<String> choices,
    String previous,
    ValueChanged<String> apply,
  ) async {
    final selected = await pickOption(context, label, choices, previous);
    if (mounted && selected != null) setState(() => apply(selected));
  }

  /// 设置活动时间或报名截止时间。
  Future<void> _date(bool isDeadline) async {
    final value = await pickDate(
      context,
      isDeadline ? '选择报名截止时间' : '选择活动时间',
      initial: DateTime.tryParse(isDeadline ? _deadline : _time),
    );
    if (!mounted || value == null) return;
    setState(() {
      if (isDeadline) {
        _deadline = value.toIso8601String();
      } else {
        _time = value.toIso8601String();
      }
    });
  }

  /// 验证并提交当前编辑内容。
  Future<void> _save() async {
    final actor = ref.read(communityProvider).value?.currentId;
    if (actor == null) return;
    if (_body.text.trim().isEmpty ||
        (_isActivity &&
            (_title.text.trim().isEmpty ||
                _place.text.trim().isEmpty ||
                _time.isEmpty ||
                _deadline.isEmpty))) {
      AppToast.show(_isActivity ? '请填写标题、介绍、地点、活动时间和报名截止时间' : '请输入动态内容');
      return;
    }
    final ends = DateTime.tryParse(_deadline);
    final starts = DateTime.tryParse(_time);
    if (_isActivity && ends != null && starts != null && ends.isAfter(starts)) {
      AppToast.show('报名截止时间不能晚于活动时间');
      return;
    }
    final content = _body.text.trim();
    final entry = Entry(
      id: widget.entry?.id ?? const Uuid().v4(),
      owner: actor,
      kind: widget.kind,
      title: _isActivity
          ? _title.text.trim()
          : String.fromCharCodes(content.runes.take(30)),
      body: content,
      category: _isActivity ? _category : '',
      place: _place.text.trim(),
      time: _time,
      deadline: _deadline,
      cost: _cost,
      capacity: _isActivity ? _capacity : 0,
      images: List.of(_images),
      private: _isPrivate,
      cancellation: _cancellation.text.trim(),
      completed: widget.entry?.completed ?? false,
      date: widget.entry?.date ?? DateTime.now().toIso8601String(),
    );
    setState(() => _isSaving = true);
    final done = await perform(
      ref,
      (repository) => repository.saveEntry(entry),
    );
    if (!mounted) return;
    if (done) {
      Navigator.pop(context, entry.id);
    } else {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final action = widget.entry != null ? '保存' : '发布';
    final subject = _isActivity ? '活动' : '动态';
    return CommunityPage(
      title: '$action$subject',
      useTranslucentHeader: true,
      // 使用原稿的满宽渐变提交，同时提供稳定自动化定位。
      bottom: AppTapArea(
        key: const ValueKey('entry-editor-submit'),
        onTap: _isSaving || _isChoosingImage ? null : _save,
        child: Container(
          height: 45,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xff12ffc0), Color(0xff15ff48)],
            ),
          ),
          child: Text(
            '$action$subject',
            style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 3, 12, 14),
        children: [
          // 标题、正文、头图和相册都属于同一块白色表单卡。
          Panel(
            padding: const EdgeInsets.all(11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_isActivity) ...[
                  _buildInput(_title, '给活动起个清楚的标题', max: 60, heading: true),
                  const Divider(height: 1, color: Color(0xffe0e7e2)),
                ],
                SizedBox(
                  height: _isActivity ? 96 : 153,
                  child: _buildInput(
                    _body,
                    _isActivity ? '介绍活动安排、集合方式和想找的搭子' : '记录今天的活动和见闻',
                    lines: _isActivity ? 4 : 7,
                    max: 500,
                  ),
                ),
                _buildMedia(),
              ],
            ),
          ),
          const SizedBox(height: 9),
          if (_isActivity) ...[
            _buildGroup([
              _buildRow(
                0,
                '活动类型',
                value: _category,
                onTap: () => _choose(
                  '选择活动类型',
                  categories,
                  _category,
                  (value) => _category = value,
                ),
              ),
              _buildRow(
                1,
                '活动时间',
                value: _time.isEmpty ? '请选择活动时间' : readableDate(_time),
                onTap: () => _date(false),
              ),
              _buildRow(
                2,
                '活动地点',
                field: _buildInput(
                  _place,
                  '公共集合点',
                  max: 60,
                  rightAligned: true,
                ),
              ),
            ]),
            const SizedBox(height: 9),
            _buildGroup([
              _buildCost(),
              _buildRow(
                4,
                '同行名额',
                value: '$_capacity 位搭子',
                onTap: () => _choose(
                  '同行名额',
                  List.generate(
                    20,
                    (index) => '${index + 1} 位搭子',
                    growable: false,
                  ),
                  '$_capacity 位搭子',
                  (value) => _capacity = int.parse(value.split(' ').first),
                ),
              ),
              _buildRow(
                5,
                '报名截止',
                value: _deadline.isEmpty
                    ? '请选择报名截止时间'
                    : readableDate(_deadline),
                onTap: () => _date(true),
              ),
              _buildRow(
                6,
                '取消说明',
                field: _buildInput(
                  _cancellation,
                  '选填',
                  max: 100,
                  rightAligned: true,
                ),
              ),
            ]),
          ] else
            _buildGroup([
              _buildRow(
                6,
                '可见范围',
                value: _isPrivate ? '仅自己可见' : '公开',
                onTap: () => _choose(
                  '选择可见范围',
                  ['公开', '仅自己可见'],
                  _isPrivate ? '仅自己可见' : '公开',
                  (value) => _isPrivate = value != '公开',
                ),
              ),
            ]),
        ],
      ),
    );
  }

  /// 复用无边框公共输入，尺寸和对齐跟随原稿区域。
  Widget _buildInput(
    TextEditingController controller,
    String hint, {
    required int max,
    int lines = 1,
    bool heading = false,
    bool rightAligned = false,
  }) => AppTextField(
    controller: controller,
    maxLines: lines,
    maxLength: max,
    textAlign: rightAligned ? TextAlign.end : TextAlign.start,
    inputStyle: TextStyle(
      color: ink,
      fontSize: heading ? 18 : 14,
      fontWeight: heading ? FontWeight.w600 : FontWeight.w400,
    ),
    inputDecoration: InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: const Color(0xff687772),
        fontSize: heading ? 18 : 14,
        fontWeight: heading ? FontWeight.w600 : FontWeight.w400,
      ),
      border: InputBorder.none,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 2,
        vertical: rightAligned ? 8 : 10,
      ),
      isDense: true,
      counterText: '',
    ),
  );

  /// 选图位置保留原稿图标，选择、替换和删除均更新同一草稿。
  Widget _buildMedia() => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      if (_isActivity) _buildPhotoAdd('选择头图', () => _pickImage(cover: true)),
      if (_images.length < 6)
        _buildPhotoAdd(_isActivity ? '活动图片' : '从相册选择', _pickImage),
      for (var index = 0; index < _images.length; index++)
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 82,
            height: 70,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Art(_images[index]),
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      minimumSize: const Size(28, 28),
                    ),
                    tooltip: '移除图片',
                    onPressed: () => setState(() => _images.removeAt(index)),
                    icon: const Icon(Icons.close, size: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );

  Widget _buildPhotoAdd(String label, VoidCallback tap) => AppTapArea(
    onTap: _isChoosingImage ? null : tap,
    child: Container(
      width: 82,
      height: 70,
      decoration: BoxDecoration(
        color: const Color(0xffeef2ef),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildIcon(7),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Color(0xff526159)),
          ),
        ],
      ),
    ),
  );

  /// 按原稿的精灵图位置选取对应字段图标。
  Widget _buildIcon(int index) => FigmaSprite(
    asset: 'activity_exhibit_gallery_a.png',
    viewport: 31,
    spriteSize: const Size(124, 62),
    offset: Offset(-31.0 * (index % 4), -31.0 * (index ~/ 4)),
  );

  Widget _buildGroup(List<Widget> rows) => Panel(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Column(
      children: [
        for (final (index, row) in rows.indexed) ...[
          if (index > 0) const Divider(height: 1, color: Color(0xffe0e7e2)),
          row,
        ],
      ],
    ),
  );

  /// 字段值在右侧，直接输入的行不显示跳转箭头。
  Widget _buildRow(
    int icon,
    String label, {
    String? value,
    Widget? field,
    VoidCallback? onTap,
  }) => AppTapArea(
    onTap: onTap,
    child: SizedBox(
      height: 51,
      child: Row(
        spacing: 5,
        children: [
          _buildIcon(icon),
          Text(
            label,
            style: const TextStyle(
              color: ink,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          if (field != null)
            Expanded(child: field)
          else ...[
            Expanded(
              child: Text(
                value ?? '',
                textAlign: TextAlign.end,
                style: const TextStyle(color: muted, fontSize: 14),
              ),
            ),
            const Icon(Icons.chevron_right, size: 17, color: muted),
          ],
        ],
      ),
    ),
  );

  /// 原稿的常用费用选项可直接切换，保留其他已支持方式。
  Widget _buildCost() => SizedBox(
    height: 51,
    child: Row(
      spacing: 5,
      children: [
        _buildIcon(3),
        Expanded(
          child: AppTapArea(
            onTap: () => _choose(
              '费用方式',
              ['免费', 'AA', '自费'],
              _cost,
              (value) => _cost = value,
            ),
            child: const Text(
              '费用方式',
              style: TextStyle(
                color: ink,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ),
        for (final cost in ['免费', 'AA', if (_cost == '自费') '自费'])
          AppTapArea(
            onTap: () => setState(() => _cost = cost),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                color: _cost == cost
                    ? const Color(0xffd5f9a0)
                    : const Color(0xfff2f4f2),
              ),
              child: Text(
                cost,
                style: const TextStyle(color: ink, fontSize: 13),
              ),
            ),
          ),
      ],
    ),
  );
}
