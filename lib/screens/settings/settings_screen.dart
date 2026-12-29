import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:asmrapp/core/platform/wakelock_controller.dart';
import 'package:asmrapp/core/theme/theme_controller.dart';
import 'package:asmrapp/presentation/viewmodels/auth_viewmodel.dart';
import 'package:asmrapp/presentation/widgets/auth/login_dialog.dart';
import 'package:asmrapp/screens/settings/cache_manager_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _login(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) => const LoginDialog(),
    );
  }

  Future<void> _logout(BuildContext context, AuthViewModel auth) async {
    final confirmed = await showDialog<bool>(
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
    if (confirmed == true) await auth.logout();
  }

  String _themeModeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return '跟随系统';
      case ThemeMode.light:
        return '浅色';
      case ThemeMode.dark:
        return '深色';
    }
  }

  IconData _themeModeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return Icons.brightness_auto_outlined;
      case ThemeMode.light:
        return Icons.light_mode_outlined;
      case ThemeMode.dark:
        return Icons.dark_mode_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final wakeLock = GetIt.I<WakeLockController>();
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        children: [
          _sectionTitle(context, '账号与登录'),
          Consumer<AuthViewModel>(
            builder: (context, auth, _) => ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: Text(auth.isLoggedIn ? (auth.username ?? '已登录') : '未登录'),
              subtitle: Text(auth.isLoggedIn ? '已登录' : '登录后同步收藏与推荐'),
              trailing: auth.isLoggedIn
                  ? IconButton(
                      tooltip: '退出登录',
                      icon: const Icon(Icons.logout),
                      onPressed: () => _logout(context, auth),
                    )
                  : const Icon(Icons.chevron_right),
              onTap: auth.isLoggedIn ? null : () => _login(context),
            ),
          ),
          const Divider(),
          _sectionTitle(context, '外观与主题'),
          Consumer<ThemeController>(
            builder: (context, theme, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: SegmentedButton<ThemeMode>(
                    segments: [
                      for (final mode in ThemeMode.values)
                        ButtonSegment<ThemeMode>(
                          value: mode,
                          icon: Icon(_themeModeIcon(mode), size: 18),
                          label: Text(_themeModeName(mode)),
                        ),
                    ],
                    selected: {theme.themeMode},
                    showSelectedIcon: false,
                    onSelectionChanged: (selection) {
                      if (selection.isNotEmpty) {
                        theme.setThemeMode(selection.first);
                      }
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                  child: Text(
                    '主题色',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                _buildPresetSelector(context, theme),
                SwitchListTile.adaptive(
                  secondary: Icon(
                    Icons.contrast_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: const Text('纯黑 OLED'),
                  subtitle: const Text('深色模式下使用纯黑背景，减少 OLED 功耗'),
                  value: theme.pureBlackDark,
                  onChanged: theme.setPureBlackDark,
                ),
              ],
            ),
          ),
          const Divider(),
          _sectionTitle(context, '播放与存储'),
          ListenableBuilder(
            listenable: wakeLock,
            builder: (context, _) => SwitchListTile(
              title: const Text('屏幕常亮'),
              subtitle: const Text('播放时保持屏幕唤醒'),
              value: wakeLock.enabled,
              onChanged: (_) => wakeLock.toggle(),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.storage_outlined),
            title: const Text('缓存管理'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CacheManagerScreen()),
            ),
          ),
          const Divider(),
          _sectionTitle(context, '关于'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Yuro Mod'),
            subtitle: Text('版本 1.1.11\n包名 one.asmr.yuro.mod'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildPresetSelector(BuildContext context, ThemeController theme) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: ThemeController.presets.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final preset = ThemeController.presets[index];
          final selected = theme.themePreset == preset;
          final color = ThemeController.seedColors[index];
          return InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => theme.setThemePreset(preset),
            child: SizedBox(
              width: 68,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: selected ? 52 : 46,
                    height: selected ? 52 : 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                      border: Border.all(
                        color: selected
                            ? colorScheme.onSurface
                            : colorScheme.outlineVariant,
                        width: selected ? 3 : 1,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: color.withOpacity(0.32),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: selected
                        ? Icon(
                            Icons.check,
                            color: color.computeLuminance() > 0.45
                                ? Colors.black87
                                : Colors.white,
                            size: 24,
                          )
                        : null,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ThemeController.presetNames[index],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
