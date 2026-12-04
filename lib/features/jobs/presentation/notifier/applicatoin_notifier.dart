import 'package:btcclient/features/jobs/data/models/application_meta.dart';
import 'package:btcclient/features/jobs/data/models/application_modal.dart';
import 'package:btcclient/features/jobs/presentation/notifier/jobs_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/storage/local_storage.dart';
import '../../data/jobs_repository.dart';
import 'package:flutter/foundation.dart';

/// ================= STATE =================
class ApplicationsState {
  final List<ApplicationModel> applications;
  final bool isLoading;
  final bool refreshing;
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;
  final ApplicationMeta? meta;

  ApplicationsState({
    required this.applications,
    required this.isLoading,
    required this.refreshing,
    required this.isLoadingMore,
    required this.hasMore,
    this.error,
    this.meta,
  });

  factory ApplicationsState.initial() {
    return ApplicationsState(
      applications: [],
      isLoading: false,
      refreshing: false,
      isLoadingMore: false,
      hasMore: true,
      meta: null, // ✅ ADD THIS
    );
  }

  ApplicationsState copyWith({
    List<ApplicationModel>? applications,
    bool? isLoading,
    bool? refreshing,
    bool? isLoadingMore,
    bool? hasMore,
    String? error,
    ApplicationMeta? meta,
  }) {
    return ApplicationsState(
      applications: applications ?? this.applications,
      isLoading: isLoading ?? this.isLoading,
      refreshing: refreshing ?? this.refreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      error: error ?? this.error,
      meta: meta ?? this.meta,
    );
  }
}

/// ================= NOTIFIER =================
class ApplicationsNotifier extends StateNotifier<ApplicationsState> {
  final JobsRepository repo;

  ApplicationsNotifier(this.repo) : super(ApplicationsState.initial());

  int skip = 0;
  final int limit = 20;
  String? _jobStatus;

  Future<void> fetchApplications({String? status, String? jobStatus}) async {
    final token = await LocalStorage.getToken();
    if (token == null) return;

    _jobStatus = jobStatus; // remember for loadMore/refresh

    skip = 0;
    state = state.copyWith(
      isLoading: true,
      refreshing: true,
      hasMore: true,
      error: null,
    );

    try {
      final res = await repo.getMyApplications(
        query: {
          "skip": skip,
          "limit": limit,
          if (status != null && status.isNotEmpty) "status": status,
          if (jobStatus != null && jobStatus.isNotEmpty) "jobStatus": jobStatus,
        },
      );

      state = state.copyWith(
        applications: res.applications,
        meta: res.meta,
        isLoading: false,
        refreshing: false,
        hasMore: res.meta.hasMore,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        refreshing: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadMore({String? status}) async {
    if (state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true);

    try {
      skip += limit;

      final res = await repo.getMyApplications(
        query: {
          "skip": skip,
          "limit": limit,
          if (status != null && status.isNotEmpty) "status": status,
          if (_jobStatus != null && _jobStatus!.isNotEmpty)
            "jobStatus": _jobStatus,
        },
      );

      state = state.copyWith(
        applications: [...state.applications, ...res.applications],
        meta: res.meta,
        isLoadingMore: false,
        hasMore: res.meta.hasMore,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }

  Future<ApplicationModel?> fetchSingleApplications({
    required String applicationId,
  }) async {
    try {
      final response = await repo.fetchSingleApplications(
        applicationId: applicationId,
      );

      debugPrint('📦 SINGLE APPLICATION RESPONSE: $response');

      return response;
    } catch (e, stackTrace) {
      debugPrint('❌ Failed to fetch single application: $e');
      debugPrint('$stackTrace');

      return null;
    }
  }

  Future<void> refresh({String? status}) async {
    await fetchApplications(status: status, jobStatus: _jobStatus);
  }
}
