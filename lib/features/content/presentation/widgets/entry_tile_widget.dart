import 'package:flutter/material.dart';
import 'package:flutter_ios_youbanliao2/app/theme/community_colors.dart';
import 'package:flutter_ios_youbanliao2/core/utils/display_date.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/enum/entry_kind.dart';
import 'package:flutter_ios_youbanliao2/features/content/data/model/entry_model.dart';
import 'package:flutter_ios_youbanliao2/features/profile/data/model/profile_model.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/images/local_art_widget.dart';
import 'package:flutter_ios_youbanliao2/shared/widgets/layout/card_panel_widget.dart';

/// 展示活动或动态的摘要与状态。
class EntryTile extends StatelessWidget {
  const EntryTile(
    this.entry,
    this.profile, {
    required this.onTap,
    this.status,
    super.key,
  });
  final Entry entry;
  final Profile? profile;
  final VoidCallback onTap;
  final String? status;

  @override
  Widget build(BuildContext context) => Panel(
    padding: EdgeInsets.zero,
    child: ListTile(
      title: Text(
        entry.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        [
          if (entry.time.isNotEmpty) readableDate(entry.time),
          if (entry.place.isNotEmpty) entry.place,
          if (profile != null)
            entry.kind == EntryKind.activity
                ? '${profile!.name} 发起'
                : profile!.name,
        ].join('\n'),
        style: const TextStyle(fontSize: 12, color: muted),
      ),
      leading: entry.images.isEmpty
          ? null
          : ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox.square(
                dimension: 56,
                child: Art(entry.images.first),
              ),
            ),
      trailing: status == null
          ? const Icon(Icons.chevron_right, size: 18)
          : Text(status!, style: const TextStyle(color: forest, fontSize: 12)),
      onTap: onTap,
    ),
  );
}
