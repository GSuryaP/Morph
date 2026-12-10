class MorphProfile {
  const MorphProfile({
    required this.id,
    required this.name,
    required this.description,
    required this.iconName,
    required this.accentColorHex,
    this.isSystemDefault = false,
    this.themeId = 'default',
    this.visibleWidgets = const <String>[],
  });

  final String id;
  final String name;
  final String description;
  final String iconName;
  final int accentColorHex;
  final bool isSystemDefault;
  final String themeId;
  final List<String> visibleWidgets;
}

