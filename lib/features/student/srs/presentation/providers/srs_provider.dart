import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/student_models.dart';
import '../../data/repository/srs_repository.dart';

final srsDocumentsProvider =
    FutureProvider.family<List<JsonMap>, String>((ref, groupCode) {
  return ref.read(srsRepositoryProvider).getSrsDocuments(groupCode);
});
