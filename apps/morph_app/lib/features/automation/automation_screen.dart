import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morph_automation/morph_automation.dart';
import '../../core/providers.dart';

class AutomationScreen extends ConsumerStatefulWidget {
  const AutomationScreen({super.key});

  @override
  ConsumerState<AutomationScreen> createState() => _AutomationScreenState();
}

class _AutomationScreenState extends ConsumerState<AutomationScreen> {
  final _evaluator = const AutomationEvaluator();
  bool _simulateLaptopOnline = true;
  final Map<String, bool> _enabled = {
    'developer-mode-rule': true,
    'study-focus-rule': true,
    'night-amoled-rule': true,
  };

  static final List<AutomationRule> _rules = [
    const AutomationRule(
      id: 'developer-mode-rule',
      name: 'Automatic Developer Mode',
      trigger: AutomationTrigger(
        type: 'device.presence.detected',
        params: {'deviceId': 'personal-laptop'},
      ),
      conditions: AutomationConditionGroup(
        operator: ConditionOperator.and,
        items: [
          AutomationConditionItem(
            type: 'device_available',
            params: {'deviceId': 'personal-laptop'},
          ),
        ],
      ),
      actions: [
        AutomationAction(
          type: 'profile.activate',
          params: {'profileId': 'developer'},
        ),
      ],
    ),
    const AutomationRule(
      id: 'study-focus-rule',
      name: 'Study Mode on Charger',
      trigger: AutomationTrigger(type: 'device.charging'),
      conditions: AutomationConditionGroup(
        operator: ConditionOperator.and,
        items: [
          AutomationConditionItem(type: 'min_battery', params: {'value': 20}),
        ],
      ),
      actions: [
        AutomationAction(
          type: 'profile.activate',
          params: {'profileId': 'study'},
        ),
      ],
    ),
    const AutomationRule(
      id: 'night-amoled-rule',
      name: 'Night Sleep Mode',
      trigger: AutomationTrigger(type: 'schedule.night'),
      actions: [
        AutomationAction(
          type: 'profile.activate',
          params: {'profileId': 'sleep'},
        ),
      ],
    ),
  ];

  void _testRule(AutomationRule rule) {
    final effectiveRule = AutomationRule(
      id: rule.id,
      name: rule.name,
      enabled: _enabled[rule.id] ?? true,
      trigger: rule.trigger,
      conditions: rule.conditions,
      actions: rule.actions,
      cooldownSeconds: rule.cooldownSeconds,
    );

    final ctx = AutomationContext(
      now: DateTime.now(),
      activeProfileId: ref.read(activeProfileProvider).id,
      batteryPercent: 80,
      onlineDeviceIds: _simulateLaptopOnline ? {'personal-laptop'} : const {},
    );

    final ok = _evaluator.canExecute(effectiveRule, ctx);
    if (ok && effectiveRule.actions.isNotEmpty) {
      final targetId = effectiveRule.actions.first.params['profileId'];
      final match = ref.read(profilesProvider).where((p) => p.id == targetId);
      if (match.isNotEmpty) {
        ref.read(activeProfileProvider.notifier).activate(match.first);
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Rule "${rule.name}" matched and executed!'
              : 'Rule "${rule.name}" did not match current context.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Automation Studio')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: SwitchListTile(
              title: const Text('Simulate Companion Laptop Nearby'),
              subtitle: const Text('Used when testing device-presence rules'),
              value: _simulateLaptopOnline,
              onChanged: (v) => setState(() => _simulateLaptopOnline = v),
            ),
          ),
          const SizedBox(height: 12),
          ..._rules.map(
            (rule) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.auto_awesome_rounded),
                  title: Text(rule.name),
                  subtitle: Text(
                    'WHEN ${rule.trigger.type} -> '
                    'THEN ${rule.actions.first.type}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: _enabled[rule.id] ?? true,
                        onChanged: (v) => setState(() => _enabled[rule.id] = v),
                      ),
                      FilledButton.tonal(
                        onPressed: () => _testRule(rule),
                        child: const Text('Test'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
