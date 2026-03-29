import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/core/widgets/safe_image.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_details_model.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/bloc/vehicle_detail/vehicle_detail_bloc.dart';

Widget vehicleSmallContainer(
    BuildContext context, VehicleDetailsModel vehicleData, bool isInteractive) {
  return BlocListener<VehicleDetailBloc, VehicleDetailState>(
    listener: (context, state) {},
    child: GestureDetector(
      onTap: () {
        if (isInteractive) {
          context
              .read<VehicleDetailBloc>()
              .add(FetchVehicleDetail(vehicleData.id));
          Navigator.pushNamed(context, '/vehicleDetail');
        }
      },
      child: Container(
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
          border: Border.all(
            color: isInteractive
                ? Colors.transparent
                : AppColor.primary.withValues(alpha: 0.25),
            width: isInteractive ? 0 : 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image banner ──
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: SizedBox(
                height: 160,
                width: double.infinity,
                child: vehicleData.image != null && vehicleData.image!.isNotEmpty
                    ? SafeImage(
                        image: vehicleData.image,
                        width: double.infinity,
                        height: 160,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        color: AppColor.lightPrimary,
                        child: Center(
                          child: Icon(
                            Icons.directions_car_rounded,
                            size: 56,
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
                  // ── Name + type badge ──
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          vehicleData.name ?? 'Vehicle',
                          style:
                              Theme.of(context).textTheme.titleMedium!.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColor.darkColor,
                                  ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (vehicleData.type != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColor.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            vehicleData.type!,
                            style:
                                Theme.of(context).textTheme.bodySmall!.copyWith(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.primary,
                                    ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  // ── Model ──
                  if (vehicleData.vechicleModel != null)
                    Text(
                      vehicleData.vechicleModel!,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            fontSize: 12,
                            color: AppColor.lightColor,
                          ),
                    ),

                  const SizedBox(height: 10),

                  // ── Info chips row ──
                  Row(
                    children: [
                      _infoChip(
                          context,
                          Icons.event_seat_rounded,
                          '${vehicleData.totalSeats ?? "–"} seats'),
                      const SizedBox(width: 8),
                      if (vehicleData.color != null)
                        _infoChip(
                            context, Icons.circle, vehicleData.color!,
                            iconColor: _colorFromName(vehicleData.color)),
                      const SizedBox(width: 8),
                      if (vehicleData.fuelType != null)
                        _infoChip(
                            context, Icons.local_gas_station_rounded,
                            vehicleData.fuelType!),
                      if (vehicleData.source != null) ...[
                        const SizedBox(width: 8),
                        _infoChip(
                            context, Icons.location_on_rounded, vehicleData.source!),
                      ],
                    ],
                  ),

                  const SizedBox(height: 10),

                  // ── Price + Book Now ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rs. ${vehicleData.priceRange ?? vehicleData.price ?? "–"}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.primary,
                                ),
                          ),
                          Text(
                            'per day',
                            style:
                                Theme.of(context).textTheme.bodySmall!.copyWith(
                                      fontSize: 11,
                                      color: AppColor.lightColor,
                                    ),
                          ),
                        ],
                      ),
                      if (isInteractive)
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(context, '/bookVehicle',
                                arguments: vehicleData);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColor.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Book Now',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium!
                                  .copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                            ),
                          ),
                        ),
                    ],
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

Widget _infoChip(BuildContext context, IconData icon, String label,
    {Color? iconColor}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: AppColor.backgroundLight,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: AppColor.borderColor),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: iconColor ?? AppColor.lightColor),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColor.lightColor),
        ),
      ],
    ),
  );
}

Color _colorFromName(String? name) {
  if (name == null) return AppColor.lightColor;
  switch (name.toLowerCase()) {
    case 'white':
      return Colors.grey.shade400;
    case 'black':
      return Colors.black87;
    case 'red':
      return Colors.red;
    case 'blue':
      return Colors.blue;
    case 'silver':
    case 'grey':
    case 'gray':
      return Colors.grey;
    case 'green':
      return Colors.green;
    case 'yellow':
      return Colors.amber;
    default:
      return AppColor.lightColor;
  }
}
