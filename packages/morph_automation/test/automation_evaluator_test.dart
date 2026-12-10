import 'package:morph_automation/morph_automation.dart';
import 'package:test/test.dart';

void main() {
  test('evaluates AND conditions and enforces cooldown', () {
    const evaluator = AutomationEvaluator();
    final now = DateTime(2026, 12, 10, 10, 0); // Thursday (weekday 4)

    final rule = AutomationRule(
      id: 'dev-rule',
      name: 'Dev Rule',
      cooldownSeconds: 60,
      trigger: const AutomationTrigger(type: 'device.presence.detected'),
      conditions: const AutomationConditionGroup(
        operator: ConditionOperator.and,
        items: [
          AutomationConditionItem(
            type: 'day_of_week',
            params: {'values': [1, 2, 3, 4, 5]},
          ),
          AutomationConditionItem(
            type: 'device_available',
            params: {'deviceId': 'laptop-1'},
          ),
        ],
      ),
      actions: const [
        AutomationAction(
          type: 'profile.activate',
          params: {'profileId': 'developer'},
        ),
      ],
    );

    final okContext = AutomationContext(
      now: now,
      onlineDeviceIds: {'laptop-1'},
    );
    expect(evaluator.canExecute(rule, okContext), isTrue);

    final cooldownRule = AutomationRule(
      id: rule.id,
      name: rule.name,
      cooldownSeconds: 60,
      trigger: rule.trigger,
      conditions: rule.conditions,
      actions: rule.actions,
      lastExecutedAt: now.subtract(const Duration(seconds: 30)),
    );
    expect(evaluator.canExecute(cooldownRule, okContext), isFalse);
  });
}

