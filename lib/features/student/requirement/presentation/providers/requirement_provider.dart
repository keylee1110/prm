import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/student_models.dart';
import '../../data/repository/requirement_repository.dart';

final groupRequirementsProvider =
    FutureProvider.family<List<JsonMap>, String>((ref, groupCode) {
  return ref
      .read(requirementRepositoryProvider)
      .getGroupRequirements(groupCode);
});
