import 'package:flutter/material.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_type_model.dart';
import 'package:gosewabooking/core/widgets/safe_image.dart';

Widget vehicleTypeContainer(
    BuildContext context, VehicleTypeModel vehicleType) {
  return SizedBox(
    width: 110,
    height: 130,
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColor.primary.withValues(alpha: 0.07),
            blurRadius: 12,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColor.borderColor.withValues(alpha: 0.6)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ── Full-card image (like vehicle detail hero) ──
            vehicleType.image != null && vehicleType.image!.isNotEmpty
                ? SafeImage(
                    image: vehicleType.image,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Container(
                    color: AppColor.lightPrimary,
                    child: Center(
                      child: Icon(
                        Icons.directions_car_rounded,
                        color: AppColor.primary.withValues(alpha: 0.4),
                        size: 36,
                      ),
                    ),
                  ),

            // ── Gradient overlay at the bottom (same as detail screen) ──
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.65),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // ── Type name label pinned to bottom ──
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding:
                    const EdgeInsets.fromLTRB(7, 0, 7, 7),
                child: Text(
                  vehicleType.typeName ?? '',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
