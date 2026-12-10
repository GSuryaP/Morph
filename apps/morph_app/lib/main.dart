import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morph_design_system/morph_design_system.dart';
import 'app/router.dart';
import 'core/providers.dart';

void main() {
  runApp(const ProviderScope(child: MorphApp()));
}

class MorphApp extends ConsumerWidget {
  const MorphApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeConfig = ref.watch(themeConfigProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Morph',
      debugShowCheckedModeBanner: false,
      theme: MorphThemeBuilder.build(
        themeConfig,
        platformBrightness: Brightness.light,
      ),
      darkTheme: MorphThemeBuilder.build(
        themeConfig,
        platformBrightness: Brightness.dark,
      ),
      themeMode: switch (themeConfig.mode.name) {
        'light' => ThemeMode.light,
        'dark' || 'amoled' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      routerConfig: router,
    );
  }
}

