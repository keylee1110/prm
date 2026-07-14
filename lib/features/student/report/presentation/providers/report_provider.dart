import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/student_models.dart';
import '../../data/repository/report_repository.dart';

final progressReportsProvider =
    FutureProvider.family<List<JsonMap>, String>((ref, groupCode) {
  return ref.read(reportRepositoryProvider).getProgressReports(groupCode);
});
