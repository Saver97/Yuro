import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:get_it/get_it.dart';
import 'package:asmrapp/data/services/api_service.dart';
import 'package:flutter/services.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String url;
  final String title;
  const VideoPlayerScreen({super.key, required this.url, required this.title});
  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  VideoPlayerController? _video;
  ChewieController? _chewie;
  String? _error;
  @override
  void initState() { super.initState(); _init(); }
  Future<void> _init() async {
    try {
      final video = VideoPlayerController.networkUrl(Uri.parse(widget.url),
          httpHeaders: await GetIt.I<ApiService>().authHeaders());
      await video.initialize();
      if (!mounted) { await video.dispose(); return; }
      setState(() {
        _video = video;
        _chewie = ChewieController(videoPlayerController: video, autoPlay: true,
            looping: false, allowFullScreen: true, allowPlaybackSpeedChanging: true);
      });
    } catch (e) { if (mounted) setState(() => _error = '$e'); }
  }
  @override
  void dispose() { _chewie?.dispose(); _video?.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: Center(child: _error != null
        ? Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [Text('视频无法播放\n$_error', textAlign: TextAlign.center), const SizedBox(height: 12), OutlinedButton.icon(icon: const Icon(Icons.copy), label: const Text('复制链接后用外部播放器打开'), onPressed: () { Clipboard.setData(ClipboardData(text: widget.url)); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('链接已复制'))); })]))
        : _chewie == null ? const CircularProgressIndicator() : Chewie(controller: _chewie!)),
  );
}

