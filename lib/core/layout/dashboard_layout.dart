import 'package:btcclient/core/config/theme.dart';
import 'package:btcclient/core/services/navigation_service.dart';
import 'package:btcclient/core/widgets/navbar/bottom_navbar.dart';
import 'package:btcclient/core/widgets/snackbar/app_snackbar.dart';
import 'package:btcclient/features/auth/presentation/screens/welcome_screen.dart';
import 'package:btcclient/features/hire_tutor/presentation/provider/post_job_provider.dart';
import 'package:btcclient/features/notifications/presentations/provider/notification_notifier.dart';
import 'package:btcclient/features/notifications/presentations/screens/notification_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:ui';
import 'package:btcclient/core/utils/notification_service.dart';

/// Controls what appears on the right side of the Dashboard AppBar.
///
/// notification -> Notification icon + unread count
/// user         -> User/profile icon
/// none         -> Nothing
enum DashboardAppBarAction { notification, user, none }

class DashboardLayout extends ConsumerStatefulWidget {
  /// Pages used by the dashboard.
  ///
  /// IMPORTANT:
  /// pages.length should normally match navItems.length.
  final List<Widget Function(Function(int, {String? status}), String?)> pages;
  final List<String> pageTitles;

  /// Bottom navigation items.
  final List<BottomNavigationBarItem> navItems;

  /// Drawer builder.
  final Widget Function(Function(int, {String? status})) drawerBuilder;

  /// Index that should be opened when dashboard starts.
  final int initialIndex;
  final DashboardAppBarAction appBarAction;
  final VoidCallback? onUserPressed;
  final Widget? appBarActionWidget;
  final String? role;

  const DashboardLayout({
    super.key,
    required this.pages,
    required this.navItems,
    required this.drawerBuilder,
    this.initialIndex = 0,
    this.pageTitles = const [],
    this.role = "guest",

    /// Default behaviour remains the existing notification icon.
    this.appBarAction = DashboardAppBarAction.notification,

    this.onUserPressed,
    this.appBarActionWidget,
  });

  @override
  ConsumerState<DashboardLayout> createState() => _DashboardLayoutState();
}

class _DashboardLayoutState extends ConsumerState<DashboardLayout> {
  late int currentIndex;
  String? jobStatusFilter;

  /// Used for double-back-to-exit behaviour.
  DateTime? lastBackPressed;

  // =============================================================
  // SAFE INDEX HELPERS
  // =============================================================

  int get safeNavIndex {
    if (widget.navItems.isEmpty) {
      return 0;
    }

    return currentIndex.clamp(0, widget.navItems.length - 1);
  }

  int get safePageIndex {
    if (widget.pages.isEmpty) {
      return 0;
    }

    return currentIndex.clamp(0, widget.pages.length - 1);
  }

  int get safeInitialIndex {
    if (widget.navItems.isEmpty) {
      return 0;
    }

    return widget.initialIndex.clamp(0, widget.navItems.length - 1);
  }

  // =============================================================
  // LIFECYCLE
  // =============================================================

  @override
  void initState() {
    super.initState();
    currentIndex = safeInitialIndex;

    if (widget.appBarAction == DashboardAppBarAction.notification) {
      Future.microtask(() async {
        if (!mounted) return;

        ref.read(notificationNotifierProvider.notifier).loadNotifications();
      });
    }

    NavigationService.registerJobDetailsHandler(_openJobFromNotification);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      NotificationService().processPendingNotification();
    });
  }

  @override
  void dispose() {
    NavigationService.unregisterJobDetailsHandler();
    super.dispose();
  }

  // =============================================================
  // NOTIFICATION JOB NAVIGATION
  // =============================================================

  Future<void> _openJobFromNotification(String jobId) async {
    if (!mounted) return;

    debugPrint('🔔 Dashboard received notification job: $jobId');

    NavigationService.setPendingJob(jobId);

    if (widget.navItems.isEmpty) {
      return;
    }

    debugPrint('➡️ Navigating to Job Board tab 0');

    changeTab(0);
  }

  // =============================================================
  // TAB CHANGE
  // =============================================================

  void changeTab(int index, {String? status ,  bool fromEditJob = false,}) {
    if (!mounted) return;

    if (widget.navItems.isEmpty) {
      return;
    }

    final safeIndex = index.clamp(0, widget.navItems.length - 1);

   if (widget.role == 'guardian' &&
      currentIndex == 1 &&
      safeIndex != 1 &&
      ref.read(postJobProvider).isEdit) {
    ref.read(postJobProvider.notifier).resetForm();
  }
    setState(() {
      currentIndex = safeIndex;
      jobStatusFilter = status;
    });

    debugPrint(
      '📍 Dashboard tab changed: '
      '$index -> $safeIndex',
    );
  }

  // =============================================================
  // APP BAR VISIBILITY
  // =============================================================

  bool get _showAppBar {
    return currentIndex != 4;
  }

  // =============================================================
  // BUILD
  // =============================================================

  @override
  Widget build(BuildContext context) {
    // ===========================================================
    // ONLY WATCH NOTIFICATIONS WHEN NEEDED
    // ===========================================================

    int unreadCount = 0;

    if (widget.appBarAction == DashboardAppBarAction.notification) {
      final notificationState = ref.watch(notificationNotifierProvider);

      unreadCount = notificationState.unreadCount;
    }

    final navIndex = safeNavIndex;

    final hasPages = widget.pages.isNotEmpty;

    final pageIndex = hasPages ? safePageIndex : 0;

    return PopScope(
      canPop: false,

      onPopInvoked: (didPop) async {
        if (didPop) return;

        final defaultIndex = safeInitialIndex;

        // =========================================================
        // GUEST USER
        // =========================================================
        // Guest should NEVER exit the app using the back button.
        // If on another tab, first return to the default tab.
        // If already on default tab, go to WelcomeScreen.
        // =========================================================
        if (widget.role == "guest") {
          if (currentIndex != defaultIndex) {
            setState(() {
              currentIndex = defaultIndex;
              jobStatusFilter = null;
            });

            return;
          }
          // AppSnackbar.show(
          //   context,
          //   "Press back again to go back",
          //   SnackType.natural,
          //   showIcon: false,
          // );
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const WelcomeScreen()),
          );

          return;
        }

        // =========================================================
        // LOGGED-IN USER
        // =========================================================

        if (currentIndex != defaultIndex) {
          setState(() {
            currentIndex = defaultIndex;
            jobStatusFilter = null;
          });

          return;
        }

        // =========================================================
        // DOUBLE BACK TO EXIT
        // =========================================================

        final now = DateTime.now();

        if (lastBackPressed == null ||
            now.difference(lastBackPressed!) > const Duration(seconds: 2)) {
          lastBackPressed = now;

          AppSnackbar.show(
            context,
            "Press back again to exit",
            SnackType.natural,
            showIcon: false,
          );

          return;
        }

        SystemNavigator.pop();
      },
      child: Scaffold(
        drawer: widget.drawerBuilder(changeTab),
        appBar: _showAppBar
            ? PreferredSize(
                preferredSize: const Size.fromHeight(56),
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.neutrals01,
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.neutrals03.withOpacity(0.15),
                            width: 1,
                          ),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(0, 0, 0, 0.20),
                            offset: Offset(0, 1.666),
                            blurRadius: 1.666,
                          ),
                        ],
                      ),
                      child: SafeArea(
                        bottom: false,
                        child: SizedBox(
                          // height: 56,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // =================================================
                              // MENU BUTTON
                              // =================================================
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 0),
                                  child: Builder(
                                    builder: (context) {
                                      return IconButton(
                                        icon: Container(
                                          padding: const EdgeInsets.all(6),

                                          // decoration: BoxDecoration(
                                          //   borderRadius: BorderRadius.circular(30),
                                          //   border: Border.all(
                                          //     color: AppColors.primary03,
                                          //     width: 1,
                                          //   ),
                                          // ),
                                          child: SvgPicture.asset(
                                            "assets/icons/operations/menu.svg",
                                            width: 20,
                                            height: 20,
                                            colorFilter: const ColorFilter.mode(
                                              AppColors.primary01,
                                              BlendMode.srcIn,
                                            ),
                                          ),
                                        ),
                                        onPressed: () {
                                          Scaffold.of(context).openDrawer();
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ),

                              // =================================================
                              // TITLE
                              // =================================================
                              Text(
                                widget.pageTitles.isNotEmpty &&
                                        currentIndex < widget.pageTitles.length
                                    ? widget.pageTitles[currentIndex]
                                    : "",
                                style: AppTextStyles.headlineSmall.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              // =================================================
                              // RIGHT APP BAR ACTION
                              // =================================================
                              Align(
                                alignment: Alignment.centerRight,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: _buildAppBarAction(
                                    unreadCount: unreadCount,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : null,

        body: hasPages
            ? AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),

                child: widget.pages[pageIndex](changeTab, jobStatusFilter),
              )
            : const SizedBox.shrink(),
        bottomNavigationBar: widget.navItems.isEmpty
            ? null
            : AppBottomNavBar(
                currentIndex: navIndex,
                items: widget.navItems,
                onTap: (index) {
                  changeTab(index);
                },
              ),
      ),
    );
  }

  Widget _buildAppBarAction({required int unreadCount}) {
    if (widget.appBarActionWidget != null) {
      return widget.appBarActionWidget!;
    }
    if (widget.appBarAction == DashboardAppBarAction.none) {
      return const SizedBox.shrink();
    }

    if (widget.appBarAction == DashboardAppBarAction.user) {
      return IconButton(
        tooltip: "Profile",

        icon: Container(
          width: 38,
          height: 38,

          // decoration: BoxDecoration(
          //   shape: BoxShape.circle,

          //   border: Border.all(color: AppColors.primary03, width: 1),
          // ),
          child: const Icon(
            Icons.person_outline_rounded,
            size: 22,
            color: AppColors.primary01,
          ),
        ),

        onPressed: widget.onUserPressed,
      );
    }
    return Stack(
      clipBehavior: Clip.none,

      children: [
        IconButton(
          tooltip: "Notifications",

          icon: Container(
            padding: const EdgeInsets.all(6),

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),

              border: Border.all(color: AppColors.primary03, width: 1),
            ),

            child: SvgPicture.asset(
              "assets/icons/operations/notification.svg",
              width: 20,
              height: 20,

              colorFilter: const ColorFilter.mode(
                AppColors.primary01,
                BlendMode.srcIn,
              ),
            ),
          ),

          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationScreen()),
            );
          },
        ),
        if (unreadCount > 0)
          Positioned(
            right: 5,
            top: 5,

            child: Container(
              padding: const EdgeInsets.all(4),

              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),

              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),

              child: Text(
                unreadCount > 99 ? '99+' : '$unreadCount',

                textAlign: TextAlign.center,

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
