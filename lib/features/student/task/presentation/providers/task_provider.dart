import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/student_models.dart';
import '../../data/repository/task_repository.dart';

final myTasksProvider = FutureProvider<List<StudentTask>>((ref) {
  return ref.read(taskRepositoryProvider).getMyTasks();
});

final groupTasksProvider =
    FutureProvider.family<List<StudentTask>, String>((ref, groupCode) {
  return ref.read(taskRepositoryProvider).getGroupTasks(groupCode);
});
