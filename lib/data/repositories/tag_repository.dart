import 'dart:convert';
import 'package:asmrapp/data/models/tags/tag_item.dart';
import 'package:asmrapp/data/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TagRepository {
  final ApiService api;
  final SharedPreferences prefs;
  List<TagItem>? _memory;
  TagRepository(this.api, this.prefs);
  Future<List<TagItem>> getTags({bool forceRefresh = false}) async {
    if (!forceRefresh && _memory != null) return _memory!;
    final cachedAt = prefs.getInt('tags.cached_at') ?? 0;
    final cached = prefs.getString('tags.cache');
    if (!forceRefresh && cached != null && DateTime.now().millisecondsSinceEpoch - cachedAt < const Duration(hours: 24).inMilliseconds) {
      _memory = (jsonDecode(cached) as List).map((e) => TagItem.fromJson(Map<String, dynamic>.from(e))).toList();
      return _memory!;
    }
    final values = (await api.getAllTags()).map(TagItem.fromJson).where((tag) => tag.name.isNotEmpty).toList()
      ..sort((a, b) => b.count.compareTo(a.count));
    _memory = values;
    await prefs.setString('tags.cache', jsonEncode(values.map((tag) => {'id': tag.id, 'name': tag.name, 'count': tag.count, 'i18n': tag.i18n}).toList()));
    await prefs.setInt('tags.cached_at', DateTime.now().millisecondsSinceEpoch);
    return values;
  }
}

