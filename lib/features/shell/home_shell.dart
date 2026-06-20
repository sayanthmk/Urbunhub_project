import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/workspace_controller.dart';
import '../../widgets/profile_avatar.dart';
import '../calendar/calendar_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../events/events_screen.dart';
import '../profile/profile_switcher_sheet.dart';
import '../todos/todos_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _titles = ['Dashboard', 'Todos', 'Events', 'Calendar'];

  void _goTo(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WorkspaceController>();
    final profile = controller.activeProfile;

    final screens = [
      DashboardScreen(onGoTo: _goTo),
      const TodosScreen(),
      const EventsScreen(),
      const CalendarScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_titles[_index],
                style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w400)),
            Text(profile.name,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ProfileAvatar(
              profile: profile,
              onTap: () => showProfileSwitcher(context),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view),
              label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.checklist_outlined),
              selectedIcon: Icon(Icons.checklist),
              label: 'Todos'),
          NavigationDestination(
              icon: Icon(Icons.public_outlined),
              selectedIcon: Icon(Icons.public),
              label: 'Events'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Calendar'),
        ],
      ),
    );
  }
}
