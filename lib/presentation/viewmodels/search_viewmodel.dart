import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:asmrapp/data/models/works/work.dart';
import 'package:asmrapp/data/models/works/pagination.dart';
import 'package:asmrapp/data/models/tags/tag_item.dart';
import 'package:asmrapp/data/repositories/tag_repository.dart';
import 'package:asmrapp/data/services/api_service.dart';
import 'package:asmrapp/utils/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchViewModel extends ChangeNotifier {
  final _apiService = GetIt.I<ApiService>();
  final _tagRepository = GetIt.I<TagRepository>();
  List<Work> _works = [];
  List<Work> get works => _works;
  String _keyword = '';
  String get keyword => _keyword;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String? _error;
  String? get error => _error;
  Pagination? _pagination;
  int get totalPages => _pagination?.totalCount != null && _pagination?.pageSize != null ? (_pagination!.totalCount! / _pagination!.pageSize!).ceil() : 1;
  int _currentPage = 1;
  int get currentPage => _currentPage;
  bool _hasSubtitle = false;
  bool get hasSubtitle => _hasSubtitle;
  String _order = 'create_date';
  String get order => _order;
  String _sort = 'desc';
  String get sort => _sort;
  final List<String> _includedTags = [];
  final List<String> _excludedTags = [];
  List<String> get includedTags => List.unmodifiable(_includedTags);
  List<String> get excludedTags => List.unmodifiable(_excludedTags);
  List<String> _history = [];
  List<String> get history => List.unmodifiable(_history);
  List<TagItem> _tags = [];
  List<TagItem> get tags => List.unmodifiable(_tags);
  final _prefs = GetIt.I<SharedPreferences>();
  int _searchRequestId = 0;

  /// Builds the API query in one place so include/exclude combinations remain
  /// stable when tags are applied as a batch.
  static String buildSearchQuery(
    String keyword,
    Iterable<String> included,
    Iterable<String> excluded,
  ) => [
    keyword.trim(),
    ...included.map((tag) => '\$tag:$tag\$'),
    ...excluded.map((tag) => '\$-tag:$tag\$'),
  ].where((part) => part.isNotEmpty).join(' ');

  Future<void> loadTags() async {
    try {
      _history = _prefs.getStringList('search.history') ?? [];
      _tags = await _tagRepository.getTags();
      notifyListeners();
    } catch (e) { AppLogger.error('load tags failed', e); }
  }
  Future<void> clearHistory() async {
    _history = [];
    await _prefs.remove('search.history');
    notifyListeners();
  }
  void initialize({String? keyword, List<String> tags = const []}) {
    _keyword = keyword ?? '';
    _includedTags
      ..clear()
      ..addAll(tags);
    if (_keyword.isNotEmpty || _includedTags.isNotEmpty) search(query);
  }
  String get query => buildSearchQuery(_keyword, _includedTags, _excludedTags);
  void toggleSubtitle() { _hasSubtitle = !_hasSubtitle; notifyListeners(); if (query.isNotEmpty) search(query); }
  void setOrder(String order, String sort) { _order = order; _sort = sort; notifyListeners(); if (query.isNotEmpty) search(query); }
  void setTag(String tag, {bool excluded = false}) {
    final target = excluded ? _excludedTags : _includedTags;
    final other = excluded ? _includedTags : _excludedTags;
    other.remove(tag);
    if (target.contains(tag)) { target.remove(tag); } else { target.add(tag); }
    notifyListeners();
    if (query.isNotEmpty) search(query);
  }
  void setTags({required String keyword, required Iterable<String> included, required Iterable<String> excluded}) {
    _keyword = keyword.trim();
    _includedTags
      ..clear()
      ..addAll(included);
    _excludedTags
      ..clear()
      ..addAll(excluded.where((tag) => !_includedTags.contains(tag)));
    notifyListeners();
    if (query.isNotEmpty) search(query);
  }
  void clearTag(String tag, {bool excluded = false}) { (excluded ? _excludedTags : _includedTags).remove(tag); notifyListeners(); if (query.isNotEmpty) search(query); }
  Future<void> search(String value, {int page = 1}) async {
    final requestId = ++_searchRequestId;
    final next = value.trim();
    if (next.isNotEmpty && next != query && !_includedTags.any((tag) => next == '\$tag:$tag\$')) _keyword = next;
    final request = query;
    if (request.isEmpty) {
      _works = [];
      _pagination = null;
      _isLoading = false;
      notifyListeners();
      return;
    }
    _isLoading = true; _error = null; notifyListeners();
    try {
      final response = await _apiService.searchWorks(keyword: request, page: page, order: _order, sort: _sort, hasSubtitle: _hasSubtitle);
      if (requestId != _searchRequestId) return;
      _works = response.works; _pagination = response.pagination; _currentPage = page;
      _history = [request, ..._history.where((item) => item != request)].take(15).toList();
      await _prefs.setStringList('search.history', _history);
    } catch (e) {
      if (requestId != _searchRequestId) return;
      _error = e.toString();
      AppLogger.error('search failed', e);
    } finally {
      if (requestId == _searchRequestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }
  Future<void> loadPage(int page) async { if (query.isNotEmpty) await search(query, page: page); }
  void clear() { _searchRequestId++; _works = []; _keyword = ''; _includedTags.clear(); _excludedTags.clear(); _error = null; _pagination = null; _currentPage = 1; _isLoading = false; notifyListeners(); }
}
