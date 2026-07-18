import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/json_map.dart';
import '../../data/repository/admin_user_repository.dart';

final adminUsersProvider = FutureProvider<List<JsonMap>>((ref) {
  return ref.read(adminUserRepositoryProvider).getUsers();
});
