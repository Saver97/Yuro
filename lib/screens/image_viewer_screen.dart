import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/files/child.dart';
import 'package:asmrapp/utils/media_file_type.dart';
import 'package:asmrapp/data/services/api_service.dart';
import 'package:get_it/get_it.dart';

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
  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = PageController(initialPage: _index);
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      title: Text('${_index + 1} / ${widget.images.length}'),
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
                : FutureBuilder(
                    future: GetIt.I<ApiService>().getMediaBytes(url),
                    builder: (_, snapshot) => snapshot.hasError
                        ? const Icon(Icons.broken_image, color: Colors.white, size: 64)
                        : !snapshot.hasData
                            ? const Center(child: CircularProgressIndicator())
                            : Image.memory(snapshot.data!, fit: BoxFit.contain)),
          ),
        );
      },
    ),
  );
}

