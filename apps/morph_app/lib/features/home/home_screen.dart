import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../../core/local_storage.dart';
import '../../core/providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _noteController = TextEditingController();
  final _taskController = TextEditingController();

  List<TaskItem> _tasks = const [];
  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  // Focus timer state (25 min default)
  Timer? _focusTimer;
  int _focusRemainingSec = 25 * 60;
  bool _focusRunning = false;

  // Free Open-Meteo weather state (no API key)
  String _weatherText = 'Tap refresh for local weather';
  bool _weatherLoading = false;

  @override
  void initState() {
    super.initState();
    _loadLocalData();
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  Future<void> _loadLocalData() async {
    final storage = ref.read(localStorageProvider);
    final note = await storage.loadQuickNote();
    final tasks = await storage.loadTasks();
    if (!mounted) return;
    _noteController.text = note;
    setState(() => _tasks = tasks);
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _focusTimer?.cancel();
    _noteController.dispose();
    _taskController.dispose();
    super.dispose();
  }

  void _toggleFocus() {
    if (_focusRunning) {
      _focusTimer?.cancel();
      setState(() => _focusRunning = false);
      return;
    }
    setState(() => _focusRunning = true);
    _focusTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_focusRemainingSec <= 1) {
        _focusTimer?.cancel();
        setState(() {
          _focusRunning = false;
          _focusRemainingSec = 25 * 60;
        });
      } else {
        setState(() => _focusRemainingSec--);
      }
    });
  }

  void _resetFocus() {
    _focusTimer?.cancel();
    setState(() {
      _focusRunning = false;
      _focusRemainingSec = 25 * 60;
    });
  }

  Future<void> _fetchWeather() async {
    setState(() => _weatherLoading = true);
    try {
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=12.9716&longitude=77.5946&current_weather=true',
      );
      final resp = await http.get(uri).timeout(const Duration(seconds: 5));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final current = data['current_weather'] as Map<String, dynamic>?;
        final temp = current?['temperature'];
        final wind = current?['windspeed'];
        if (mounted) {
          setState(() {
            _weatherText = '$temp °C • Wind $wind km/h (Open-Meteo)';
          });
        }
      } else {
        if (mounted) {
          setState(() => _weatherText = 'Weather unavailable (${resp.statusCode})');
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _weatherText = 'Offline — weather unavailable');
      }
    } finally {
      if (mounted) setState(() => _weatherLoading = false);
    }
  }

  Future<void> _addTask() async {
    final title = _taskController.text.trim();
    if (title.isEmpty) return;
    _taskController.clear();
    final updated = [
      ..._tasks,
      TaskItem(id: 't-${DateTime.now().millisecondsSinceEpoch}', title: title),
    ];
    setState(() => _tasks = updated);
    await ref.read(localStorageProvider).saveTasks(updated);
  }

  Future<void> _toggleTask(TaskItem task) async {
    final updated = _tasks
        .map((t) => t.id == task.id ? t.copyWith(done: !t.done) : t)
        .toList();
    setState(() => _tasks = updated);
    await ref.read(localStorageProvider).saveTasks(updated);
  }

  Future<void> _deleteTask(String id) async {
    final updated = _tasks.where((t) => t.id != id).toList();
    setState(() => _tasks = updated);
    await ref.read(localStorageProvider).saveTasks(updated);
  }

  void _openWidgetCustomizer() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final activeWidgets = ref.watch(dashboardWidgetsProvider);
          return ListView(
            padding: const EdgeInsets.all(16),
            shrinkWrap: true,
            children: [
              Text(
                'Customize Dashboard Widgets',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...allDashboardWidgetIds.map(
                (id) => CheckboxListTile(
                  title: Text(_widgetTitle(id)),
                  value: activeWidgets.contains(id),
                  onChanged: (_) => ref
                      .read(dashboardWidgetsProvider.notifier)
                      .toggleWidget(id),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static String _widgetTitle(String id) => switch (id) {
        'clock' => 'Clock & Date',
        'focus_timer' => 'Focus Pomodoro Timer',
        'tasks' => 'Tasks & Reminders',
        'notes' => 'Quick Notes',
        'weather' => 'Weather (Open-Meteo)',
        'devices' => 'Platform & Companion Status',
        _ => id,
      };

  @override
  Widget build(BuildContext context) {
    final activeProfile = ref.watch(activeProfileProvider);
    final visibleWidgets = ref.watch(dashboardWidgetsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Morph Ecosystem'),
        actions: [
          IconButton(
            tooltip: 'Customize widgets',
            icon: const Icon(Icons.tune_rounded),
            onPressed: _openWidgetCustomizer,
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 720;
          final cards = visibleWidgets
              .map((id) => _buildWidgetCard(context, id))
              .whereType<Widget>()
              .toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Color(activeProfile.accentColorHex),
                    child: const Icon(Icons.layers_rounded, color: Colors.white),
                  ),
                  title: Text('Active Profile: ${activeProfile.name}'),
                  subtitle: Text(activeProfile.description),
                ),
              ),
              const SizedBox(height: 12),
              if (isWide)
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: cards
                      .map(
                        (c) => SizedBox(
                          width: (constraints.maxWidth - 44) / 2,
                          child: c,
                        ),
                      )
                      .toList(),
                )
              else
                ...cards.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: c,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget? _buildWidgetCard(BuildContext context, String id) {
    switch (id) {
      case 'clock':
        final hh = _now.hour.toString().padLeft(2, '0');
        final mm = _now.minute.toString().padLeft(2, '0');
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Clock', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                Text(
                  '$hh:$mm',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                Text(
                  '${_now.year}-${_now.month.toString().padLeft(2, '0')}-${_now.day.toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        );

      case 'focus_timer':
        final mins = (_focusRemainingSec ~/ 60).toString().padLeft(2, '0');
        final secs = (_focusRemainingSec % 60).toString().padLeft(2, '0');
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Focus Timer',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  '$mins:$secs',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    FilledButton.tonal(
                      onPressed: _toggleFocus,
                      child: Text(_focusRunning ? 'Pause' : 'Start'),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _resetFocus,
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

      case 'tasks':
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tasks', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _taskController,
                        decoration: const InputDecoration(
                          hintText: 'Add a task...',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                        onSubmitted: (_) => _addTask(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      onPressed: _addTask,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ..._tasks.map(
                  (t) => CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    value: t.done,
                    onChanged: (_) => _toggleTask(t),
                    title: Text(
                      t.title,
                      style: t.done
                          ? const TextStyle(
                              decoration: TextDecoration.lineThrough,
                            )
                          : null,
                    ),
                    secondary: IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => _deleteTask(t.id),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

      case 'notes':
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quick Notes',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _noteController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Write a quick offline note...',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) =>
                      ref.read(localStorageProvider).saveQuickNote(val),
                ),
              ],
            ),
          ),
        );

      case 'weather':
        return Card(
          child: ListTile(
            leading: const Icon(Icons.wb_sunny_outlined),
            title: const Text('Weather'),
            subtitle: Text(_weatherText),
            trailing: _weatherLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : IconButton(
                    tooltip: 'Refresh weather',
                    icon: const Icon(Icons.refresh),
                    onPressed: _fetchWeather,
                  ),
          ),
        );

      case 'devices':
        final capsAsync = ref.watch(platformCapabilitiesProvider);
        return capsAsync.when(
          data: (caps) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Platform (${caps.platformName})',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        label: Text(
                          caps.supportsCdm ? 'Android CDM: Ready' : 'CDM: Fallback',
                        ),
                      ),
                      Chip(
                        label: Text(
                          caps.supportsLocalWebSockets
                              ? 'LAN WebSocket: Ready'
                              : 'LAN WebSocket: Off',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          loading: () => const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Checking platform capabilities...'),
            ),
          ),
          error: (err, _) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Capability check failed: $err'),
            ),
          ),
        );

      default:
        return null;
    }
  }
}
