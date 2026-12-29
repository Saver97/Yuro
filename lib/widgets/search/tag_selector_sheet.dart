import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/tags/tag_item.dart';

class TagSelectorSheet extends StatefulWidget {
  final List<TagItem> tags;
  final Set<String> included;
  final Set<String> excluded;

  const TagSelectorSheet({
    super.key,
    required this.tags,
    required this.included,
    required this.excluded,
  });

  @override
  State<TagSelectorSheet> createState() => _TagSelectorSheetState();
}

class _TagSelectorSheetState extends State<TagSelectorSheet> {
  late Set<String> included = {...widget.included};
  late Set<String> excluded = {...widget.excluded};
  String filter = '';

  void _cycleTag(String name) {
    setState(() {
      if (included.remove(name)) {
        excluded.add(name);
      } else if (excluded.remove(name)) {
      } else {
        included.add(name);
      }
    });
  }

  String _localizedName(TagItem tag, Iterable<String> keys) {
    for (final key in keys) {
      final value = tag.i18n[key];
      if (value is Map && '${value['name'] ?? ''}'.isNotEmpty) {
        return '${value['name']}';
      }
      if (value is String && value.isNotEmpty) return value;
    }
    return '';
  }

  bool _matchesFilter(TagItem tag) {
    final query = filter.trim().toLowerCase();
    if (query.isEmpty) return true;
    final names = <String>[
      tag.displayName,
      tag.name,
      _localizedName(tag, const ['zhName', 'zh-cn', 'zh_cn']),
      _localizedName(tag, const ['jaName', 'ja-jp', 'ja_jp']),
    ];
    return names.any((name) => name.toLowerCase().contains(query));
  }

  String _stateLabel(String name) {
    if (included.contains(name)) return '包含';
    if (excluded.contains(name)) return '排除';
    return '未选';
  }

  @override
  Widget build(BuildContext context) {
    final visible = widget.tags.where(_matchesFilter).take(120).toList();
    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: .72,
        maxChildSize: .95,
        builder: (_, controller) => Material(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  '筛选标签（支持中／日／原名）',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  '点击循环切换：未选 → 包含 → 排除 → 未选',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: '搜索标签名称',
                  ),
                  onChanged: (value) => setState(() => filter = value),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: controller,
                  itemCount: visible.length,
                  itemBuilder: (_, index) {
                    final tag = visible[index];
                    final state = _stateLabel(tag.name);
                    return ListTile(
                      title: Text(tag.displayName),
                      subtitle: Text('${tag.count} 部作品'),
                      trailing: Chip(
                        label: Text(state),
                        backgroundColor: state == '排除'
                            ? Theme.of(context).colorScheme.errorContainer
                            : state == '包含'
                                ? Theme.of(context).colorScheme.secondaryContainer
                                : null,
                      ),
                      onTap: () => _cycleTag(tag.name),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => setState(() {
                        included.clear();
                        excluded.clear();
                      }),
                      child: const Text('重置'),
                    ),
                    const Spacer(),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('取消'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: () => Navigator.pop(
                        context,
                        <String, List<String>>{
                          'included': included.toList(),
                          'excluded': excluded.toList(),
                        },
                      ),
                      child: const Text('应用'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
