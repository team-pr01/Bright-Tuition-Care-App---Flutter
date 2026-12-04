import 'package:btcclient/core/config/theme.dart';
import 'package:btcclient/core/utils/date_formatter.dart';
import 'package:btcclient/core/widgets/navbar/common_appbar.dart';
import 'package:btcclient/features/notifications/data/notification_model.dart';
import 'package:btcclient/features/notifications/presentations/provider/notification_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

// ============================================================
// TITLE COLOR CODING CONSTANTS
// ============================================================

const List<String> PURPLE_TITLES = [
  "Viewed Your CV!",
  "Appointed!",
  "Confirmation Letter",
  "Verified!",
  "Verification Request!",
  "Profile Verification Code"
];

const List<String> GREEN_TITLES = [
  "Shortlisted!",
  "Tuition Job Confirmed!",
  "Platform Charge Received!",
  "Appointed Tutor!",
  "Confirmed Tutor!",
];

const List<String> RED_TITLES = ["Rejected!", "Cancelled!", "Cancelled Tutor!"];

const List<String> BLUE_TITLES = [
  "Invoice for Platform Charge",
  "Invoice for Verification Charge",
  "Verification Charge Received!",
  "Approved Your Tutor Request!",
  "Shortlisted Tutor!",
  "🎉 Happy Birthday! 🎂"
];

Color getTitleTextColor(String title) {
  if (PURPLE_TITLES.contains(title)) return const Color(0xFF6B21A8);
  if (GREEN_TITLES.contains(title)) return const Color(0xFF15803D);
  if (RED_TITLES.contains(title)) return const Color(0xFFFB2C36);
  if (BLUE_TITLES.contains(title)) return const Color(0xFF096DB5);
  return const Color(0xFF364153); // default
}

// ============================================================
// SCREEN
// ============================================================

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      ref.read(notificationNotifierProvider.notifier).loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationNotifierProvider);

    return Scaffold(
      appBar: const CommonAppBar(title: "Notifications"),
      body: Builder(
        builder: (_) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  state.error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            );
          }

          if (state.isEmpty) {
            return const _EmptyNotificationView();
          }

          return RefreshIndicator(
            onRefresh: () {
              return ref.read(notificationNotifierProvider.notifier).refresh();
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(8),
              itemCount: state.notifications.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final notification = state.notifications[index];

                return _NotificationTile(
                  notification: notification,
                  onTap: () {
                    ref
                        .read(notificationNotifierProvider.notifier)
                        .onNotificationTap(notification);
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ============================================================
// EMPTY NOTIFICATION VIEW
// ============================================================

class _EmptyNotificationView extends StatelessWidget {
  const _EmptyNotificationView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.primary03,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                size: 36,
                color: AppColors.primary01,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              "No Notifications",
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              " You have no notifications at the moment. Check back later for updates and alerts.",
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.neutrals03),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// NOTIFICATION TILE
// ============================================================

class _NotificationTile extends StatefulWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const _NotificationTile({required this.notification, required this.onTap});

  @override
  State<_NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends State<_NotificationTile> {
  bool _isExpanded = false;

  // ==========================================================
  // ICON
  // ==========================================================

  String get _iconPath {
    switch (widget.notification.type) {
      case 'new_job_alert':
        return 'assets/icons/navigations/job-board.svg';
      case 'job_details':
        return 'assets/icons/navigations/job-board.svg';
      case 'application_details':
        return 'assets/icons/navigations/applied.svg';
      case 'tutor_important_guidelines':
        return 'assets/icons/navigations/question-mark.svg';
      case 'tutor_profile':
        return 'assets/icons/navigations/user-circle.svg';
      case 'invoice_details':
        return 'assets/icons/navigations/invoice.svg';
      case 'profile_verification':
        return 'assets/icons/visual/tick.svg';
      default:
        return 'assets/icons/operations/notification.svg';
    }
  }

  // ==========================================================
  // MESSAGE BUILDER (inline "Read more" on line 3)
  // ==========================================================

  Widget _buildMessage(String message, TextStyle baseStyle) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final direction = Directionality.of(context);

        final linkStyle = baseStyle.copyWith(
          color: AppColors.primary01,
          fontWeight: FontWeight.w600,
          fontSize:12
        );

        // Measure full message at actual width
        final fullPainter = TextPainter(
          text: TextSpan(text: message, style: baseStyle),
          maxLines: 3,
          textDirection: direction,
        )..layout(maxWidth: constraints.maxWidth);

        final bool isOverflowing = fullPainter.didExceedMaxLines;

        // ---- Short message OR expanded: plain text ----
        if (_isExpanded || !isOverflowing) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: baseStyle,
              ),
              if (_isExpanded && isOverflowing)
                GestureDetector(
                  onTap: () => setState(() => _isExpanded = false),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('Read less', style: linkStyle),
                  ),
                ),
            ],
          );
        }

        // ---- Collapsed + overflowing: 3 lines ending with "… Read more" ----
        // Binary search for the longest prefix that fits within 3 lines
        // together with the trailing "… Read more".
        int low = 0;
        int high = message.length;
        while (low < high) {
          final mid = (low + high + 1) ~/ 2;
          final tp = TextPainter(
            text: TextSpan(
              text: '${message.substring(0, mid)}… Read more',
              style: baseStyle,
            ),
            maxLines: 3,
            textDirection: direction,
          )..layout(maxWidth: constraints.maxWidth);

          if (tp.didExceedMaxLines) {
            high = mid - 1;
          } else {
            low = mid;
          }
        }
        final visible = message.substring(0, low).trimRight();

        return RichText(
          maxLines: 3,
          text: TextSpan(
            style: baseStyle,
            children: [
              TextSpan(text: '$visible… '),
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: GestureDetector(
                  onTap: () => setState(() => _isExpanded = true),
                  child: Text('Read more', style: linkStyle),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final bool isUnread = !widget.notification.isRead;
    final titleColor = getTitleTextColor(widget.notification.title);
    final message = widget.notification.message;

    final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.neutrals03,
          height: 1.35,
        ) ??
        const TextStyle();

    debugPrint(widget.notification.toString());

    return Material(
      color: isUnread ? AppColors.primary03 : AppColors.neutrals01,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==================================================
              // ICON + UNREAD INDICATOR
              // ==================================================
              SizedBox(
                width: 38,
                height: 38,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: titleColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(AppRadius.medium),
                        border: Border.all(
                          color: titleColor.withOpacity(0.1),
                          width: 1.5,
                        ),
                      ),
                      child: SvgPicture.asset(
                        _iconPath,
                        width: 16,
                        height: 16,
                        colorFilter: ColorFilter.mode(
                          titleColor,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    if (isUnread)
                      Positioned(
                        top: -3,
                        left: -3,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 244, 213, 161),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color.fromARGB(
                                  255,
                                  241,
                                  216,
                                  174,
                                ).withOpacity(0.45),
                                blurRadius: 7,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(width: AppSpacing.md),

              // ==================================================
              // CONTENT
              // ==================================================
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TITLE
                    Text(
                      widget.notification.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight:
                                isUnread ? FontWeight.w700 : FontWeight.w500,
                            color: titleColor,
                          ),
                    ),

                    const SizedBox(height: 5),

                    // MESSAGE with inline "Read more" / "Read less"
                    _buildMessage(message, textStyle),

                    const SizedBox(height: 9),

                    // DATE
                    Text(
                      DateFormatter.formatNotificationTime(
                        widget.notification.createdAt.toString(),
                      ),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.neutrals03,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}