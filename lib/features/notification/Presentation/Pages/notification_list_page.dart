import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/features/notification/Presentation/Pages/notification_detail.dart';
import 'package:gosewabooking/features/notification/Presentation/bloc/notification_bloc.dart';
import 'package:gosewabooking/features/notification/data/models/notification_model.dart';

class NewNotificationListPage extends StatefulWidget {
  const NewNotificationListPage({super.key});

  @override
  State<NewNotificationListPage> createState() =>
      _NewNotificationListPageState();
}

class _NewNotificationListPageState extends State<NewNotificationListPage> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationBloc>().add(const FetchNotificationList());
  }

  Future<void> _onRefresh() async {
    context.read<NotificationBloc>().add(const FetchNotificationList());
    await context.read<NotificationBloc>().stream.firstWhere(
        (s) => s is NotificationLoaded || s is NotificationError);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColor.whiteColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_rounded,
              color: AppColor.primary, size: 20),
        ),
        title: Text(
          'Notifications',
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColor.darkColor,
              ),
        ),
        centerTitle: true,
        actions: [
          BlocBuilder<NotificationBloc, NotificationState>(
            builder: (context, state) {
              if (state is NotificationLoaded &&
                  state.notificationList.any((n) => !(n.isRead ?? false))) {
                return TextButton(
                  onPressed: () => context
                      .read<NotificationBloc>()
                      .add(const MarkAllNotificationsAsRead()),
                  child: Text(
                    'Read all',
                    style: TextStyle(
                      color: AppColor.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColor.borderColor),
        ),
      ),
      body: BlocBuilder<NotificationBloc, NotificationState>(
        builder: (context, state) {
          if (state is NotificationLoading) {
            return _buildShimmer();
          }

          if (state is NotificationError || state is NoInternetAccess) {
            return _buildEmpty(
              icon: state is NoInternetAccess
                  ? Icons.wifi_off_rounded
                  : Icons.error_outline_rounded,
              message: state is NoInternetAccess
                  ? 'No internet connection'
                  : 'Failed to load notifications',
              onRetry: () => context
                  .read<NotificationBloc>()
                  .add(const FetchNotificationList()),
            );
          }

          if (state is NotificationLoaded) {
            final notifications = state.notificationList;
            if (notifications.isEmpty) {
              return _buildEmpty(
                icon: Icons.notifications_off_outlined,
                message: 'No notifications yet',
              );
            }

            final unread = notifications.where((n) => !(n.isRead ?? false)).toList();
            final read = notifications.where((n) => n.isRead ?? false).toList();

            return RefreshIndicator(
              color: AppColor.primary,
              onRefresh: _onRefresh,
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  if (unread.isNotEmpty) ...[
                    _sectionHeader('New', unread.length),
                    ...unread.map((n) => _NotificationCard(
                          notification: n,
                          onTap: () => _openDetail(context, n),
                        )),
                    const SizedBox(height: 8),
                  ],
                  if (read.isNotEmpty) ...[
                    _sectionHeader('Earlier', null),
                    ...read.map((n) => _NotificationCard(
                          notification: n,
                          onTap: () => _openDetail(context, n),
                        )),
                  ],
                ],
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  void _openDetail(BuildContext context, NotificationDataModel n) {
    if (!(n.isRead ?? false)) {
      context
          .read<NotificationBloc>()
          .add(MarkNotificationAsRead(n.id ?? 0));
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NotificationDetailPage(notification: n),
      ),
    );
  }

  Widget _sectionHeader(String title, int? count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
      child: Row(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColor.lightColor,
              letterSpacing: 0.8,
            ),
          ),
          if (count != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: AppColor.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  color: AppColor.whiteColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: 6,
      itemBuilder: (_, __) => _ShimmerTile(),
    );
  }

  Widget _buildEmpty({
    required IconData icon,
    required String message,
    VoidCallback? onRetry,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColor.lightPrimary,
            ),
            child: Icon(icon, color: AppColor.primary, size: 32),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColor.darkColor,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: onRetry,
              child: Text('Try again',
                  style: TextStyle(color: AppColor.primary)),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Notification Card ─────────────────────────────────────────────────────────

class _NotificationCard extends StatelessWidget {
  final NotificationDataModel notification;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isUnread = !(notification.isRead ?? false);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: isUnread
              ? AppColor.primary.withValues(alpha: 0.05)
              : AppColor.whiteColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isUnread ? AppColor.primary.withValues(alpha: 0.2) : AppColor.borderColor,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColor.darkColor.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon badge
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isUnread
                      ? AppColor.primary
                      : AppColor.lightPrimary,
                ),
                child: Icon(
                  _iconForTitle(notification.title),
                  color: isUnread ? AppColor.whiteColor : AppColor.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title ?? '',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isUnread
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: AppColor.darkColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatTime(notification.createdAt),
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColor.lightColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message ?? '',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColor.lightColor,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (isUnread) ...[
                const SizedBox(width: 8),
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColor.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconForTitle(String? title) {
    final t = (title ?? '').toLowerCase();
    if (t.contains('book') || t.contains('ticket')) return Icons.confirmation_number_rounded;
    if (t.contains('pay') || t.contains('payment')) return Icons.payment_rounded;
    if (t.contains('cancel')) return Icons.cancel_rounded;
    if (t.contains('promo') || t.contains('offer')) return Icons.local_offer_rounded;
    return Icons.notifications_rounded;
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '';
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inDays > 7) return '${time.day}/${time.month}/${time.year}';
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}

// ── Shimmer placeholder ───────────────────────────────────────────────────────

class _ShimmerTile extends StatefulWidget {
  @override
  State<_ShimmerTile> createState() => _ShimmerTileState();
}

class _ShimmerTileState extends State<_ShimmerTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
    _anim = Tween<double>(begin: -1.5, end: 1.5)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColor.borderColor),
        ),
        child: Row(
          children: [
            _shimmerBox(42, 42, circle: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _shimmerBox(12, double.infinity),
                  const SizedBox(height: 8),
                  _shimmerBox(10, 200),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shimmerBox(double h, double w, {bool circle = false}) {
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        colors: [
          AppColor.borderColor,
          AppColor.borderColor.withValues(alpha: 0.3),
          AppColor.borderColor,
        ],
        stops: [
          (_anim.value - 0.5).clamp(0.0, 1.0),
          _anim.value.clamp(0.0, 1.0),
          (_anim.value + 0.5).clamp(0.0, 1.0),
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(bounds),
      child: Container(
        height: h,
        width: w,
        decoration: BoxDecoration(
          color: AppColor.borderColor,
          borderRadius:
              circle ? BorderRadius.circular(100) : BorderRadius.circular(6),
        ),
      ),
    );
  }
}
