import 'package:flutter/material.dart';
import 'package:gosewabooking/core/widgets/safe_image.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_reservations_model.dart';
import 'package:intl/intl.dart';

Widget smallBookingContainer(
    BuildContext context, VehicleReservationModel reservation) {
  final Color statusColor = _statusColor(reservation.status);
  final Color statusBg = _statusBg(reservation.status);

  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 14,
          spreadRadius: 0,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Image banner ──
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: SizedBox(
            height: 140,
            width: double.infinity,
            child: reservation.image != null
                ? SafeImage(
                    image: reservation.image,
                    width: double.infinity,
                    height: 140,
                    fit: BoxFit.cover,
                  )
                : Container(
                    color: AppColor.lightPrimary,
                    child: Center(
                      child: Icon(
                        Icons.directions_car_rounded,
                        size: 48,
                        color: AppColor.primary.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Vehicle number + type + status ──
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reservation.vechicleNumber ?? 'Unknown Vehicle',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium!
                              .copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColor.darkColor,
                              ),
                        ),
                        if (reservation.typeName != null)
                          Text(
                            reservation.typeName!,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(
                                  fontSize: 12,
                                  color: AppColor.lightColor,
                                ),
                          ),
                      ],
                    ),
                  ),
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      (reservation.status ?? 'pending').toUpperCase(),
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
              const SizedBox(height: 12),

              // ── Route row ──
              Row(
                children: [
                  const Icon(Icons.trip_origin_rounded,
                      size: 14, color: AppColor.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      reservation.source ?? '–',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColor.darkColor,
                          ),
                    ),
                  ),
                  Container(
                    height: 1,
                    width: 24,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    color: AppColor.borderColor,
                  ),
                  const Icon(Icons.location_on_rounded,
                      size: 14, color: AppColor.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      reservation.destination ?? '–',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColor.darkColor,
                          ),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // ── Date row ──
              Row(
                children: [
                  _dateChip(
                    context,
                    label: 'Start',
                    date: reservation.startDate != null
                        ? DateFormat('dd MMM yyyy')
                            .format(reservation.startDate!)
                        : '–',
                    icon: Icons.calendar_today_outlined,
                  ),
                  const SizedBox(width: 8),
                  _dateChip(
                    context,
                    label: 'End',
                    date: reservation.endDate != null
                        ? DateFormat('dd MMM yyyy').format(reservation.endDate!)
                        : '–',
                    icon: Icons.event_outlined,
                  ),
                  const SizedBox(width: 8),
                  if (reservation.date != null)
                    _dateChip(
                      context,
                      label: 'Days',
                      date: '${reservation.date}',
                      icon: Icons.timelapse_rounded,
                    ),
                ],
              ),

              const SizedBox(height: 12),
              const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
              const SizedBox(height: 12),

              // ── Price ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Agreed Price',
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                              fontSize: 11,
                              color: AppColor.lightColor,
                            ),
                      ),
                      Text(
                        reservation.agreedPrice != null &&
                                reservation.agreedPrice!.isNotEmpty
                            ? 'Rs. ${reservation.agreedPrice}'
                            : 'Pending',
                        style:
                            Theme.of(context).textTheme.titleMedium!.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: reservation.agreedPrice != null
                                      ? AppColor.primary
                                      : AppColor.lightColor,
                                ),
                      ),
                    ],
                  ),
                  if (reservation.createdAt != null)
                    Text(
                      'Booked ${DateFormat('dd MMM').format(reservation.createdAt!)}',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            fontSize: 11,
                            color: AppColor.lightColor,
                          ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _dateChip(BuildContext context,
    {required String label,
    required String date,
    required IconData icon}) {
  return Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColor.backgroundLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColor.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 11, color: AppColor.lightColor),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                    fontSize: 10,
                    color: AppColor.lightColor,
                    fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            date,
            style: const TextStyle(
                fontSize: 11,
                color: AppColor.darkColor,
                fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    ),
  );
}

Color _statusColor(String? status) {
  switch ((status ?? '').toLowerCase()) {
    case 'booked':
    case 'confirmed':
      return const Color(0xFF16A34A);
    case 'pending':
      return const Color(0xFFF79009);
    case 'cancelled':
      return const Color(0xFFF04438);
    default:
      return AppColor.lightColor;
  }
}

Color _statusBg(String? status) {
  switch ((status ?? '').toLowerCase()) {
    case 'booked':
    case 'confirmed':
      return const Color(0xFFECFDF5);
    case 'pending':
      return const Color(0xFFFFFAEB);
    case 'cancelled':
      return const Color(0xFFFEF3F2);
    default:
      return AppColor.backgroundLight;
  }
}
