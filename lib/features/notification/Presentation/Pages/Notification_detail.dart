import 'package:flutter/material.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/features/notification/data/models/notification_model.dart';
import 'package:intl/intl.dart';

class NotificationDetailPage extends StatelessWidget {
  final NotificationDataModel notification;

  const NotificationDetailPage({super.key, required this.notification});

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
          'Notification',
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColor.darkColor,
              ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColor.borderColor),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Icon + type header ──
            Center(
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColor.lightPrimary,
                    ),
                    child: Icon(
                      _iconForTitle(notification.title),
                      color: AppColor.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColor.lightPrimary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'System Notification',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColor.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Card ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColor.whiteColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColor.borderColor),
                boxShadow: [
                  BoxShadow(
                    color: AppColor.darkColor.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    notification.title ?? '',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColor.darkColor,
                        ),
                  ),
                  const SizedBox(height: 8),

                  // Date
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded,
                          size: 14, color: AppColor.lightColor),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('dd MMM yyyy, hh:mm a').format(
                            notification.createdAt ?? DateTime.now()),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColor.lightColor,
                        ),
                      ),
                    ],
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Divider(
                        height: 1, thickness: 1, color: AppColor.borderColor),
                  ),

                  // Message
                  Text(
                    notification.message ?? '',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColor.darkColor,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Read status badge ──
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: (notification.isRead ?? false)
                    ? AppColor.successColor.withValues(alpha: 0.08)
                    : AppColor.pendingColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: (notification.isRead ?? false)
                      ? AppColor.successColor.withValues(alpha: 0.3)
                      : AppColor.pendingColor.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    (notification.isRead ?? false)
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 16,
                    color: (notification.isRead ?? false)
                        ? AppColor.successColor
                        : AppColor.pendingColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    (notification.isRead ?? false) ? 'Read' : 'Unread',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: (notification.isRead ?? false)
                          ? AppColor.successColor
                          : AppColor.pendingColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForTitle(String? title) {
    final t = (title ?? '').toLowerCase();
    if (t.contains('book') || t.contains('ticket'))
      return Icons.confirmation_number_rounded;
    if (t.contains('pay') || t.contains('payment'))
      return Icons.payment_rounded;
    if (t.contains('cancel')) return Icons.cancel_rounded;
    if (t.contains('promo') || t.contains('offer'))
      return Icons.local_offer_rounded;
    return Icons.notifications_rounded;
  }
}
