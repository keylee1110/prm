import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/json_map.dart';
import '../../data/repository/admin_group_repository.dart';

final adminGroupsProvider = FutureProvider<List<JsonMap>>((ref) {
  return ref.read(adminGroupRepositoryProvider).getGroups();
});
