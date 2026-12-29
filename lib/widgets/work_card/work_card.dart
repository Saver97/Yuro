import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'components/work_cover_image.dart';
import 'components/work_info_section.dart';

class WorkCard extends StatelessWidget {
  final Work work;
  final VoidCallback? onTap;

  const WorkCard({
    super.key,
    required this.work,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: isDark ? 0 : 3,
      shadowColor: Theme.of(context).colorScheme.shadow.withOpacity(.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant.withOpacity(.35),
        ),
      ),
      color: isDark
          ? Theme.of(context).colorScheme.surfaceContainerLow
          : Theme.of(context).colorScheme.surface,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WorkCoverImage(
              imageUrl: work.mainCoverUrl ?? '',
              workId: work.id ?? 0,
              sourceId: work.sourceId ?? '',
              duration: work.duration,
              hasSubtitle: work.hasSubtitle == true,
            ),
            Expanded(
              child: WorkInfoSection(work: work),
            ),
          ],
        ),
      ),
    );
  }
}
