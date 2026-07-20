import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/group_models.dart';
import '../../data/repository/group_repository.dart';
import '../../../data/models/json_map.dart';

final myGroupProvider = FutureProvider<StudentGroup?>((ref) {
  return ref.read(groupRepositoryProvider).getMyGroup();
});

final groupProjectProvider =
    FutureProvider.family<JsonMap, String>((ref, groupCode) {
  return ref.read(groupRepositoryProvider).getGroupProject(groupCode);
});
