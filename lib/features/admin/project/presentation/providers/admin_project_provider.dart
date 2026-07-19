import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/json_map.dart';
import '../../data/repository/admin_project_repository.dart';

final adminProjectsProvider = FutureProvider<List<JsonMap>>((ref) {
  return ref.read(adminProjectRepositoryProvider).getProjects();
});
