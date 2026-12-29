import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/files/child.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:asmrapp/utils/file_size_formatter.dart';
import 'package:asmrapp/utils/media_file_type.dart';

class WorkFileItem extends StatelessWidget {
  final Child file;
  final double indentation;
  final Function(Child file)? onFileTap;
  const WorkFileItem({super.key, required this.file, required this.indentation, this.onFileTap});

  @override
  Widget build(BuildContext context) {
    final type = mediaFileTypeOf(file);
    final scheme = Theme.of(context).colorScheme;
    final icon = switch (type) {
      MediaFileType.audio => Icons.audio_file,
      MediaFileType.video => Icons.video_file,
      MediaFileType.image => Icons.image,
      MediaFileType.text => Icons.description,
      MediaFileType.other => Icons.insert_drive_file,
    };
    final color = switch (type) {
      MediaFileType.audio => Colors.green,
      MediaFileType.video => Colors.deepPurple,
      MediaFileType.image => Colors.blue,
      MediaFileType.text => Colors.orange,
      MediaFileType.other => scheme.onSurfaceVariant,
    };
    return Padding(
      padding: EdgeInsets.only(left: indentation),
      child: ListTile(
        title: Text(file.title ?? '', style: TextStyle(color: scheme.onSurface)),
        subtitle: Text(FileSizeFormatter.format(file.size), style: TextStyle(color: scheme.onSurfaceVariant)),
        leading: Icon(icon, color: color),
        dense: true,
        onTap: onFileTap == null ? null : () {
          AppLogger.debug('Open media file: ${file.title} ($type)');
          onFileTap!.call(file);
        },
      ),
    );
  }
}

