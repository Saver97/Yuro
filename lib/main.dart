import 'package:flutter/material.dart';
import 'package:asmrapp/common/constants/strings.dart';
import 'package:asmrapp/presentation/viewmodels/auth_viewmodel.dart';
import 'core/di/service_locator.dart';
import 'package:provider/provider.dart';
import 'screens/main_screen.dart';
import 'package:asmrapp/core/theme/app_theme.dart';
import 'package:asmrapp/core/theme/theme_controller.dart';
import 'screens/search_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化服务定位器
  await setupServiceLocator();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => getIt<AuthViewModel>(),
        ),
        ChangeNotifierProvider(
          create: (_) => getIt<ThemeController>(),
        ),
      ],
      child: Consumer<ThemeController>(
        builder: (context, themeController, child) {
          return MaterialApp(
            title: Strings.appName,
            theme: AppTheme.light(preset: themeController.themePreset),
            darkTheme: AppTheme.dark(preset: themeController.themePreset, pureBlackDark: themeController.pureBlackDark),
            themeMode: themeController.themeMode,
            home: const MainScreen(),
            routes: {
              // '/player': (context) => const PlayerScreen(),
              '/search': (context) {
                final args = ModalRoute.of(context)?.settings.arguments;
                if (args is Map) {
                  return SearchScreen(
                    initialKeyword: args['initialKeyword'] as String?,
                    initialTags: ((args['initialTags'] as List?) ?? const []).whereType<String>().toList(),
                  );
                }
                return SearchScreen(initialKeyword: args as String?);
              },
            },
          );
        },
      ),
    );
  }
}
