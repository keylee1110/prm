import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/json_map.dart';
import '../../data/repository/srs_repository.dart';

final srsDocumentsProvider =
    FutureProvider.family<List<JsonMap>, String>((ref, groupCode) {
  return ref.read(srsRepositoryProvider).getSrsDocuments(groupCode);
});
