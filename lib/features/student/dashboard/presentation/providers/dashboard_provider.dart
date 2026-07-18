import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/dashboard_models.dart';
import '../../data/repository/dashboard_repository.dart';

final studentDashboardProvider = FutureProvider<StudentDashboard>((ref) {
  return ref.read(dashboardRepositoryProvider).getDashboard();
});
