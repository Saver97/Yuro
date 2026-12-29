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
    final colorScheme = Theme.of(context).colorScheme;
    return Drawer(
      backgroundColor: colorScheme.surface,
      child: ListTileTheme(
        style: ListTileStyle.drawer,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colorScheme.primaryContainer, colorScheme.surface],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  Strings.appName,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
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
                final authVM = context.read<AuthViewModel>();
                if (!authVM.isLoggedIn) {
                  _showLoginDialog(context);
                  return;
                }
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
              color: colorScheme.outlineVariant.withOpacity(0.6),
              height: 1,
            ),
            Consumer<ThemeController>(
              builder: (context, themeController, _) {
                return ListTile(
                  leading: Icon(_getThemeIcon(themeController.themeMode)),
                  title: Text(_getThemeText(themeController.themeMode)),
                  subtitle: Text('配色：${themeController.presetName}'),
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
      showDragHandle: true,
      builder: (sheetContext) => Consumer<ThemeController>(
        builder: (context, theme, _) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(
                title: Text('主题与配色'),
                subtitle: Text('选择护眼主题与显示模式'),
              ),
              for (var i = 0; i < ThemeController.presets.length; i++)
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: ThemeController.seedColors[i],
                    child: i == theme.presetIndex
                        ? Icon(
                            Icons.check,
                            color: ThemeController.seedColors[i]
                                        .computeLuminance() >
                                    0.45
                                ? Colors.black87
                                : Colors.white,
                          )
                        : null,
                  ),
                  title: Text(ThemeController.presetNames[i]),
                  trailing: i == theme.presetIndex
                      ? const Icon(Icons.check_circle_outline)
                      : null,
                  onTap: () => theme.setThemePresetIndex(i),
                ),
              const Divider(height: 1),
              for (final mode in ThemeMode.values)
                RadioListTile<ThemeMode>(
                  title: Text(_getThemeText(mode)),
                  value: mode,
                  groupValue: theme.themeMode,
                  onChanged: (value) {
                    if (value != null) theme.setThemeMode(value);
                  },
                ),
              SwitchListTile.adaptive(
                title: const Text('纯黑 OLED'),
                subtitle: const Text('深色模式下使用纯黑背景'),
                value: theme.pureBlackDark,
                onChanged: theme.setPureBlackDark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
