import 'package:btcclient/core/config/theme.dart';
import 'package:btcclient/core/services/navigation_service.dart';
import 'package:btcclient/core/widgets/dashboard/dashboard_nav_links.dart';
import 'package:btcclient/core/widgets/navbar/common_appbar.dart';
import 'package:btcclient/core/widgets/skeleton/shimmer_wrapper.dart';
import 'package:btcclient/core/widgets/skeleton/skeleton_box.dart';
import 'package:btcclient/features/jobs/data/models/application_modal.dart';
import 'package:btcclient/features/jobs/presentation/enums/job_card_variant.dart';
import 'package:btcclient/features/jobs/presentation/provider/application_provider.dart';
import 'package:btcclient/features/jobs/presentation/widgets/job_bottom_sheet.dart';
import 'package:btcclient/features/jobs/presentation/widgets/job_card.dart';
import 'package:btcclient/features/jobs/presentation/widgets/skeleton/job_card_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyApplicationPage extends ConsumerStatefulWidget {
  final String? initialStatus;
  final Function(int, {String? status}) changeTab;

  const MyApplicationPage({
    super.key,
    this.initialStatus,
    required this.changeTab,
  });

  @override
  ConsumerState<MyApplicationPage> createState() => _MyApplicationPageState();
}

class _MyApplicationPageState extends ConsumerState<MyApplicationPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  bool _openingNotificationApplication = false;

  /// Application status filter: applied / shortlisted / appointed / confirmed / cancelled
  late String _selectedStatus;

  /// Job status filter: "all" | "live" | "closed"
  String _selectedJobStatus = "all";

  /// Map tracked status -> value sent to the API
  static const Map<String, String> _statusParam = {
    "applied": "",
    "shortlisted": "shortlisted",
    "appointed": "appointed",
    "confirmed": "confirmed",
    "cancelled": "rejected",
  };

  String get _apiStatus => _statusParam[_selectedStatus] ?? "";

  /// Value passed to API for jobStatus (empty = all).
  String get _apiJobStatus =>
      _selectedJobStatus == "all" ? "" : _selectedJobStatus;

  @override
  void initState() {
    super.initState();

    _selectedStatus = widget.initialStatus ?? "applied";
    _selectedJobStatus = "all"; // ✅ always default to All

    NavigationService.registerApplicationDetailsHandler(
      _openNotificationApplication,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(applicationsProvider.notifier)
          .fetchApplications(status: _apiStatus, jobStatus: _apiJobStatus);
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        ref.read(applicationsProvider.notifier).loadMore(status: _apiStatus);
      }
    });
  }

  Future<void> _openNotificationApplication(
    String jobId,
    String applicationId, {
    String? status,
  }) async {
    if (_openingNotificationApplication) return;

    _openingNotificationApplication = true;

    try {
      final targetStatus = status != null && status.isNotEmpty
          ? status
          : _selectedStatus;

      debugPrint(
        '📋 Opening application from notification: '
        'jobId=$jobId, '
        'applicationId=$applicationId, '
        'status=$targetStatus',
      );

      final currentState = ref.read(applicationsProvider);
      ApplicationModel? application;

      try {
        application = currentState.applications.firstWhere(
          (app) => app.id == applicationId || app.id.contains(applicationId),
        );
      } catch (_) {
        // Not found in list
      }

      if (application == null) {
        application = await ref
            .read(applicationsProvider.notifier)
            .fetchSingleApplications(applicationId: applicationId);
      }

      if (!mounted) return;

      if (_selectedStatus != targetStatus) {
        setState(() {
          _selectedStatus = targetStatus;
        });
      }

      if (application == null) {
        debugPrint('❌ Application not found: $applicationId');
        return;
      }

      if (application.job == null) {
        debugPrint('❌ Application found but application.job is null');
        return;
      }

      debugPrint('✅ Application found: $applicationId');
      debugPrint('🚀 Opening JobBottomSheet');

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) {
          return JobBottomSheet(
            job: application!.job!,
            application: application,
            variant: JobCardVariant.application,
            changeTab: widget.changeTab,
          );
        },
      );
    } catch (e, stackTrace) {
      debugPrint('❌ Failed to open application notification: $e');
      debugPrint('$stackTrace');
    } finally {
      _openingNotificationApplication = false;
    }
  }

  @override
  void dispose() {
    NavigationService.unregisterApplicationDetailsHandler();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(applicationsProvider);
    return Scaffold(
      appBar: const CommonAppBar(title: "My Applications"),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(state),
            Expanded(child: _buildBody(state)),
          ],
        ),
      ),
    );
  }

  /// ================= RELOAD HELPERS =================
  void _reload() {
    ref
        .read(applicationsProvider.notifier)
        .fetchApplications(status: _apiStatus, jobStatus: _apiJobStatus);
  }

  void _selectStatus(String status) {
    if (_selectedStatus == status) return;
    setState(() => _selectedStatus = status);
    _reload();
  }

  void _selectJobStatus(String jobStatus) {
    if (_selectedJobStatus == jobStatus) return;
    setState(() => _selectedJobStatus = jobStatus);
    _reload();
  }

  /// ================= TOP BAR =================
  Widget _buildTopBar(state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== ROW 1: Application status tabs =====
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _statusTab(
                icon: Icons.send_outlined,
                label: "Applied",
                count: state.meta?.counts?.applied ?? 0,
                isActive: _selectedStatus == "applied",
                onTap: () => _selectStatus("applied"),
              ),
              _statusTab(
                icon: Icons.star_outline,
                label: "Shortlisted",
                count: state.meta?.counts?.shortlisted ?? 0,
                isActive: _selectedStatus == "shortlisted",
                onTap: () => _selectStatus("shortlisted"),
              ),
              _statusTab(
                icon: Icons.person_add_alt_1_outlined,
                label: "Appointed",
                count: state.meta?.counts?.appointed ?? 0,
                isActive: _selectedStatus == "appointed",
                onTap: () => _selectStatus("appointed"),
              ),
              _statusTab(
                icon: Icons.check_circle_outline,
                label: "Confirmed",
                count: state.meta?.counts?.confirmed ?? 0,
                isActive: _selectedStatus == "confirmed",
                onTap: () => _selectStatus("confirmed"),
              ),
              _statusTab(
                icon: Icons.cancel_outlined,
                label: "Cancelled",
                count: state.meta?.counts?.rejected ?? 0,
                isActive: _selectedStatus == "cancelled",
                onTap: () => _selectStatus("cancelled"),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ===== Count label =====
          Row(
            children: [
              Expanded(
                child: state.isLoading
                    ? const Align(
                        alignment: Alignment.centerLeft,
                        child: ShimmerWrapper(
                          child: SkeletonBox(
                            width: 140,
                            height: 30,
                            borderRadius: BorderRadius.all(Radius.circular(6)),
                          ),
                        ),
                      )
                    : Text(
                        _countLabel(state.applications.length),
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          color: AppColors.neutrals02,
                          fontWeight: FontWeight.w400,
                          height: 1.5,
                        ),
                      ),
              ),
              if (_selectedStatus == "applied")
                _JobStatusDropdown(
                  value: _selectedJobStatus,
                  onChanged: _selectJobStatus,
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Status tab with active-state coloring.
  Widget _statusTab({
    required IconData icon,
    required String label,
    required int count,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return DashboardNavLinks(
      icon: Icon(icon, size: 24, color: Colors.white),
      label: label,
      count: count,
      onTap: onTap,
    );
  }

  /// "3 All Applied Jobs" / "1 Live Confirmed Job" etc.
  String _countLabel(int length) {
    final String statusNoun;
    switch (_selectedStatus) {
      case "shortlisted":
        statusNoun = "Shortlisted";
        break;
      case "appointed":
        statusNoun = "Appointed";
        break;
      case "confirmed":
        statusNoun = "Confirmed";
        break;
      case "cancelled":
        statusNoun = "Cancelled";
        break;
      case "applied":
      default:
        statusNoun = "Applied";
        break;
    }

    final String jobNoun;
    switch (_selectedJobStatus) {
      case "live":
        jobNoun = "Ongoing";
        break;
      case "closed":
        jobNoun = "Closed";
        break;
      default:
        jobNoun = "All";
        break;
    }

    return "$length $statusNoun ${length == 1 ? "Job" : "Jobs"}";
  }

  /// ================= BODY =================
  Widget _buildBody(state) {
    if (state.isLoading) {
      return Center(
        child: ListView.builder(
          itemCount: 6,
          itemBuilder: (_, __) => const JobCardSkeleton(),
        ),
      );
    }

    if (state.error != null && state.applications.isEmpty) {
      return Center(child: Text(state.error ?? "Something went wrong"));
    }

    if (!state.isLoading && state.applications.isEmpty) {
      return const Center(child: Text("No applications found"));
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref
            .read(applicationsProvider.notifier)
            .refresh(status: _apiStatus);
      },
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: state.applications.length + 1,
        itemBuilder: (context, index) {
          if (index == state.applications.length) {
            return _buildPaginationLoader(state);
          }

          final application = state.applications[index];

          return JobCard(
            job: application.job,
            application: application,
            variant: JobCardVariant.application,
            changeTab: widget.changeTab,
          );
        },
      ),
    );
  }

  /// ================= PAGINATION =================
  Widget _buildPaginationLoader(state) {
    if (state.isLoadingMore) {
      return Center(
        child: ListView.builder(
          itemCount: 6,
          itemBuilder: (_, __) => const JobCardSkeleton(),
        ),
      );
    }

    if (!state.hasMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: Text("No more applications")),
      );
    }

    return const SizedBox();
  }
}

/// ================= THEMED DROPDOWN =================
class _JobStatusDropdown extends StatelessWidget {
  final String value; // "all" | "live" | "closed"
  final ValueChanged<String> onChanged;

  const _JobStatusDropdown({required this.value, required this.onChanged});

  static const _labels = {"all": "All", "live": "Ongoing", "closed": "Closed"};
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      initialValue: value,
      tooltip: "",
      offset: const Offset(0, 42), // ✅ open just BELOW the trigger
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: AppColors.primary01.withOpacity(0.15)),
      ),
      onSelected: onChanged,
      itemBuilder: (context) {
        return _labels.entries.map((entry) {
          final isSelected = entry.key == value;
          return PopupMenuItem<String>(
            value: entry.key,
            height: 40,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                
                const SizedBox(width: 10),
                Text(
                  entry.value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected
                        ? AppColors.primary01
                        : AppColors.neutrals02,
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.check, size: 16, color: AppColors.primary01),
                ],
              ],
            ),
          );
        }).toList();
      },
      // 👇 this is what the user taps — the styled "button" look
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.primary01.withOpacity(0.35)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary01.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 8),
            Text(
              _labels[value] ?? "All",
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.neutrals02,
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.primary01,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
