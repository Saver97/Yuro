import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/works/work.dart';

class WorkFooter extends StatelessWidget {
  final Work work;

  const WorkFooter({
    super.key,
    required this.work,
  });

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: 10,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            work.release ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        const SizedBox(width: 8),
        Text('销量 ${work.dlCount ?? 0}', style: style),
      ],
    );
  }
}
