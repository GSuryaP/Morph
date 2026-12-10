import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morph_core/morph_core.dart';
import '../../core/providers.dart';

class ProfilesScreen extends ConsumerWidget {
  const ProfilesScreen({super.key});

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Custom Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Profile Name'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (created == true && nameCtrl.text.trim().isNotEmpty) {
      final profile = MorphProfile(
        id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
        name: nameCtrl.text.trim(),
        description: descCtrl.text.trim().isEmpty
            ? 'Custom user profile'
            : descCtrl.text.trim(),
        iconName: 'tune',
        accentColorHex: 0xFF06B6D4,
        visibleWidgets: const ['clock', 'tasks', 'notes', 'devices'],
      );
      await ref.read(profilesProvider.notifier).addProfile(profile);
      await ref.read(activeProfileProvider.notifier).activate(profile);
    }
    nameCtrl.dispose();
    descCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesProvider);
    final active = ref.watch(activeProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Context Profiles'),
        actions: [
          FilledButton.tonalIcon(
            onPressed: () => _showCreateDialog(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('New'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: profiles.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final profile = profiles[index];
          final isSelected = profile.id == active.id;

          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Color(profile.accentColorHex),
                child: Icon(
                  isSelected ? Icons.check : Icons.tune_rounded,
                  color: Colors.white,
                ),
              ),
              title: Text(profile.name),
              subtitle: Text(profile.description),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!profile.isSystemDefault && !isSelected)
                    IconButton(
                      tooltip: 'Delete custom profile',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => ref
                          .read(profilesProvider.notifier)
                          .deleteCustomProfile(profile.id),
                    ),
                  if (isSelected)
                    const Chip(label: Text('Active'))
                  else
                    FilledButton.tonal(
                      onPressed: () => ref
                          .read(activeProfileProvider.notifier)
                          .activate(profile),
                      child: const Text('Activate'),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
