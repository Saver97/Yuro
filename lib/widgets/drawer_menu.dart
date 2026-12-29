import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:asmrapp/common/constants/strings.dart';
import 'package:asmrapp/presentation/viewmodels/auth_viewmodel.dart';
import 'package:asmrapp/presentation/widgets/auth/login_dialog.dart';
import 'package:asmrapp/screens/favorites_screen.dart';
import 'package:asmrapp/screens/settings/cache_manager_screen.dart';
import 'package:asmrapp/screens/settings/settings_screen.dart';
import 'package:asmrapp/core/theme/theme_controller.dart';
import 'package:asmrapp/core/platform/wakelock_controller.dart';
import 'package:get_it/get_it.dart';

class DrawerMenu extends StatelessWidget {
  const DrawerMenu({super.key});

  void _showLoginDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const LoginDialog(),
    );
  }

  Future<void> _confirmLogout(BuildContext context, AuthViewModel authVM) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('退出登录'),
        content: const Text('确定要退出登录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('退出'),
          ),
        ],
      ),
    );
    if (shouldLogout == true && context.mounted) {
      await authVM.logout();
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: ListTileTheme(
        style: ListTileStyle.drawer,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Theme(
              data: Theme.of(context).copyWith(
                dividerTheme: const DividerThemeData(color: Colors.transparent),
              ),
              child: const DrawerHeader(
                decoration: BoxDecoration(
                  color: Colors.deepPurple,
                ),
                child: Text(
                  Strings.appName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                  ),
                ),
              ),
            ),
            Consumer<AuthViewModel>(
              builder: (context, authVM, _) {
                return ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(
                    authVM.isLoggedIn ? authVM.username ?? '' : '登录',
                  ),
                  subtitle: authVM.isLoggedIn ? const Text('已登录') : null,
                  trailing: authVM.isLoggedIn
                      ? const Icon(Icons.logout)
                      : const Icon(Icons.login),
                  onTap: () {
                    if (authVM.isLoggedIn) {
                      _confirmLogout(context, authVM);
                    } else {
                      Navigator.pop(context);
                      _showLoginDialog(context);
                    }
                  },
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text(Strings.favorites),
              onTap: () {
                Navigator.pop(context);
                // 检查用户是否已登录
                final authVM = context.read<AuthViewModel>();
                if (!authVM.isLoggedIn) {
                  // 如果未登录，显示登录对话框
                  _showLoginDialog(context);
                  return;
                }
                // 导航到收藏页面
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FavoritesScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text(Strings.settings),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.storage),
              title: const Text('缓存管理'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CacheManagerScreen(),
                  ),
                );
              },
            ),
              Divider(
                color: Theme.of(context).colorScheme.surfaceVariant,
                height: 1,
              ),
            Consumer<ThemeController>(
              builder: (context, themeController, _) {
                return ListTile(
                  leading: Icon(_getThemeIcon(themeController.themeMode)),
                  title: Text(_getThemeText(themeController.themeMode)),
                  subtitle: Text('配色：${themeController.seedName}'),
                  onTap: () => _showThemeOptions(context, themeController),
                );
              },
            ),
            ListenableBuilder(
              listenable: GetIt.I<WakeLockController>(),
              builder: (context, _) {
                final controller = GetIt.I<WakeLockController>();
                return SwitchListTile(
                  title: const Text('屏幕常亮'),
                  value: controller.enabled,
                  onChanged: (_) => controller.toggle(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData _getThemeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return Icons.brightness_auto;
      case ThemeMode.light:
        return Icons.brightness_high;
      case ThemeMode.dark:
        return Icons.brightness_2;
    }
  }

  String _getThemeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return '跟随系统主题';
      case ThemeMode.light:
        return '浅色模式';
      case ThemeMode.dark:
        return '深色模式';
    }
  }

  void _showThemeOptions(BuildContext context, ThemeController controller) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(child: ListView(shrinkWrap: true, children: [
        const ListTile(title: Text('主题与配色'), subtitle: Text('选择 Material 3 颜色种子')),
        for (var i = 0; i < ThemeController.seedColors.length; i++)
          ListTile(
            leading: CircleAvatar(backgroundColor: ThemeController.seedColors[i]),
            title: Text(ThemeController.seedNames[i]),
            trailing: i == controller.seedIndex ? const Icon(Icons.check) : null,
            onTap: () { controller.setThemeSeed(i); Navigator.pop(sheetContext); },
          ),
        ListTile(leading: const Icon(Icons.brightness_auto), title: const Text('切换明暗模式'), onTap: () { controller.toggleThemeMode(); Navigator.pop(sheetContext); }),
      ])),
    );
  }
}
