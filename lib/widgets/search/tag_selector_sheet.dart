import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/tags/tag_item.dart';

class TagSelectorSheet extends StatefulWidget {
  final List<TagItem> tags;
  final Set<String> included;
  final Set<String> excluded;
  const TagSelectorSheet({super.key, required this.tags, required this.included, required this.excluded});
  @override
  State<TagSelectorSheet> createState() => _TagSelectorSheetState();
}
class _TagSelectorSheetState extends State<TagSelectorSheet> {
  late Set<String> included = {...widget.included};
  late Set<String> excluded = {...widget.excluded};
  String filter = '';
  void _cycleTag(String name) {
    setState(() {
      if (included.contains(name)) {
        included.remove(name);
        excluded.add(name);
      } else if (excluded.contains(name)) {
        excluded.remove(name);
      } else {
        included.add(name);
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    final visible = widget.tags.where((tag) => tag.displayName.toLowerCase().contains(filter.toLowerCase())).take(120).toList();
    return SafeArea(child: DraggableScrollableSheet(expand: false, initialChildSize: .72, maxChildSize: .95, builder: (_, controller) => Material(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), child: TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Filter tags'), onChanged: (value) => setState(() => filter = value))),
        Expanded(child: ListView.builder(controller: controller, itemCount: visible.length, itemBuilder: (_, index) {
          final tag = visible[index];
          final state = included.contains(tag.name) ? 'Include' : excluded.contains(tag.name) ? 'Exclude' : 'None';
          return ListTile(
            title: Text(tag.displayName),
            subtitle: Text('${tag.count} works · tap cycles None / Include / Exclude'),
            trailing: Chip(label: Text(state), backgroundColor: state == 'Exclude' ? Theme.of(context).colorScheme.errorContainer : null),
            onTap: () => _cycleTag(tag.name),
          );
        })),
        Padding(padding: const EdgeInsets.all(12), child: Row(children: [
          TextButton(onPressed: () => setState(() { included.clear(); excluded.clear(); }), child: const Text('Reset')),
          const Spacer(),
          OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          const SizedBox(width: 12),
          FilledButton(onPressed: () => Navigator.pop(context, <String, List<String>>{'included': included.toList(), 'excluded': excluded.toList()}), child: const Text('Apply')),
        ])),
      ]),
    )));
  }
}

