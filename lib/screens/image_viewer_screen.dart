import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/files/child.dart';
import 'package:asmrapp/utils/media_file_type.dart';
import 'package:asmrapp/data/services/api_service.dart';
import 'package:get_it/get_it.dart';
import 'dart:typed_data';

class ImageViewerScreen extends StatefulWidget {
  final List<Child> images;
  final int initialIndex;
  const ImageViewerScreen({super.key, required this.images, this.initialIndex = 0});

  @override
  State<ImageViewerScreen> createState() => _ImageViewerScreenState();
}

class _ImageViewerScreenState extends State<ImageViewerScreen> {
  late final PageController _controller;
  late int _index;
  final Map<int, Future<Uint8List>> _loads = {};
  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = PageController(initialPage: _index);
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  Future<Uint8List> _load(int index) {
    return _loads[index] ??= GetIt.I<ApiService>().getMediaBytes(mediaUrlOf(widget.images[index])!);
  }
  void _retry(int index) {
    _loads.remove(index);
    setState(() {});
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      title: Text('${widget.images[_index].title ?? '图片'} · ${_index + 1} / ${widget.images.length}'),
    ),
    body: PageView.builder(
      controller: _controller,
      itemCount: widget.images.length,
      onPageChanged: (value) => setState(() => _index = value),
      itemBuilder: (_, index) {
        final url = mediaUrlOf(widget.images[index]);
        return InteractiveViewer(
          minScale: 0.5,
          maxScale: 5,
          child: Center(
            child: url == null
                ? const Icon(Icons.broken_image, color: Colors.white, size: 64)
                : FutureBuilder<Uint8List>(
                    future: _load(index),
                    builder: (_, snapshot) => snapshot.hasError
                        ? Column(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.broken_image, color: Colors.white, size: 64),
                            const SizedBox(height: 12),
                            const Text('图片加载失败', style: TextStyle(color: Colors.white)),
                            const SizedBox(height: 8),
                            FilledButton.icon(onPressed: () => _retry(index), icon: const Icon(Icons.refresh), label: const Text('重试')),
                          ])
                        : !snapshot.hasData
                            ? const Center(child: CircularProgressIndicator())
                            : Image.memory(snapshot.data!, fit: BoxFit.contain)),
          ),
        );
      },
    ),
  );
}
