import 'package:flutter/material.dart';
import 'package:gosewabooking/config/constants/colors.dart';

// Kept for backward compatibility. New booking page uses _EmptyState inline.
class NoBookingsFoundContainer extends StatelessWidget {
  final String bookingStatus;
  const NoBookingsFoundContainer({super.key, required this.bookingStatus});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColor.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.confirmation_num_outlined,
                size: 38,
                color: AppColor.primary.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No ${bookingStatus.toLowerCase()} bookings',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium!
                  .copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              "You don't have any ${bookingStatus.toLowerCase()} trips yet.",
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium!
                  .copyWith(color: AppColor.lightColor),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context, '/root', (r) => false),
              icon: const Icon(Icons.search_rounded, size: 18),
              label: const Text('Find Buses'),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
