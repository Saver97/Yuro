import 'package:asmrapp/data/models/files/child.dart';

enum MediaFileType { audio, video, image, text, other }

/// Resolves a track type from its filename first. The API has historically
/// returned `audio` for some MP4 files, so the extension is authoritative.
MediaFileType mediaFileTypeOf(Child file) {
  final title = (file.title ?? '').toLowerCase();
  final extension = title.contains('.') ? title.substring(title.lastIndexOf('.')) : '';
  const video = {'.mp4', '.mkv', '.webm', '.mov', '.m4v', '.avi', '.flv', '.ts'};
  const image = {'.jpg', '.jpeg', '.png', '.webp', '.gif', '.bmp'};
  const text = {'.txt', '.lrc', '.vtt', '.srt', '.md'};
  const audio = {'.mp3', '.wav', '.flac', '.m4a', '.aac', '.ogg', '.opus'};
  if (video.contains(extension)) return MediaFileType.video;
  if (image.contains(extension)) return MediaFileType.image;
  if (text.contains(extension)) return MediaFileType.text;
  if (audio.contains(extension)) return MediaFileType.audio;
  switch ((file.type ?? '').toLowerCase()) {
    case 'video': return MediaFileType.video;
    case 'image': return MediaFileType.image;
    case 'text': return MediaFileType.text;
    case 'audio': return MediaFileType.audio;
    default: return MediaFileType.other;
  }
}

String? mediaUrlOf(Child file) =>
    (file.mediaStreamUrl?.isNotEmpty == true ? file.mediaStreamUrl : file.mediaDownloadUrl);

