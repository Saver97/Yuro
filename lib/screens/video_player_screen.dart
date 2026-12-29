import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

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
      final video = VideoPlayerController.networkUrl(Uri.parse(widget.url));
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
        ? Padding(padding: const EdgeInsets.all(24), child: Text('视频无法播放\n$_error', textAlign: TextAlign.center))
        : _chewie == null ? const CircularProgressIndicator() : Chewie(controller: _chewie!)),
  );
}

