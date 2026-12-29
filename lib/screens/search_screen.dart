import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asmrapp/presentation/viewmodels/search_viewmodel.dart';
import 'package:asmrapp/widgets/work_grid_view.dart';
import 'package:asmrapp/presentation/layouts/work_layout_strategy.dart';
import 'package:asmrapp/widgets/pagination_controls.dart';
import 'package:asmrapp/widgets/search/tag_selector_sheet.dart';

class SearchScreen extends StatelessWidget {
  final String? initialKeyword;
  final List<String> initialTags;
  const SearchScreen({super.key, this.initialKeyword, this.initialTags = const []});
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(create: (_) => SearchViewModel(), child: SearchScreenContent(initialKeyword: initialKeyword, initialTags: initialTags));
}
class SearchScreenContent extends StatefulWidget {
  final String? initialKeyword;
  final List<String> initialTags;
  const SearchScreenContent({super.key, this.initialKeyword, this.initialTags = const []});
  @override
  State<SearchScreenContent> createState() => _SearchScreenContentState();
}
class _SearchScreenContentState extends State<SearchScreenContent> {
  late final TextEditingController _controller;
  final _scrollController = ScrollController();
  final _layoutStrategy = const WorkLayoutStrategy();
  @override
  void initState() { super.initState(); _controller = TextEditingController(text: widget.initialKeyword); WidgetsBinding.instance.addPostFrameCallback((_) { final vm = context.read<SearchViewModel>(); vm.initialize(keyword: widget.initialKeyword, tags: widget.initialTags); vm.loadTags(); }); }
  @override
  void dispose() { _controller.dispose(); _scrollController.dispose(); super.dispose(); }
  void _search() => context.read<SearchViewModel>().search(_controller.text);
  Future<void> _selectTags() async {
    final vm = context.read<SearchViewModel>();
    final result = await showModalBottomSheet<Map<String, List<String>>>(context: context, isScrollControlled: true, builder: (_) => TagSelectorSheet(tags: vm.tags, included: vm.includedTags.toSet(), excluded: vm.excludedTags.toSet()));
    if (!mounted || result == null) return;
    vm.clear();
    for (final tag in result['included'] ?? const <String>[]) vm.setTag(tag);
    for (final tag in result['excluded'] ?? const <String>[]) vm.setTag(tag, excluded: true);
    vm.search(_controller.text);
  }
  @override
  Widget build(BuildContext context) => Scaffold(body: Column(children: [
    Container(padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 8, left: 16, right: 16, bottom: 8), child: Column(children: [
      TextField(controller: _controller, textInputAction: TextInputAction.search, onSubmitted: (_) => _search(), decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: '搜索作品或标签', filled: true, fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(.55), border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none), suffixIcon: IconButton(icon: const Icon(Icons.clear), onPressed: () { _controller.clear(); context.read<SearchViewModel>().clear(); }))),
      const SizedBox(height: 8),
      Consumer<SearchViewModel>(builder: (_, vm, __) => Wrap(spacing: 8, runSpacing: 8, children: [
        FilterChip(label: const Text('字幕'), selected: vm.hasSubtitle, onSelected: (_) => vm.toggleSubtitle()),
        ActionChip(label: Text('标签 (${vm.includedTags.length + vm.excludedTags.length})'), avatar: const Icon(Icons.tune, size: 18), onPressed: _selectTags),
        PopupMenuButton<(String, String)>(child: const Chip(label: Text('排序')), itemBuilder: (_) => const [PopupMenuItem(value: ('create_date', 'desc'), child: Text('最新收录')), PopupMenuItem(value: ('release', 'desc'), child: Text('发售日期')), PopupMenuItem(value: ('dl_count', 'desc'), child: Text('销量'))], onSelected: (value) => vm.setOrder(value.$1, value.$2)),
        ...vm.includedTags.map((tag) => InputChip(label: Text('+ $tag'), onDeleted: () => vm.clearTag(tag))),
        ...vm.excludedTags.map((tag) => InputChip(label: Text('- $tag'), backgroundColor: Theme.of(context).colorScheme.errorContainer, onDeleted: () => vm.clearTag(tag, excluded: true))),
      ])),
    ])),
    Expanded(child: Consumer<SearchViewModel>(builder: (_, vm, __) {
      final empty = vm.works.isEmpty ? Center(child: Text(vm.query.isEmpty ? '选择热门标签或输入关键词开始搜索' : '没有找到相关结果')) : null;
      return WorkGridView(works: vm.works, isLoading: vm.isLoading, error: vm.error, onRetry: _search, customEmptyWidget: empty, layoutStrategy: _layoutStrategy, scrollController: _scrollController, bottomWidget: vm.works.isNotEmpty ? PaginationControls(currentPage: vm.currentPage, totalPages: vm.totalPages, isLoading: vm.isLoading, onPageChanged: vm.loadPage) : null);
    }))
  ]));
}
