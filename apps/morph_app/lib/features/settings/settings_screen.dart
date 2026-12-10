import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morph_core/morph_core.dart';
import '../../core/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _accentPalette = <({String label, int hex})>[
    (label: 'Indigo', hex: 0xFF6366F1),
    (label: 'Blue', hex: 0xFF3B82F6),
    (label: 'Emerald', hex: 0xFF10B981),
    (label: 'Violet', hex: 0xFF8B5CF6),
    (label: 'Rose', hex: 0xFFEC4899),
    (label: 'Amber', hex: 0xFFF59E0B),
    (label: 'Cyan', hex: 0xFF06B6D4),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeConfigProvider);
    final flags = ref.watch(featureFlagsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme Studio & Settings'),
        actions: [
          IconButton(
            tooltip: 'Export theme JSON',
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: () {
              final jsonStr = const JsonEncoder.withIndent('  ').convert({
                'mode': theme.mode.name,
                'accentColorHex': '0x${theme.accentColorHex.toRadixString(16)}',
                'borderRadius': theme.borderRadius,
                'reduceMotion': theme.reduceMotion,
              });
              Clipboard.setData(ClipboardData(text: jsonStr));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Theme JSON copied to clipboard')),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme Mode',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<MorphThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: MorphThemeMode.system,
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: MorphThemeMode.light,
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: MorphThemeMode.dark,
                        label: Text('Dark'),
                      ),
                      ButtonSegment(
                        value: MorphThemeMode.amoled,
                        label: Text('AMOLED'),
                      ),
                    ],
                    selected: {theme.mode},
                    onSelectionChanged: (selection) {
                      ref.read(themeConfigProvider.notifier).update(
                            theme.copyWith(mode: selection.first),
                          );
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Accent Colour',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _accentPalette.map((item) {
                      final selected = theme.accentColorHex == item.hex;
                      return ChoiceChip(
                        avatar: CircleAvatar(
                          backgroundColor: Color(item.hex),
                          radius: 10,
                        ),
                        label: Text(item.label),
                        selected: selected,
                        onSelected: (_) {
                          ref.read(themeConfigProvider.notifier).update(
                                theme.copyWith(accentColorHex: item.hex),
                              );
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Card Corner Radius (${theme.borderRadius.round()} px)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Slider(
                    value: theme.borderRadius,
                    min: 4,
                    max: 28,
                    divisions: 12,
                    onChanged: (value) {
                      ref.read(themeConfigProvider.notifier).update(
                            theme.copyWith(borderRadius: value),
                          );
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Reduced Motion'),
                    subtitle: const Text('Minimise UI transitions'),
                    value: theme.reduceMotion,
                    onChanged: (value) {
                      ref.read(themeConfigProvider.notifier).update(
                            theme.copyWith(reduceMotion: value),
                          );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.lock_outline_rounded),
                  title: Text('Offline-First & Local Privacy'),
                  subtitle: Text(
                    'All profiles, themes, notes, and tasks are stored locally. '
                    'No cloud account or paid API is required.',
                  ),
                ),
                SwitchListTile(
                  title: const Text('Optional Cloud Sync'),
                  subtitle: const Text('Disabled (offline-first mode)'),
                  value: flags.enableCloudSync,
                  onChanged: null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
