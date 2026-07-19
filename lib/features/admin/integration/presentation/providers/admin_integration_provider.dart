import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/json_map.dart';
import '../../data/repository/admin_integration_repository.dart';

final adminIntegrationsProvider = FutureProvider<List<JsonMap>>((ref) {
  return ref.read(adminIntegrationRepositoryProvider).getIntegrations();
});
