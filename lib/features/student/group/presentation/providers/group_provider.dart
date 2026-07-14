import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/student_models.dart';
import '../../data/repository/group_repository.dart';

final myGroupProvider = FutureProvider<StudentGroup?>((ref) {
  return ref.read(groupRepositoryProvider).getMyGroup();
});
