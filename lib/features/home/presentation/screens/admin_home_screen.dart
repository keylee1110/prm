import 'package:flutter/material.dart';

import '../../../admin/dashboard/presentation/screens/admin_dashboard_screen.dart';
import '../../../admin/group/presentation/screens/admin_groups_screen.dart';
import '../../../admin/integration/presentation/screens/admin_integrations_screen.dart';
import '../../../admin/project/presentation/screens/admin_projects_screen.dart';
import '../../../admin/user/presentation/screens/admin_users_screen.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../settings/presentation/screens/settings_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({required this.user, super.key});

  final UserModel user;

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _selectedIndex = 0;

  static const _destinations = [
    _AdminDestination('Tổng quan', Icons.dashboard_outlined, Icons.dashboard,
        AdminDashboardScreen()),
    _AdminDestination(
        'Người dùng', Icons.people_outline, Icons.people, AdminUsersScreen()),
    _AdminDestination(
        'Nhóm', Icons.groups_outlined, Icons.groups, AdminGroupsScreen()),
    _AdminDestination(
        'Dự án', Icons.folder_outlined, Icons.folder, AdminProjectsScreen()),
    _AdminDestination(
        'Tích hợp', Icons.hub_outlined, Icons.hub, AdminIntegrationsScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    final expanded = MediaQuery.sizeOf(context).width >= 840;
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
      drawer: expanded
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
                      Text('JGMS Admin',
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(widget.user.fullName),
                    ],
                  ),
                ),
                ..._destinations.map(
                  (item) => NavigationDrawerDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon),
                    label: Text(item.label),
                  ),
                ),
              ],
            ),
      body: Row(
        children: [
          if (expanded)
            NavigationRail(
              selectedIndex: _selectedIndex,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: _destinations
                  .map(
                    (item) => NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.selectedIcon),
                      label: Text(item.label),
                    ),
                  )
                  .toList(growable: false),
            ),
          if (expanded) const VerticalDivider(width: 1),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: _destinations.map((item) => item.screen).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminDestination {
  const _AdminDestination(
    this.label,
    this.icon,
    this.selectedIcon,
    this.screen,
  );

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget screen;
}
