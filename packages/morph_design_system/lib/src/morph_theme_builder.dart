import 'package:flutter/material.dart';
import 'package:morph_core/morph_core.dart';

class MorphThemeBuilder {
  const MorphThemeBuilder._();

  static ThemeData build(ThemeConfig config, {Brightness? platformBrightness}) {
    final brightness = switch (config.mode) {
      MorphThemeMode.light => Brightness.light,
      MorphThemeMode.dark || MorphThemeMode.amoled => Brightness.dark,
      MorphThemeMode.system => platformBrightness ?? Brightness.dark,
    };

    final seedColor = Color(config.accentColorHex);
    var colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    if (config.mode == MorphThemeMode.amoled) {
      colorScheme = colorScheme.copyWith(
        surface: Colors.black,
        surfaceContainerLowest: Colors.black,
        surfaceContainerLow: const Color(0xFF0A0A0A),
        surfaceContainer: const Color(0xFF121212),
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor:
          config.mode == MorphThemeMode.amoled ? Colors.black : null,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(config.borderRadius),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }
}

