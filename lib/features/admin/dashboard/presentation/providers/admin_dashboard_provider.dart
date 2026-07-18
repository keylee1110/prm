import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../group/data/repository/admin_group_repository.dart';
import '../../../project/data/repository/admin_project_repository.dart';
import '../../../user/data/repository/admin_user_repository.dart';

class AdminOverview {
  const AdminOverview({
    required this.users,
    required this.groups,
    required this.projects,
  });

  final int users;
  final int groups;
  final int projects;
}

final adminOverviewProvider = FutureProvider<AdminOverview>((ref) async {
  final values = await Future.wait([
    ref.read(adminUserRepositoryProvider).getUsers(),
    ref.read(adminGroupRepositoryProvider).getGroups(),
    ref.read(adminProjectRepositoryProvider).getProjects(),
  ]);
  return AdminOverview(
    users: values[0].length,
    groups: values[1].length,
    projects: values[2].length,
  );
});
