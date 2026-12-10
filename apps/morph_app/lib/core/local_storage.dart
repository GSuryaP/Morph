import 'dart:convert';
import 'package:morph_core/morph_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TaskItem {
  const TaskItem({required this.id, required this.title, this.done = false});

  final String id;
  final String title;
  final bool done;

  TaskItem copyWith({String? title, bool? done}) =>
      TaskItem(id: id, title: title ?? this.title, done: done ?? this.done);

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};

  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
        id: json['id'] as String,
        title: json['title'] as String,
        done: (json['done'] as bool?) ?? false,
      );
}

class LocalStorage {
  static const _themeKey = 'morph_theme_v1';
  static const _activeProfileKey = 'morph_active_profile_v1';
  static const _customProfilesKey = 'morph_custom_profiles_v1';
  static const _widgetsKey = 'morph_dashboard_widgets_v1';
  static const _noteKey = 'morph_quick_note_v1';
  static const _tasksKey = 'morph_tasks_v1';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<ThemeConfig> loadTheme() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_themeKey);
    if (raw == null) return const ThemeConfig();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final modeName = (map['mode'] as String?) ?? 'dark';
      return ThemeConfig(
        mode: MorphThemeMode.values.firstWhere(
          (m) => m.name == modeName,
          orElse: () => MorphThemeMode.dark,
        ),
        accentColorHex: (map['accentColorHex'] as int?) ?? 0xFF6750A4,
        borderRadius: ((map['borderRadius'] as num?) ?? 16.0).toDouble(),
        cardOpacity: ((map['cardOpacity'] as num?) ?? 0.92).toDouble(),
        reduceMotion: (map['reduceMotion'] as bool?) ?? false,
      );
    } catch (_) {
      return const ThemeConfig();
    }
  }

  Future<void> saveTheme(ThemeConfig theme) async {
    final prefs = await _prefs;
    await prefs.setString(
      _themeKey,
      jsonEncode({
        'mode': theme.mode.name,
        'accentColorHex': theme.accentColorHex,
        'borderRadius': theme.borderRadius,
        'cardOpacity': theme.cardOpacity,
        'reduceMotion': theme.reduceMotion,
      }),
    );
  }

  Future<String?> loadActiveProfileId() async {
    final prefs = await _prefs;
    return prefs.getString(_activeProfileKey);
  }

  Future<void> saveActiveProfileId(String id) async {
    final prefs = await _prefs;
    await prefs.setString(_activeProfileKey, id);
  }

  Future<List<MorphProfile>> loadCustomProfiles() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_customProfilesKey);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) {
        final m = e as Map<String, dynamic>;
        return MorphProfile(
          id: m['id'] as String,
          name: m['name'] as String,
          description: m['description'] as String,
          iconName: (m['iconName'] as String?) ?? 'tune',
          accentColorHex: (m['accentColorHex'] as int?) ?? 0xFF3B82F6,
          visibleWidgets: ((m['visibleWidgets'] as List?) ?? const [])
              .cast<String>(),
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveCustomProfiles(List<MorphProfile> profiles) async {
    final prefs = await _prefs;
    await prefs.setString(
      _customProfilesKey,
      jsonEncode(
        profiles
            .map((p) => {
                  'id': p.id,
                  'name': p.name,
                  'description': p.description,
                  'iconName': p.iconName,
                  'accentColorHex': p.accentColorHex,
                  'visibleWidgets': p.visibleWidgets,
                })
            .toList(),
      ),
    );
  }

  Future<List<String>?> loadDashboardWidgets() async {
    final prefs = await _prefs;
    return prefs.getStringList(_widgetsKey);
  }

  Future<void> saveDashboardWidgets(List<String> widgetIds) async {
    final prefs = await _prefs;
    await prefs.setStringList(_widgetsKey, widgetIds);
  }

  Future<String> loadQuickNote() async {
    final prefs = await _prefs;
    return prefs.getString(_noteKey) ?? '';
  }

  Future<void> saveQuickNote(String text) async {
    final prefs = await _prefs;
    await prefs.setString(_noteKey, text);
  }

  Future<List<TaskItem>> loadTasks() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_tasksKey);
    if (raw == null) {
      return const [
        TaskItem(id: 't1', title: 'Test Android CDM pairing'),
        TaskItem(id: 't2', title: 'Sync GNOME dark mode via Linux Agent'),
      ];
    }
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveTasks(List<TaskItem> tasks) async {
    final prefs = await _prefs;
    await prefs.setString(
      _tasksKey,
      jsonEncode(tasks.map((t) => t.toJson()).toList()),
    );
  }
}

