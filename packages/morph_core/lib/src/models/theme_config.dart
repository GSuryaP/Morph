enum MorphThemeMode { system, light, dark, amoled }

enum DashboardDensity { compact, comfortable, spacious }

class ThemeConfig {
  const ThemeConfig({
    this.id = 'default',
    this.name = 'Morph Adaptive',
    this.mode = MorphThemeMode.dark,
    this.accentColorHex = 0xFF6750A4,
    this.borderRadius = 16.0,
    this.cardOpacity = 0.92,
    this.useGlassmorphism = false,
    this.reduceMotion = false,
    this.fontScale = 1.0,
    this.density = DashboardDensity.comfortable,
  });

  final String id;
  final String name;
  final MorphThemeMode mode;
  final int accentColorHex;
  final double borderRadius;
  final double cardOpacity;
  final bool useGlassmorphism;
  final bool reduceMotion;
  final double fontScale;
  final DashboardDensity density;

  ThemeConfig copyWith({
    String? name,
    MorphThemeMode? mode,
    int? accentColorHex,
    double? borderRadius,
    double? cardOpacity,
    bool? useGlassmorphism,
    bool? reduceMotion,
    double? fontScale,
    DashboardDensity? density,
  }) {
    return ThemeConfig(
      id: id,
      name: name ?? this.name,
      mode: mode ?? this.mode,
      accentColorHex: accentColorHex ?? this.accentColorHex,
      borderRadius: borderRadius ?? this.borderRadius,
      cardOpacity: cardOpacity ?? this.cardOpacity,
      useGlassmorphism: useGlassmorphism ?? this.useGlassmorphism,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      fontScale: fontScale ?? this.fontScale,
      density: density ?? this.density,
    );
  }
}

