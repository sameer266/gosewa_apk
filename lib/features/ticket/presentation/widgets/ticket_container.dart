import 'package:flutter/material.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/functions/small_functions.dart';
import 'package:gosewabooking/core/widgets/custom_toast.dart';
import 'package:gosewabooking/features/bookings/data/models/booking_history.dart';
import 'package:gosewabooking/features/bookings/data/services/review_service.dart';
import 'package:gosewabooking/features/ticket/presentation/pages/ticket_details_page.dart';
import 'package:intl/intl.dart';

Widget ticketContainer(
    BuildContext context, BookingHistoryModel bookingDetail) {
  final status = bookingDetail.bookingStatus ?? 'pending';
  final scheduleStatus = bookingDetail.schedule?.status ?? '';
  final isCompleted =
      status == 'booked' && scheduleStatus == 'finished';

  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TicketDetailsPage(ticketDetail: bookingDetail),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColor.darkColor.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // ── Top section ──
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              child: Column(
                children: [
                  // Bus number + status badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColor.lightPrimary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.directions_bus_rounded,
                                color: AppColor.primary, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bookingDetail.schedule?.bus?.busNumber ?? 'Bus',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall!
                                    .copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '#${bookingDetail.id ?? ''}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall!
                                    .copyWith(color: AppColor.lightColor),
                              ),
                            ],
                          ),
                        ],
                      ),
                      _StatusBadge(
                          status: status, scheduleStatus: scheduleStatus),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Source → Destination
                  Row(
                    children: [
                      // Source
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              getFirstThreeUpper(
                                  bookingDetail.schedule?.route?.source ?? ''),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall!
                                  .copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                    color: AppColor.darkColor,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              bookingDetail.schedule?.route?.source ?? '',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall!
                                  .copyWith(color: AppColor.lightColor),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (bookingDetail.schedule?.departureTime != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  DateFormat('h:mm a').format(
                                      bookingDetail.schedule!.departureTime!),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColor.primary,
                                      ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      // Arrow + duration
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Column(
                          children: [
                            const Icon(Icons.arrow_forward_rounded,
                                color: AppColor.lightColor, size: 20),
                            if (bookingDetail.schedule?.route?.estimatedTime !=
                                null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${bookingDetail.schedule!.route!.estimatedTime}h',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall!
                                      .copyWith(color: AppColor.lightColor),
                                ),
                              ),
                          ],
                        ),
                      ),

                      // Destination
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              getFirstThreeUpper(
                                  bookingDetail.schedule?.route?.destination ??
                                      ''),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall!
                                  .copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                    color: AppColor.darkColor,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              bookingDetail.schedule?.route?.destination ?? '',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall!
                                  .copyWith(color: AppColor.lightColor),
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (bookingDetail.schedule?.arrivalTime != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  DateFormat('h:mm a').format(
                                      bookingDetail.schedule!.arrivalTime!),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColor.darkColor,
                                      ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Dashed divider ──
            _DashedDivider(),

            // ── Bottom info row ──
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _InfoPill(
                    icon: Icons.calendar_today_rounded,
                    label: bookingDetail.schedule?.departureTime != null
                        ? DateFormat('MMM d, yyyy')
                            .format(bookingDetail.schedule!.departureTime!)
                        : '—',
                  ),
                  _InfoPill(
                    icon: Icons.event_seat_rounded,
                    label:
                        '${bookingDetail.seat?.length ?? 0} seat${(bookingDetail.seat?.length ?? 0) > 1 ? 's' : ''}',
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColor.lightPrimary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Rs ${bookingDetail.schedule?.price ?? 0}',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColor.primary,
                          ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Rate Trip button (completed trips only) ──
            if (isCompleted) ...[
              Divider(height: 1, color: AppColor.borderColor),
              _RateTripButton(booking: bookingDetail),
            ],
          ],
        ),
      ),
    ),
  );
}

// ── Rate Trip button with inline review sheet ──
class _RateTripButton extends StatefulWidget {
  final BookingHistoryModel booking;
  const _RateTripButton({required this.booking});

  @override
  State<_RateTripButton> createState() => _RateTripButtonState();
}

class _RateTripButtonState extends State<_RateTripButton> {
  bool _submitted = false;

  void _showReviewSheet(BuildContext context) {
    final busId = widget.booking.schedule?.bus?.id;
    final routeId = widget.booking.schedule?.route?.id;
    final src = widget.booking.schedule?.route?.source ?? '';
    final dst = widget.booking.schedule?.route?.destination ?? '';

    if (busId == null) {
      CustomToast.show(
          context: context,
          type: ToastType.alert,
          message: 'Bus information not available.');
      return;
    }

    int selectedRating = 0;
    final commentCtrl = TextEditingController();
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (sheetCtx, setSheet) => Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColor.whiteColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColor.borderColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColor.lightPrimary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.star_rounded,
                      color: AppColor.primary, size: 28),
                ),
                const SizedBox(height: 14),

                Text(
                  'Rate Your Trip',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium!
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '$src → $dst',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall!
                      .copyWith(color: AppColor.lightColor),
                ),
                const SizedBox(height: 22),

                // Star rating
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    final filled = i < selectedRating;
                    return GestureDetector(
                      onTap: () => setSheet(() => selectedRating = i + 1),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          filled ? Icons.star_rounded : Icons.star_outline_rounded,
                          size: 40,
                          color: filled
                              ? const Color(0xFFFFC107)
                              : AppColor.borderColor,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 6),
                Text(
                  selectedRating == 0
                      ? 'Tap to rate'
                      : ['', 'Poor', 'Fair', 'Good', 'Very Good', 'Excellent'][selectedRating],
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: selectedRating > 0
                          ? AppColor.primary
                          : AppColor.lightColor,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),

                // Comment field
                TextFormField(
                  controller: commentCtrl,
                  maxLines: 3,
                  maxLength: 300,
                  decoration: InputDecoration(
                    hintText: 'Share your experience (optional)',
                    hintStyle: TextStyle(color: AppColor.lightColor, fontSize: 14),
                    filled: true,
                    fillColor: AppColor.backgroundLight,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColor.borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColor.borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: AppColor.primary, width: 1.8),
                    ),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                ),
                const SizedBox(height: 20),

                // Submit button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isSubmitting || selectedRating == 0
                        ? null
                        : () async {
                            setSheet(() => isSubmitting = true);
                            final result = await ReviewService().submitReview(
                              busId: busId,
                              rating: selectedRating,
                              comment: commentCtrl.text.trim(),
                              routeId: routeId,
                            );
                            if (!sheetCtx.mounted) return;
                            Navigator.pop(sheetCtx);
                            result.fold(
                              (err) => CustomToast.show(
                                  context: context,
                                  type: ToastType.alert,
                                  message: err),
                              (_) {
                                setState(() => _submitted = true);
                                CustomToast.show(
                                    context: context,
                                    type: ToastType.success,
                                    message: 'Thanks for your review!');
                              },
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      disabledBackgroundColor:
                          AppColor.borderColor.withValues(alpha: 0.5),
                    ),
                    child: isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5, color: AppColor.whiteColor),
                          )
                        : const Text('Submit Review',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _submitted ? null : () => _showReviewSheet(context),
      borderRadius:
          const BorderRadius.vertical(bottom: Radius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _submitted ? Icons.check_circle_rounded : Icons.star_outline_rounded,
              size: 16,
              color: _submitted ? AppColor.successColor : AppColor.primary,
            ),
            const SizedBox(width: 7),
            Text(
              _submitted ? 'Review Submitted' : 'Rate This Trip',
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color:
                        _submitted ? AppColor.successColor : AppColor.primary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── TicketClipper (shared, used by ticket_details_page) ──
class TicketClipper extends CustomClipper<Path> {
  final double notchStartFactor;
  final double notchEndFactor;

  const TicketClipper(
      {this.notchStartFactor = 0.6, this.notchEndFactor = 0.8});

  @override
  Path getClip(Size size) {
    const radius = 10.0;
    final path = Path();
    path.moveTo(0, radius);
    path.quadraticBezierTo(0, 0, radius, 0);
    path.lineTo(size.width - radius, 0);
    path.quadraticBezierTo(size.width, 0, size.width, radius);
    path.lineTo(size.width, size.height * notchStartFactor);
    path.arcToPoint(
      Offset(size.width, size.height * notchEndFactor),
      radius: const Radius.circular(10),
      clockwise: false,
    );
    path.lineTo(size.width, size.height - radius);
    path.quadraticBezierTo(
        size.width, size.height, size.width - radius, size.height);
    path.lineTo(radius, size.height);
    path.quadraticBezierTo(0, size.height, 0, size.height - radius);
    path.lineTo(0, size.height * notchEndFactor);
    path.arcToPoint(
      Offset(0, size.height * notchStartFactor),
      radius: const Radius.circular(10),
      clockwise: false,
    );
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

// ── Status badge ──
class _StatusBadge extends StatelessWidget {
  final String status;
  final String scheduleStatus;
  const _StatusBadge({required this.status, required this.scheduleStatus});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;
    IconData icon;

    switch (status) {
      case 'booked':
        bg = AppColor.successColor.withValues(alpha: 0.12);
        fg = AppColor.successColor;
        label = 'Confirmed';
        icon = Icons.check_circle_rounded;
        break;
      case 'canceled':
        bg = AppColor.errorColor.withValues(alpha: 0.12);
        fg = AppColor.errorColor;
        label = 'Cancelled';
        icon = Icons.cancel_rounded;
        break;
      default:
        bg = AppColor.pendingColor.withValues(alpha: 0.12);
        fg = AppColor.pendingColor;
        label = 'Pending';
        icon = Icons.schedule_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(label,
              style: Theme.of(context).textTheme.labelSmall!.copyWith(
                  color: fg, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// ── Dashed divider with notches ──
class _DashedDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: const BoxDecoration(
            color: AppColor.backgroundLight,
            shape: BoxShape.circle,
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              const dashW = 6.0;
              const gap = 4.0;
              final count = (constraints.maxWidth / (dashW + gap)).floor();
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  count,
                  (_) => Container(
                    width: dashW,
                    height: 1.5,
                    color: AppColor.borderColor,
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          width: 16,
          height: 16,
          decoration: const BoxDecoration(
            color: AppColor.backgroundLight,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}

// ── Small info pill ──
class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColor.lightColor),
        const SizedBox(width: 5),
        Text(label,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: AppColor.darkColor, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
