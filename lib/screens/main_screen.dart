import 'package:asmrapp/screens/contents/playlists_content.dart';
import 'package:flutter/material.dart';
import 'package:asmrapp/widgets/mini_player/mini_player.dart';
import 'package:asmrapp/widgets/drawer_menu.dart';
import 'package:asmrapp/screens/contents/home_content.dart';
import 'package:asmrapp/screens/contents/recommend_content.dart';
import 'package:asmrapp/screens/contents/popular_content.dart';
import 'package:asmrapp/screens/search_screen.dart';
import 'package:provider/provider.dart';
import 'package:asmrapp/presentation/viewmodels/home_viewmodel.dart';
import 'package:asmrapp/presentation/viewmodels/popular_viewmodel.dart';
import 'package:asmrapp/presentation/viewmodels/recommend_viewmodel.dart';
import 'package:asmrapp/presentation/viewmodels/auth_viewmodel.dart';
import 'package:asmrapp/presentation/viewmodels/playlists_viewmodel.dart';

/// MainScreen 鏄簲鐢ㄧ殑涓荤晫闈紝璐熻矗绠＄悊搴曢儴瀵艰埅鏍忓拰瀵瑰簲鐨勫唴瀹归〉闈€?
/// 瀹冮噰鐢ㄤ簡闆嗕腑寮忕殑鐘舵€佺鐞嗘灦鏋勶紝鎵€鏈夊瓙椤甸潰鐨?ViewModel 閮藉湪杩欓噷鍒濆鍖栧拰鎻愪緵銆?
///
/// 鏋舵瀯璇存槑锛?
/// 1. ViewModel 鍒濆鍖栵細鎵€鏈夐〉闈㈢殑 ViewModel 閮藉湪 MainScreen 涓垵濮嬪寲锛岀‘淇濆崟涓€瀹炰緥
/// 2. 鐘舵€佹彁渚涳細閫氳繃 MultiProvider 灏?ViewModel 鎻愪緵缁欐暣涓瓙鏍?
/// 3. 鐢熷懡鍛ㄦ湡绠＄悊锛氳礋璐ｆ墍鏈?ViewModel 鐨勫垱寤哄拰閿€姣?
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final _pageController = PageController(initialPage: 1);
  int _currentIndex = 1;

  // 闆嗕腑绠＄悊鎵€鏈夐〉闈㈢殑 ViewModel
  // 杩欎簺 ViewModel 灏嗛€氳繃 Provider 鎻愪緵缁欏瓙椤甸潰
  late final HomeViewModel _homeViewModel;
  late final PopularViewModel _popularViewModel;
  late final RecommendViewModel _recommendViewModel;
  late final PlaylistsViewModel _playlistsViewModel;

  final _titles = const ['鏀惰棌', '涓婚〉', '涓轰綘鎺ㄨ崘', '鐑棬浣滃搧'];

  // 椤甸潰鍐呭鍒楄〃
  // 娉ㄦ剰锛氳繖浜涢〉闈笉搴旇鍒涘缓鑷繁鐨?ViewModel 瀹炰緥
  // 鑰屾槸搴旇閫氳繃 Provider.of 鎴?context.read 鑾峰彇 MainScreen 鎻愪緵鐨勫疄渚?
  final _pages = const [
    PlaylistsContent(),
    HomeContent(),
    RecommendContent(),
    PopularContent(),
  ];

  @override
  void initState() {
    super.initState();
    // 鍒濆鍖栨墍鏈?ViewModel
    // 娉ㄦ剰鍒濆鍖栭『搴忥紝濡傛灉鏈変緷璧栧叧绯婚渶瑕佸厛鍒濆鍖栦緷璧栭」
    _homeViewModel = HomeViewModel();
    _popularViewModel = PopularViewModel();
    _recommendViewModel = RecommendViewModel(
      Provider.of<AuthViewModel>(context, listen: false),
    );
    _playlistsViewModel = PlaylistsViewModel();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _onTabTapped(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    // 纭繚鎵€鏈?ViewModel 閮借姝ｇ‘閲婃斁
    _pageController.dispose();
    _homeViewModel.dispose();
    _popularViewModel.dispose();
    _recommendViewModel.dispose();
    _playlistsViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // 閫氳繃 MultiProvider 灏嗘墍鏈?ViewModel 鎻愪緵缁欏瓙鏍?
      // 杩欐牱瀛愰〉闈㈠氨鍙互閫氳繃 Provider.of 鎴?context.read 鑾峰彇瀵瑰簲鐨?ViewModel
      providers: [
        ChangeNotifierProvider.value(value: _homeViewModel),
        ChangeNotifierProvider.value(value: _popularViewModel),
        ChangeNotifierProvider.value(value: _recommendViewModel),
        ChangeNotifierProvider.value(value: _playlistsViewModel),
      ],
      child: Builder(
        builder: (context) {
          // 鏍规嵁褰撳墠椤甸潰鑾峰彇瀵瑰簲鐨勬€绘暟
          final totalCount = _currentIndex == 1
              ? context.watch<HomeViewModel>().pagination?.totalCount
              : _currentIndex == 2
                  ? context.watch<RecommendViewModel>().pagination?.totalCount
                  : _currentIndex == 3
                      ? context.watch<PopularViewModel>().pagination?.totalCount
                      : null;

          // 鏋勫缓鏍囬鏂囨湰
          final title = totalCount != null
              ? '${_titles[_currentIndex]} (${totalCount})'
              : _titles[_currentIndex];

          return Scaffold(
            appBar: AppBar(
              title: Text(title),
              actions: [
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () {
                    if (_currentIndex == 1) {
                      context.read<HomeViewModel>().toggleFilterPanel();
                    } else if (_currentIndex == 2) {
                      context.read<RecommendViewModel>().toggleFilterPanel();
                    } else if (_currentIndex == 3) {
                      context.read<PopularViewModel>().toggleFilterPanel();
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SearchScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            drawer: const DrawerMenu(),
            body: PageView(
              controller: _pageController,
              physics: const ClampingScrollPhysics(),
              onPageChanged: _onPageChanged,
              children: _pages,
            ),
            bottomNavigationBar: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const MiniPlayer(),
                NavigationBar(
                  height: 60,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
                  indicatorColor: Theme.of(context).colorScheme.secondaryContainer,
                  elevation: 0,
                  selectedIndex: _currentIndex,
                  onDestinationSelected: _onTabTapped,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.favorite_outline),
                      selectedIcon: Icon(Icons.favorite),
                      label: '鏀惰棌',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: '涓婚〉',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.recommend_outlined),
                      selectedIcon: Icon(Icons.recommend),
                      label: '鎺ㄨ崘',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.trending_up_outlined),
                      selectedIcon: Icon(Icons.trending_up),
                      label: '鐑棬',
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

