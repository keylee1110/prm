import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/data/models/user_model.dart';
import '../../../lecturer/presentation/screens/lecturer_commit_statistics_screen.dart';
import '../../../lecturer/presentation/screens/lecturer_dashboard_screen.dart';
import '../../../lecturer/presentation/screens/lecturer_profile_screen.dart';
import '../../../lecturer/presentation/screens/lecturer_reports_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';

class LecturerHomeScreen extends ConsumerStatefulWidget {
  const LecturerHomeScreen({required this.user, super.key});

  final UserModel user;

  @override
  ConsumerState<LecturerHomeScreen> createState() => _LecturerHomeScreenState();
}

class _LecturerHomeScreenState extends ConsumerState<LecturerHomeScreen> {
  int _selectedIndex = 0;

  static const _destinations = [
    _LecturerDestination(
      label: 'Nhóm hướng dẫn',
      icon: Icons.groups_outlined,
      selectedIcon: Icons.groups,
      screen: LecturerDashboardScreen(),
    ),
    _LecturerDestination(
      label: 'Báo cáo',
      icon: Icons.assessment_outlined,
      selectedIcon: Icons.assessment,
      screen: LecturerReportsScreen(),
    ),
    _LecturerDestination(
      label: 'GitHub',
      icon: Icons.commit_outlined,
      selectedIcon: Icons.commit,
      screen: LecturerCommitStatisticsScreen(),
    ),
    _LecturerDestination(
      label: 'Hồ sơ',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      screen: LecturerProfileScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final userName = widget.user.fullName;
    final isExpanded = MediaQuery.sizeOf(context).width >= 840;

    return Scaffold(
      appBar: AppBar(
        title: Text(_destinations[_selectedIndex].label),
        actions: [
          IconButton(
            tooltip: 'Cài đặt',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      drawer: isExpanded
          ? null
          : NavigationDrawer(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
                Navigator.pop(context);
              },
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 24, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'JGMS Lecturer',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (userName.isNotEmpty) Text(userName),
                    ],
                  ),
                ),
                ..._destinations.map(
                  (destination) => NavigationDrawerDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.selectedIcon),
                    label: Text(destination.label),
                  ),
                ),
              ],
            ),
      body: Row(
        children: [
          if (isExpanded)
            NavigationRail(
              selectedIndex: _selectedIndex,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              destinations: _destinations
                  .map(
                    (destination) => NavigationRailDestination(
                      icon: Icon(destination.icon),
                      selectedIcon: Icon(destination.selectedIcon),
                      label: Text(destination.label),
                    ),
                  )
                  .toList(growable: false),
            ),
          if (isExpanded) const VerticalDivider(width: 1),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: _destinations
                  .map((destination) => destination.screen)
                  .toList(growable: false),
            ),
          ),
        ],
      ),
    );
  }
}

class _LecturerDestination {
  const _LecturerDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.screen,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget screen;
}
