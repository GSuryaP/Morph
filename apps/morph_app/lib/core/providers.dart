import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morph_core/morph_core.dart';
import 'package:morph_platform/morph_platform.dart';
import 'local_storage.dart';

final localStorageProvider = Provider<LocalStorage>((ref) => LocalStorage());

final featureFlagsProvider = Provider<FeatureFlags>(
  (ref) => const FeatureFlags(),
);

class ThemeConfigNotifier extends StateNotifier<ThemeConfig> {
  ThemeConfigNotifier(this._storage) : super(const ThemeConfig()) {
    _init();
  }

  final LocalStorage _storage;

  Future<void> _init() async {
    state = await _storage.loadTheme();
  }

  Future<void> update(ThemeConfig next) async {
    state = next;
    await _storage.saveTheme(next);
  }
}

final themeConfigProvider =
    StateNotifierProvider<ThemeConfigNotifier, ThemeConfig>(
  (ref) => ThemeConfigNotifier(ref.watch(localStorageProvider)),
);

class ProfilesNotifier extends StateNotifier<List<MorphProfile>> {
  ProfilesNotifier(this._storage) : super(defaultMorphProfiles) {
    _init();
  }

  final LocalStorage _storage;

  Future<void> _init() async {
    final custom = await _storage.loadCustomProfiles();
    if (custom.isNotEmpty) {
      state = [...defaultMorphProfiles, ...custom];
    }
  }

  Future<void> addProfile(MorphProfile profile) async {
    state = [...state, profile];
    await _storage.saveCustomProfiles(
      state.where((p) => !p.isSystemDefault).toList(),
    );
  }

  Future<void> deleteCustomProfile(String id) async {
    state = state.where((p) => p.id != id || p.isSystemDefault).toList();
    await _storage.saveCustomProfiles(
      state.where((p) => !p.isSystemDefault).toList(),
    );
  }
}

final profilesProvider =
    StateNotifierProvider<ProfilesNotifier, List<MorphProfile>>(
  (ref) => ProfilesNotifier(ref.watch(localStorageProvider)),
);

class ActiveProfileNotifier extends StateNotifier<MorphProfile> {
  ActiveProfileNotifier(this._storage, this._ref)
      : super(defaultMorphProfiles.first) {
    _init();
  }

  final LocalStorage _storage;
  final Ref _ref;

  Future<void> _init() async {
    final id = await _storage.loadActiveProfileId();
    if (id != null) {
      final all = _ref.read(profilesProvider);
      final found = all.where((p) => p.id == id);
      if (found.isNotEmpty) state = found.first;
    }
  }

  Future<void> activate(MorphProfile profile) async {
    state = profile;
    await _storage.saveActiveProfileId(profile.id);
    final currentTheme = _ref.read(themeConfigProvider);
    await _ref.read(themeConfigProvider.notifier).update(
          currentTheme.copyWith(accentColorHex: profile.accentColorHex),
        );
    if (profile.visibleWidgets.isNotEmpty) {
      await _ref
          .read(dashboardWidgetsProvider.notifier)
          .setWidgets(profile.visibleWidgets);
    }
  }
}

final activeProfileProvider =
    StateNotifierProvider<ActiveProfileNotifier, MorphProfile>(
  (ref) => ActiveProfileNotifier(ref.watch(localStorageProvider), ref),
);

const List<String> allDashboardWidgetIds = <String>[
  'clock',
  'focus_timer',
  'tasks',
  'notes',
  'weather',
  'devices',
];

class DashboardWidgetsNotifier extends StateNotifier<List<String>> {
  DashboardWidgetsNotifier(this._storage)
      : super(const ['clock', 'focus_timer', 'tasks', 'notes', 'weather', 'devices']) {
    _init();
  }

  final LocalStorage _storage;

  Future<void> _init() async {
    final saved = await _storage.loadDashboardWidgets();
    if (saved != null && saved.isNotEmpty) {
      state = saved;
    }
  }

  Future<void> setWidgets(List<String> ids) async {
    state = ids;
    await _storage.saveDashboardWidgets(ids);
  }

  Future<void> toggleWidget(String id) async {
    if (state.contains(id)) {
      await setWidgets(state.where((w) => w != id).toList());
    } else {
      await setWidgets([...state, id]);
    }
  }
}

final dashboardWidgetsProvider =
    StateNotifierProvider<DashboardWidgetsNotifier, List<String>>(
  (ref) => DashboardWidgetsNotifier(ref.watch(localStorageProvider)),
);

final platformAdapterProvider = Provider<CompanionPlatformAdapter>(
  (ref) => MethodChannelCdmAdapter(),
);

final platformCapabilitiesProvider = FutureProvider<PlatformCapabilities>(
  (ref) => ref.watch(platformAdapterProvider).getCapabilities(),
);
