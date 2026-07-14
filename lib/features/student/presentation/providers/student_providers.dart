import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../group/data/repository/group_repository.dart';
import '../../profile/data/repository/profile_repository.dart';

import '../../data/models/student_models.dart';

final myGroupProvider = FutureProvider<StudentGroup?>((ref) {
  return ref.read(groupRepositoryProvider).getMyGroup();
});
final studentProfileProvider = FutureProvider<StudentProfile>((ref) {
  return ref.read(profileRepositoryProvider).getProfile();
});
