enum ConditionOperator { and, or }

class AutomationTrigger {
  const AutomationTrigger({
    required this.type,
    this.params = const <String, dynamic>{},
  });

  final String type;
  final Map<String, dynamic> params;
}

class AutomationConditionItem {
  const AutomationConditionItem({
    required this.type,
    this.params = const <String, dynamic>{},
  });

  final String type;
  final Map<String, dynamic> params;
}

class AutomationConditionGroup {
  const AutomationConditionGroup({
    this.operator = ConditionOperator.and,
    this.items = const <AutomationConditionItem>[],
  });

  final ConditionOperator operator;
  final List<AutomationConditionItem> items;
}

class AutomationAction {
  const AutomationAction({
    required this.type,
    this.params = const <String, dynamic>{},
  });

  final String type;
  final Map<String, dynamic> params;
}

class AutomationRule {
  const AutomationRule({
    required this.id,
    required this.name,
    required this.trigger,
    required this.actions,
    this.enabled = true,
    this.priority = 100,
    this.cooldownSeconds = 60,
    this.conditions = const AutomationConditionGroup(),
    this.lastExecutedAt,
  });

  final String id;
  final String name;
  final bool enabled;
  final int priority;
  final int cooldownSeconds;
  final AutomationTrigger trigger;
  final AutomationConditionGroup conditions;
  final List<AutomationAction> actions;
  final DateTime? lastExecutedAt;
}

