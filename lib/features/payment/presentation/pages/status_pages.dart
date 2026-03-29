import 'package:flutter/material.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/widgets/custom_toast.dart';
import 'package:gosewabooking/features/payment/data/models/data_for_payment.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'dart:typed_data';

class BookingConfirmationPage extends StatefulWidget {
  final DataForPayment bookingData;
  const BookingConfirmationPage({super.key, required this.bookingData});

  @override
  State<BookingConfirmationPage> createState() =>
      _BookingConfirmationPageState();
}

class _BookingConfirmationPageState extends State<BookingConfirmationPage> {
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isSaving = false;

  Future<void> _saveToGallery() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      await Permission.storage.request();
      await Permission.photos.request();

      final Uint8List? imageBytes = await _screenshotController.capture(
        pixelRatio: 3.0,
      );

      if (imageBytes == null) {
        if (mounted) {
          CustomToast.show(
              context: context,
              type: ToastType.error,
              message: 'Failed to capture ticket.');
        }
        return;
      }

      final result = await ImageGallerySaverPlus.saveImage(
        imageBytes,
        quality: 100,
        name: 'gosewa_ticket_${widget.bookingData.bookingId}',
      );

      if (mounted) {
        final bool saved =
            result['isSuccess'] == true || result['filePath'] != null;
        CustomToast.show(
          context: context,
          type: saved ? ToastType.success : ToastType.error,
          message: saved
              ? 'Ticket saved to gallery!'
              : 'Could not save. Try again.',
        );
      }
    } catch (e) {
      if (mounted) {
        CustomToast.show(
            context: context,
            type: ToastType.error,
            message: 'Error: ${e.toString()}');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // Success header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28),
              color: AppColor.primary,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.2),
                    ),
                    child: const Icon(Icons.check_circle,
                        color: Colors.white, size: 48),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Booking Confirmed!',
                    style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your ticket has been booked successfully',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium!
                        .copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Booking reference
                    _infoCard(context, [
                      _row(context, 'Booking Reference',
                          '#${widget.bookingData.bookingId ?? 'N/A'}',
                          highlight: true),
                      _row(
                          context,
                          'Status',
                          widget.bookingData.bookingStatus?.toUpperCase() ??
                              'BOOKED'),
                    ]),
                    const SizedBox(height: 12),

                    _sectionTitle(context, 'Trip Details'),
                    _infoCard(context, [
                      _row(
                          context,
                          'Route',
                          '${widget.bookingData.source ?? ''} → ${widget.bookingData.destination ?? ''}'),
                      _row(context, 'Bus', widget.bookingData.busNumber ?? ''),
                      if (widget.bookingData.bookedAt != null)
                        _row(
                            context,
                            'Date',
                            DateFormat('MMMM d, yyyy')
                                .format(widget.bookingData.bookedAt!)),
                    ]),
                    const SizedBox(height: 12),

                    _sectionTitle(context, 'Seat Details'),
                    _infoCard(context, [
                      _row(
                          context,
                          'Seat Number(s)',
                          (widget.bookingData.seat?.join(', ') ?? '')
                              .toUpperCase()),
                      _row(context, 'Number of Seats',
                          '${widget.bookingData.totalSeat ?? 0}'),
                    ]),
                    const SizedBox(height: 12),

                    _sectionTitle(context, 'Payment'),
                    _infoCard(context, [
                      _row(
                          context,
                          'Fare per Seat',
                          'Rs. ${widget.bookingData.pricePerSeat?.toStringAsFixed(0) ?? 0}'),
                      const Divider(),
                      _row(
                          context,
                          'Total Paid',
                          'Rs. ${widget.bookingData.totalPrice?.toStringAsFixed(0) ?? 0}',
                          highlight: true),
                    ]),
                    const SizedBox(height: 12),

                    // ── QR wrapped in Screenshot for saving ──
                    if (widget.bookingData.bookingId != null) ...[
                      _sectionTitle(context, 'Ticket QR Code'),
                      Screenshot(
                        controller: _screenshotController,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColor.borderColor),
                          ),
                          child: Column(
                            children: [
                              QrImageView(
                                data:
                                    'GOSEWA:BOOKING:${widget.bookingData.bookingId}',
                                version: QrVersions.auto,
                                size: 160,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Booking #${widget.bookingData.bookingId}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall!
                                    .copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppColor.darkColor),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Show this to the bus operator',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall!
                                    .copyWith(color: AppColor.lightColor),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Save QR button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _saveToGallery,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.download_rounded),
                          label: Text(
                              _isSaving ? 'Saving...' : 'Download Ticket'),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pushNamedAndRemoveUntil(
                              context, '/root', (r) => false);
                        },
                        child: const Text('Back to Home'),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(title,
            style: Theme.of(context)
                .textTheme
                .titleSmall!
                .copyWith(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _infoCard(BuildContext context, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.borderColor),
      ),
      child: Column(children: children),
    );
  }

  Widget _row(BuildContext context, String label, String value,
      {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium!
                  .copyWith(color: AppColor.lightColor)),
          Text(value,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontWeight:
                        highlight ? FontWeight.w700 : FontWeight.w500,
                    color:
                        highlight ? AppColor.primary : AppColor.darkColor,
                  )),
        ],
      ),
    );
  }
}
