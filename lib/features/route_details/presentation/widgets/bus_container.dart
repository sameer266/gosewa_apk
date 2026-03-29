import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/widgets/bus_features_widget.dart';
import 'package:gosewabooking/features/bus/presentation/bloc/bus_seats/bus_seats_bloc.dart';
import 'package:gosewabooking/features/route_details/data/models/route_bus_model.dart';
import 'package:intl/intl.dart';

Widget busContainer(
    BuildContext context, RouteBusModel tripDetail, BusData busDetails) {
  final availableSeats = busDetails.availableSeats ?? 0;
  final totalSeats = busDetails.bus?.totalSeats ?? 0;
  final occupancyRatio =
      totalSeats > 0 ? (totalSeats - availableSeats) / totalSeats : 0.0;
  final priceNum = num.tryParse(busDetails.price ?? '0') ?? 0;

  Color seatColor;
  String seatLabel;
  if (availableSeats == 0) {
    seatColor = AppColor.errorColor;
    seatLabel = 'Full';
  } else if (availableSeats <= 5) {
    seatColor = AppColor.pendingColor;
    seatLabel = '$availableSeats left';
  } else {
    seatColor = AppColor.successColor;
    seatLabel = '$availableSeats seats';
  }

  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: GestureDetector(
      onTap: () {
        context
            .read<BusSeatsBloc>()
            .add(FetchBusSeats(busDetails.id.toString()));
        Navigator.pushNamed(
          context,
          '/busSeats',
          arguments: {
            'source': tripDetail.source,
            'destination': tripDetail.destination,
          },
        );
      },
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header strip ──
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColor.lightPrimary,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Bus number
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: AppColor.primary,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(Icons.directions_bus_rounded,
                            color: AppColor.whiteColor, size: 16),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            busDetails.bus?.busNumber ?? '',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall!
                                .copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColor.primary,
                                ),
                          ),
                          Text(
                            busDetails.bus?.busType ?? 'Bus',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(color: AppColor.primary.withValues(alpha: 0.7)),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Price badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColor.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Rs $priceNum',
                      style: Theme.of(context).textTheme.titleSmall!.copyWith(
                            color: AppColor.whiteColor,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Time route ──
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // Departure
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          busDetails.departureTime != null
                              ? DateFormat('h:mm a')
                                  .format(busDetails.departureTime!)
                              : '--:--',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge!
                              .copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          tripDetail.source ?? '',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall!
                              .copyWith(color: AppColor.lightColor),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // Duration + line
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      children: [
                        Text(
                          busDetails.route?.estimatedTime != null
                              ? '${busDetails.route!.estimatedTime}h'
                              : '',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall!
                              .copyWith(color: AppColor.lightColor),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: 70,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                  height: 1.5,
                                  color: AppColor.borderColor),
                              const Positioned(
                                right: 0,
                                child: Icon(Icons.arrow_forward_ios_rounded,
                                    size: 10, color: AppColor.lightColor),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Arrival
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          busDetails.arrivalTime != null
                              ? DateFormat('h:mm a')
                                  .format(busDetails.arrivalTime!)
                              : '--:--',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge!
                              .copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          tripDetail.destination ?? '',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall!
                              .copyWith(color: AppColor.lightColor),
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Occupancy bar ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: occupancyRatio.toDouble().clamp(0.0, 1.0),
                  minHeight: 5,
                  backgroundColor: AppColor.borderColor,
                  valueColor: AlwaysStoppedAnimation<Color>(seatColor),
                ),
              ),
            ),

            // ── Bus features ──
            if ((busDetails.bus?.features ?? []).isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: BusFeaturesCompactRow(
                  features: busDetails.bus!.features!,
                  maxVisible: 5,
                ),
              ),

            // ── Footer ──
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // // Rating
                  // Row(
                  //   children: [
                  //     const Icon(Icons.star_rounded,
                  //         color: Colors.amber, size: 16),
                  //     const SizedBox(width: 3),
                  //     Text('4.4',
                  //         style: Theme.of(context)
                  //             .textTheme
                  //             .bodySmall!
                  //             .copyWith(
                  //                 fontWeight: FontWeight.w600,
                  //                 color: AppColor.darkColor)),
                  //   ],
                  // ),
                  // SizedBox placeholder for alignment
                  const SizedBox(),

                  // Seat count badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: seatColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.event_seat_rounded,
                            size: 13, color: seatColor),
                        const SizedBox(width: 4),
                        Text(
                          seatLabel,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall!
                              .copyWith(
                                  color: seatColor,
                                  fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),

                  // Book CTA
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 7),
                    decoration: BoxDecoration(
                      color: availableSeats == 0
                          ? AppColor.borderColor
                          : AppColor.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      availableSeats == 0 ? 'Full' : 'Book Now',
                      style: Theme.of(context).textTheme.labelMedium!.copyWith(
                            color: availableSeats == 0
                                ? AppColor.lightColor
                                : AppColor.whiteColor,
                            fontWeight: FontWeight.w700,
                          ),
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
