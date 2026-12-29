import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:asmrapp/data/services/api_service.dart';

class TextViewerScreen extends StatefulWidget {
  final String url;
  final String title;
  const TextViewerScreen({super.key, required this.url, required this.title});
  @override
  State<TextViewerScreen> createState() => _TextViewerScreenState();
}
class _TextViewerScreenState extends State<TextViewerScreen> {
  double _fontSize = 15;
  late Future<String> _content;
  @override
  void initState() { super.initState(); _content = GetIt.I<ApiService>().getTextContent(widget.url); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title), actions: [
      IconButton(icon: const Icon(Icons.text_decrease), onPressed: () => setState(() => _fontSize = (_fontSize - 1).clamp(10, 28))),
      IconButton(icon: const Icon(Icons.text_increase), onPressed: () => setState(() => _fontSize = (_fontSize + 1).clamp(10, 28))),
    ]),
    body: FutureBuilder<String>(future: _content, builder: (_, snapshot) {
      if (snapshot.hasError) return Center(child: Text('文本加载失败\n${snapshot.error}', textAlign: TextAlign.center));
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      return SelectionArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20),
        child: Text(snapshot.data!, style: TextStyle(fontSize: _fontSize, height: 1.6))));
    }),
  );
}

