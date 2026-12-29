import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/data/models/works/tag.dart';

class WorkTagsPanel extends StatelessWidget {
  final Work work;

  const WorkTagsPanel({
    super.key,
    required this.work,
  });

  String _getLocalizedTagName(Tag tag) {
    final zhName = tag.i18n?.zhCn?.name;
    if (zhName != null && zhName.isNotEmpty) return zhName;
    final jaName = tag.i18n?.jaJp?.name;
    if (jaName != null && jaName.isNotEmpty) return jaName;
    return tag.name ?? '';
  }

  List<String> _voiceNames() {
    return (work.vas ?? const <dynamic>[])
        .map((value) {
          if (value is Map) return value['name']?.toString() ?? '';
          return value.toString();
        })
        .where((name) => name.isNotEmpty)
        .toList();
  }

  Widget _badge(
    BuildContext context,
    String label,
    Color background,
    Color foreground, {
    double maxWidth = 150,
  }) {
    return Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontSize: 10.5,
              height: 1.1,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final voices = _voiceNames();
    final tags = (work.tags ?? const <Tag>[])
        .map(_getLocalizedTagName)
        .where((tag) => tag.isNotEmpty)
        .toList();
    final visibleVoices = voices.take(2).toList();
    final visibleTags = tags.take(4).toList();
    final children = <Widget>[];

    if (work.circle?.name?.isNotEmpty == true) {
      children.add(
        _badge(
          context,
          work.circle!.name!,
          scheme.secondaryContainer.withOpacity(.82),
          scheme.onSecondaryContainer,
        ),
      );
    }
    children.addAll(
      visibleVoices.map(
        (name) => _badge(
          context,
          name,
          scheme.tertiaryContainer.withOpacity(.82),
          scheme.onTertiaryContainer,
        ),
      ),
    );
    if (voices.length > visibleVoices.length) {
      children.add(
        _badge(
          context,
          '+${voices.length - visibleVoices.length}',
          scheme.tertiaryContainer.withOpacity(.82),
          scheme.onTertiaryContainer,
          maxWidth: 48,
        ),
      );
    }
    if (work.hasSubtitle == true) {
      children.add(
        _badge(
          context,
          '字幕',
          scheme.primaryContainer.withOpacity(.82),
          scheme.onPrimaryContainer,
          maxWidth: 56,
        ),
      );
    }
    children.addAll(
      visibleTags.map(
        (name) => _badge(
          context,
          name,
          scheme.surfaceContainerHighest.withOpacity(.82),
          scheme.onSurfaceVariant,
        ),
      ),
    );
    if (tags.length > visibleTags.length) {
      children.add(
        _badge(
          context,
          '+${tags.length - visibleTags.length}',
          scheme.surfaceContainerHighest.withOpacity(.82),
          scheme.onSurfaceVariant,
          maxWidth: 48,
        ),
      );
    }

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: children,
    );
  }
}
