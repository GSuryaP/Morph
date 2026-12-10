import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatefulWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _railExtended = true;

  static const _destinations = <({String label, IconData icon})>[
    (label: 'Home', icon: Icons.dashboard_rounded),
    (label: 'Profiles', icon: Icons.layers_rounded),
    (label: 'Devices', icon: Icons.devices_other_rounded),
    (label: 'Automations', icon: Icons.auto_awesome_rounded),
    (label: 'Settings', icon: Icons.settings_rounded),
  ];

  void _onSelect(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 720;

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: _railExtended && width >= 1024,
              selectedIndex: widget.navigationShell.currentIndex,
              onDestinationSelected: _onSelect,
              leading: IconButton(
                tooltip: 'Toggle sidebar',
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => setState(() => _railExtended = !_railExtended),
              ),
              destinations: _destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: widget.navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.navigationShell.currentIndex,
        onDestinationSelected: _onSelect,
        destinations: _destinations
            .map(
              (d) => NavigationDestination(
                icon: Icon(d.icon),
                label: d.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

