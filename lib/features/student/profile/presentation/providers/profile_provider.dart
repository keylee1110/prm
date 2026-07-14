import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/student_models.dart';
import '../../data/repository/profile_repository.dart';

final studentProfileProvider = FutureProvider<StudentProfile>((ref) {
  return ref.read(profileRepositoryProvider).getProfile();
});
