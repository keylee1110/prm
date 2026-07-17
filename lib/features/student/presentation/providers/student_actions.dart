import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/student_models.dart';

import '../../profile/data/repository/profile_repository.dart';

import '../../requirement/data/repository/requirement_repository.dart';
import '../../requirement/presentation/providers/requirement_provider.dart'
    as requirement;

import '../../integration/data/repository/integration_repository.dart';
import '../../integration/presentation/providers/integration_provider.dart'
    as integration;

import '../../srs/data/repository/srs_repository.dart';
import '../../srs/presentation/providers/srs_provider.dart' as srs;

import '../../report/data/repository/report_repository.dart';
import '../../report/presentation/providers/report_provider.dart' as report;

import '../../profile/presentation/providers/profile_provider.dart';

final studentActionsProvider =
    StateNotifierProvider<StudentActions, AsyncValue<void>>((ref) {
  return StudentActions(ref);
});

class StudentActions extends StateNotifier<AsyncValue<void>> {
  StudentActions(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  RequirementRepository get _requirementRepository =>
      _ref.read(requirementRepositoryProvider);
  IntegrationRepository get _integrationRepository =>
      _ref.read(integrationRepositoryProvider);

  SrsRepository get _srsRepository => _ref.read(srsRepositoryProvider);
  ReportRepository get _reportRepository => _ref.read(reportRepositoryProvider);
  ProfileRepository get _profileRepository =>
      _ref.read(profileRepositoryProvider);

  Future<bool> updateProfile({
    required String phone,
    required String githubUsername,
    required String jiraAccountId,
  }) =>
      _run(
        () => _profileRepository.updateProfile(
          phone: phone,
          githubUsername: githubUsername,
          jiraAccountId: jiraAccountId,
        ),
        invalidate: () => _ref.invalidate(studentProfileProvider),
      );

  Future<bool> syncIssues(String groupCode) => _run(
        () => _integrationRepository.syncGroupIssues(groupCode),
        invalidate: () {
          _ref.invalidate(integration.groupIssuesProvider(groupCode));
          _ref.invalidate(integration.issueSyncStatusProvider(groupCode));
        },
      );

  Future<bool> saveRequirement(
    String groupCode,
    JsonMap data, {
    int? requirementId,
  }) =>
      _run(
        () => requirementId == null
            ? _requirementRepository.createRequirement(groupCode, data)
            : _requirementRepository.updateRequirement(
                groupCode, requirementId, data),
        invalidate: () =>
            _ref.invalidate(requirement.groupRequirementsProvider(groupCode)),
      );

  Future<bool> deleteRequirement(String groupCode, int requirementId) => _run(
        () =>
            _requirementRepository.deleteRequirement(groupCode, requirementId),
        invalidate: () =>
            _ref.invalidate(requirement.groupRequirementsProvider(groupCode)),
      );

  Future<bool> importRequirements(String groupCode) => _run(
        () => _requirementRepository.importRequirements(groupCode),
        invalidate: () =>
            _ref.invalidate(requirement.groupRequirementsProvider(groupCode)),
      );

  Future<bool> generateSrs(String groupCode, JsonMap data) => _run(
        () => _srsRepository.generateSrsDocument(groupCode, data),
        invalidate: () => _ref.invalidate(srs.srsDocumentsProvider(groupCode)),
      );

  Future<bool> updateSrs(
    String groupCode,
    int documentId,
    JsonMap data,
  ) =>
      _run(
        () => _srsRepository.updateSrsDocument(groupCode, documentId, data),
        invalidate: () => _ref.invalidate(srs.srsDocumentsProvider(groupCode)),
      );

  Future<bool> regenerateSrs(
    String groupCode,
    int documentId,
    JsonMap data,
  ) =>
      _run(
        () => _srsRepository.regenerateSrsDocument(groupCode, documentId, data),
        invalidate: () => _ref.invalidate(srs.srsDocumentsProvider(groupCode)),
      );

  Future<JsonMap?> generateSrsWithAi(String groupCode, JsonMap data) async {
    state = const AsyncLoading();
    try {
      final result =
          await _srsRepository.generateSrsDocumentAi(groupCode, data);
      _ref.invalidate(srs.srsDocumentsProvider(groupCode));
      state = const AsyncData(null);
      return result;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }

  Future<bool> createProgressReport(String groupCode, JsonMap data) => _run(
        () => _reportRepository.createProgressReport(groupCode, data),
        invalidate: () =>
            _ref.invalidate(report.progressReportsProvider(groupCode)),
      );

  Future<bool> _run(
    Future<dynamic> Function() operation, {
    required void Function() invalidate,
  }) async {
    state = const AsyncLoading();
    try {
      await operation();
      invalidate();
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
