import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/files/child.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:asmrapp/utils/file_size_formatter.dart';
import 'package:asmrapp/utils/media_file_type.dart';

class WorkFileItem extends StatelessWidget {
  final Child file;
  final double indentation;
  final Function(Child file)? onFileTap;
  const WorkFileItem({
    super.key,
    required this.file,
    required this.indentation,
    this.onFileTap,
  });

  String _typeLabel(MediaFileType type) {
    switch (type) {
      case MediaFileType.audio:
        return '音频';
      case MediaFileType.video:
        return '视频';
      case MediaFileType.image:
        return '图片';
      case MediaFileType.text:
        return '文本';
      case MediaFileType.other:
        return '文件';
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = mediaFileTypeOf(file);
    final scheme = Theme.of(context).colorScheme;
    final icon = switch (type) {
      MediaFileType.audio => Icons.audio_file_rounded,
      MediaFileType.video => Icons.video_file_rounded,
      MediaFileType.image => Icons.image_rounded,
      MediaFileType.text => Icons.description_rounded,
      MediaFileType.other => Icons.insert_drive_file_rounded,
    };
    final color = switch (type) {
      MediaFileType.audio => scheme.secondary,
      MediaFileType.video => scheme.tertiary,
      MediaFileType.image => scheme.primary,
      MediaFileType.text => scheme.error,
      MediaFileType.other => scheme.onSurfaceVariant,
    };
    return Padding(
      padding: EdgeInsets.only(left: indentation),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        title: Text(
          file.title ?? '',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: scheme.onSurface),
        ),
        subtitle: Text(
          '${_typeLabel(type)} · ${FileSizeFormatter.format(file.size)}',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withOpacity(.13),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        dense: true,
        onTap: onFileTap == null ? null : () {
          AppLogger.debug('Open media file: ${file.title} ($type)');
          onFileTap!.call(file);
        },
      ),
    );
  }
}
