import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/constants/images.dart';
import 'package:gosewabooking/core/widgets/custom_toast.dart';
import 'package:gosewabooking/features/bookings/data/models/booking_history.dart';
import 'package:gosewabooking/features/ticket/presentation/widgets/ticket_container.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'dart:typed_data';

class TicketDetailsPage extends StatefulWidget {
  final BookingHistoryModel ticketDetail;
  const TicketDetailsPage({
    super.key,
    required this.ticketDetail,
  });

  @override
  State<TicketDetailsPage> createState() => _TicketDetailsPageState();
}

class _TicketDetailsPageState extends State<TicketDetailsPage> {
  double _rating = 0;
  bool _isSaving = false;

  // ScreenshotController captures the QR card as an image
  final ScreenshotController _screenshotController = ScreenshotController();

  Future<void> _saveTicketToGallery() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      // Request storage permission on Android
      final status = await Permission.storage.request();
      // On Android 13+ photos permission is used instead
      final photosStatus = await Permission.photos.request();

      if (status.isDenied && photosStatus.isDenied) {
        if (mounted) {
          CustomToast.show(
            context: context,
            type: ToastType.error,
            message: 'Storage permission denied. Please allow in settings.',
          );
        }
        return;
      }

      // Capture the ticket widget as PNG bytes
      final Uint8List? imageBytes = await _screenshotController.capture(
        pixelRatio: 3.0, // high resolution
      );

      if (imageBytes == null) {
        if (mounted) {
          CustomToast.show(
            context: context,
            type: ToastType.error,
            message: 'Failed to capture ticket image.',
          );
        }
        return;
      }

      // Save to gallery
      final result = await ImageGallerySaverPlus.saveImage(
        imageBytes,
        quality: 100,
        name: 'gosewa_ticket_${widget.ticketDetail.id}',
      );

      if (mounted) {
        final bool saved = result['isSuccess'] == true ||
            result['filePath'] != null;
        CustomToast.show(
          context: context,
          type: saved ? ToastType.success : ToastType.error,
          message: saved
              ? 'Ticket saved to gallery!'
              : 'Could not save ticket. Try again.',
        );
      }
    } catch (e) {
      if (mounted) {
        CustomToast.show(
          context: context,
          type: ToastType.error,
          message: 'Error saving ticket: ${e.toString()}',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundLight,
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: AppColor.primary,
      ),
      body: Column(
        children: [
          SizedBox(
            height: 70,
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  height: 70,
                  width: 90,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Center(
                      child: Icon(Icons.arrow_back_ios, color: AppColor.primary),
                    ),
                  ),
                ),
                Center(
                  child: Text(
                    "Ticket Details",
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColor.primary,
                        ),
                  ),
                ),
                SizedBox(
                  height: 70,
                  width: 90,
                  child: IconButton(
                    onPressed: _saveTicketToGallery,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: AppColor.primary),
                          )
                        : const Icon(Icons.download_rounded,
                            color: AppColor.primary),
                    tooltip: 'Save ticket to gallery',
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                // ── Ticket card (wrapped in Screenshot for capture) ──
                Screenshot(
                  controller: _screenshotController,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Center(
                      child: ClipPath(
                        clipper: TicketClipper(
                            notchStartFactor: 0.7, notchEndFactor: 0.8),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 30, vertical: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Title & Bus Type
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SizedBox(
                                      height: 40,
                                      child: Image.asset(logoImage)),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.ticketDetail.schedule?.bus
                                                ?.busNumber ??
                                            '',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium!
                                            .copyWith(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        widget.ticketDetail.schedule?.bus
                                                ?.busType ??
                                            '',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium!
                                            .copyWith(
                                                color: AppColor.semiPrimary),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              // Route Info
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.ticketDetail.schedule?.route
                                                ?.source ??
                                            '',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium!
                                            .copyWith(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        DateFormat("MMM d, h:mm a").format(
                                            widget.ticketDetail.schedule!
                                                .departureTime!),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium!
                                            .copyWith(
                                                color: AppColor.semiPrimary),
                                      ),
                                    ],
                                  ),
                                  const Icon(Icons.directions_bus,
                                      size: 32, color: AppColor.primary),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        widget.ticketDetail.schedule?.route
                                                ?.destination ??
                                            '',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium!
                                            .copyWith(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        DateFormat("MMM d, h:mm a").format(widget
                                            .ticketDetail
                                            .schedule!
                                            .arrivalTime!),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium!
                                            .copyWith(
                                                color: AppColor.semiPrimary),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Divider(),
                              const SizedBox(height: 8),

                              // Passenger Details
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text("Passengers",
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(
                                                  color:
                                                      AppColor.semiPrimary)),
                                      const SizedBox(height: 4),
                                      Text(
                                          "${widget.ticketDetail.seat?.length}",
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall!
                                              .copyWith(
                                                  fontWeight:
                                                      FontWeight.bold)),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text("Seat No.",
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(
                                                  color:
                                                      AppColor.semiPrimary)),
                                      const SizedBox(height: 4),
                                      Text(
                                          widget.ticketDetail.seat!
                                              .join(", ")
                                              .toUpperCase(),
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall!
                                              .copyWith(
                                                  fontWeight:
                                                      FontWeight.bold)),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text("Ticket No.",
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(
                                                  color:
                                                      AppColor.semiPrimary)),
                                      const SizedBox(height: 4),
                                      Text(
                                          widget.ticketDetail.id
                                                  ?.toString() ??
                                              '—',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall!
                                              .copyWith(
                                                  fontWeight:
                                                      FontWeight.bold)),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text("Ticket Fare",
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(
                                                  color:
                                                      AppColor.semiPrimary)),
                                      const SizedBox(height: 4),
                                      Text(
                                          "Rs ${widget.ticketDetail.schedule?.price}/-",
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall!
                                              .copyWith(
                                                  fontWeight:
                                                      FontWeight.bold)),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text("Rest Stops",
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(
                                                  color:
                                                      AppColor.semiPrimary)),
                                      const SizedBox(height: 4),
                                      Text("1 Stop",
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall!
                                              .copyWith(
                                                  fontWeight:
                                                      FontWeight.bold)),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Divider(),
                              const SizedBox(height: 8),

                              // Payment & Ticket status
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Row(
                                    children: [
                                      Column(
                                        children: [
                                          Text("Payment Status",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: AppColor
                                                          .semiPrimary)),
                                          Text("PAID",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium!
                                                  .copyWith(
                                                      fontSize: 18,
                                                      color: AppColor.primary,
                                                      fontWeight:
                                                          FontWeight.bold)),
                                          const SizedBox(height: 10),
                                        ],
                                      ),
                                      const SizedBox(width: 10),
                                      InkWell(
                                        onTap: () {},
                                        child: const Icon(
                                            Icons.system_security_update,
                                            color: AppColor.secondary,
                                            size: 32),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    children: [
                                      Text("Ticket Status",
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      AppColor.semiPrimary)),
                                      Text(
                                          widget.ticketDetail.bookingStatus ??
                                              '',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(
                                                  fontSize: 18,
                                                  color: AppColor.primary,
                                                  fontWeight:
                                                      FontWeight.bold)),
                                      const SizedBox(height: 10),
                                    ],
                                  ),
                                ],
                              ),

                              // ── QR code inside the captured screenshot ──
                              const Divider(),
                              const SizedBox(height: 8),
                              Center(
                                child: Column(
                                  children: [
                                    Text(
                                      'Scan to Verify',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall!
                                          .copyWith(
                                              fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 10),
                                    QrImageView(
                                      data:
                                          '${ApiConfig.baseUrl}/verify-ticket/${widget.ticketDetail.id ?? 0}/',
                                      version: QrVersions.auto,
                                      size: 140,
                                      errorCorrectionLevel: QrErrorCorrectLevel.H,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Booking #${widget.ticketDetail.id ?? ''}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall!
                                          .copyWith(
                                              color: AppColor.semiPrimary),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Save to gallery button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: SizedBox(
                    height: 48,
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _saveTicketToGallery,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white),
                            )
                          : const Icon(Icons.download_rounded),
                      label: Text(
                          _isSaving ? 'Saving...' : 'Save Ticket to Gallery'),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Rate this trip
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 30, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rate this trip',
                        style:
                            Theme.of(context).textTheme.titleMedium!.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 10),
                      RatingBar.builder(
                        initialRating: _rating,
                        minRating: 1,
                        direction: Axis.horizontal,
                        allowHalfRating: true,
                        itemCount: 5,
                        itemPadding:
                            const EdgeInsets.symmetric(horizontal: 4.0),
                        itemBuilder: (context, _) => const Icon(Icons.star,
                            color: AppColor.pendingColor),
                        onRatingUpdate: (rating) {
                          setState(() => _rating = rating);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
