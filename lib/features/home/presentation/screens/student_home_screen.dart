import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/security/biometrics_helper.dart';
import '../../../../core/security/secure_storage.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../chat/presentation/screens/chat_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../student/integration/presentation/screens/github_stats_screen.dart';
import '../../../student/group/presentation/screens/my_group_screen.dart';
import '../../../student/task/presentation/screens/my_tasks_screen.dart';
import '../../../student/report/presentation/screens/progress_reports_screen.dart';
import '../../../student/srs/presentation/screens/srs_documents_screen.dart';
import '../../../student/dashboard/presentation/screens/student_dashboard_screen.dart';
import '../../../student/kanban/presentation/screens/student_kanban_screen.dart';
import '../../../student/profile/presentation/screens/student_profile_screen.dart';

class StudentHomeScreen extends ConsumerStatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  ConsumerState<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends ConsumerState<StudentHomeScreen> {
  int _selectedIndex = 0;

  static const _destinations = [
    _StudentDestination(
      label: 'Tổng quan',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      screen: StudentDashboardScreen(),
    ),
    _StudentDestination(
      label: 'Nhóm của tôi',
      icon: Icons.groups_outlined,
      selectedIcon: Icons.groups,
      screen: MyGroupScreen(),
    ),
    _StudentDestination(
      label: 'Công việc',
      icon: Icons.task_outlined,
      selectedIcon: Icons.task,
      screen: MyTasksScreen(),
    ),
    _StudentDestination(
      label: 'Kanban',
      icon: Icons.view_kanban_outlined,
      selectedIcon: Icons.view_kanban,
      screen: StudentKanbanScreen(),
    ),
    _StudentDestination(
      label: 'GitHub',
      icon: Icons.commit_outlined,
      selectedIcon: Icons.commit,
      screen: GithubStatsScreen(),
    ),
    _StudentDestination(
      label: 'Tài liệu SRS',
      icon: Icons.description_outlined,
      selectedIcon: Icons.description,
      screen: SrsDocumentsScreen(),
    ),
    _StudentDestination(
      label: 'Báo cáo',
      icon: Icons.assessment_outlined,
      selectedIcon: Icons.assessment,
      screen: ProgressReportsScreen(),
    ),
    _StudentDestination(
      label: 'Hồ sơ',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      screen: StudentProfileScreen(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Prompt biometrics setup suggestion after first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndPromptBiometrics();
    });
  }

  Future<void> _checkAndPromptBiometrics() async {
    // 1. Check if hardware supports biometrics
    final isSupported = await BiometricsHelper.instance.isBiometricsAvailable();
    if (!isSupported) return;

    // 2. Check if user already configured biometrics (either true or false)
    // Read raw storage value to distinguish between null (not set) and false (disabled)
    const secureStorage = FlutterSecureStorage();
    final rawValue = await secureStorage.read(key: 'biometrics_enabled');
    if (rawValue != null) return; // User already made a choice previously

    if (mounted) {
      _showBiometricPromptSheet();
    }
  }

  void _showBiometricPromptSheet() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.fingerprint,
                  size: 40,
                  color: Colors.indigo,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Kích hoạt Đăng nhập Nhanh?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Sử dụng Face ID hoặc Vân tay của bạn để mở khóa phiên đăng nhập nhanh chóng cho các lần sau mà không cần nhập lại mật khẩu.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, height: 1.4),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        // User declines -> save as false so we don't prompt again
                        await SecureStorage.instance
                            .setBiometricsEnabled(false);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: const Text('Bỏ qua',
                          style: TextStyle(color: Colors.black)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.of(context).pop(); // Close sheet first

                        // Call biometric auth verification
                        final authenticated =
                            await BiometricsHelper.instance.authenticate();
                        if (authenticated) {
                          await SecureStorage.instance
                              .setBiometricsEnabled(true);
                          if (mounted) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Kích hoạt Sinh trắc học thành công!')),
                            );
                          }
                        } else {
                          // Authentication failed or cancelled
                          await SecureStorage.instance
                              .setBiometricsEnabled(false);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Kích hoạt'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final userName =
        authState is AuthAuthenticated ? authState.user.fullName : '';
    final isExpanded = MediaQuery.sizeOf(context).width >= 840;

    return Scaffold(
      appBar: AppBar(
        title: Text(_destinations[_selectedIndex].label),
        actions: [
          IconButton(
            tooltip: 'Trợ lý JGMS',
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const ChatScreen()),
              );
            },
          ),
          IconButton(
            tooltip: 'Cài đặt',
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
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
                      Text('JGMS',
                          style: Theme.of(context).textTheme.titleLarge),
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

class _StudentDestination {
  const _StudentDestination({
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
