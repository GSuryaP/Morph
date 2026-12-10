import 'automation_rule.dart';

class AutomationContext {
  const AutomationContext({
    required this.now,
    this.activeProfileId,
    this.batteryPercent,
    this.isCharging = false,
    this.onlineDeviceIds = const <String>{},
  });

  final DateTime now;
  final String? activeProfileId;
  final int? batteryPercent;
  final bool isCharging;
  final Set<String> onlineDeviceIds;
}

class AutomationEvaluator {
  const AutomationEvaluator();

  bool canExecute(AutomationRule rule, AutomationContext context) {
    if (!rule.enabled) return false;
    if (rule.lastExecutedAt != null) {
      final elapsed = context.now.difference(rule.lastExecutedAt!).inSeconds;
      if (elapsed < rule.cooldownSeconds) return false;
    }
    return evaluateConditions(rule.conditions, context);
  }

  bool evaluateConditions(
    AutomationConditionGroup group,
    AutomationContext context,
  ) {
    if (group.items.isEmpty) return true;
    final results = group.items.map((item) => _evalItem(item, context));
    return switch (group.operator) {
      ConditionOperator.and => results.every((r) => r),
      ConditionOperator.or => results.any((r) => r),
    };
  }

  bool _evalItem(AutomationConditionItem item, AutomationContext context) {
    switch (item.type) {
      case 'day_of_week':
        final values = (item.params['values'] as List?)?.cast<int>() ?? const [];
        return values.contains(context.now.weekday);
      case 'active_profile':
        return context.activeProfileId == item.params['profileId'];
      case 'device_available':
        return context.onlineDeviceIds.contains(item.params['deviceId']);
      case 'charging':
        return context.isCharging == (item.params['value'] as bool? ?? true);
      case 'min_battery':
        final min = item.params['value'] as int? ?? 0;
        return (context.batteryPercent ?? 100) >= min;
      default:
        return false;
    }
  }
}

