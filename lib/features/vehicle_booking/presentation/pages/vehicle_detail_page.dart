import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/core/widgets/safe_image.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/widgets/loading_card.dart';
import 'package:gosewabooking/core/widgets/no_bus_card.dart';
import 'package:gosewabooking/core/widgets/no_internet_card.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_details_model.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/bloc/vehicle_detail/vehicle_detail_bloc.dart';

class VehicleDetailPage extends StatefulWidget {
  const VehicleDetailPage({super.key});

  @override
  State<VehicleDetailPage> createState() => _VehicleDetailPageState();
}

class _VehicleDetailPageState extends State<VehicleDetailPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundLight,
      body: BlocBuilder<VehicleDetailBloc, VehicleDetailState>(
        builder: (context, state) {
          if (state is VehicleDetailLoading) {
            return const LoadingCard();
          }
          if (state is NoInternetAccess) {
            return NoInternetCard(
                displayText: 'Check your internet connection and try again!');
          }
          if (state is VehicleDetailLoaded) {
            return _buildContent(context, state.vehicleData);
          }
          return const NoBusCard(displayText: 'No details found.');
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, VehicleDetailsModel v) {
    return Stack(
      children: [
        // ── Scrollable body ──
        CustomScrollView(
          slivers: [
            // ── Collapsible hero image header ──
            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              backgroundColor: AppColor.primary,
              leading: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColor.whiteColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColor.whiteColor,
                    size: 18,
                  ),
                ),
              ),
              title: Text(
                v.name ?? 'Vehicle Details',
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: AppColor.whiteColor,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Hero image
                    v.image != null && v.image!.isNotEmpty
                        ? SafeImage(
                            image: v.image,
                            width: double.infinity,
                            height: 280,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            color: AppColor.primary.withValues(alpha: 0.15),
                            child: Center(
                              child: Icon(
                                Icons.directions_car_rounded,
                                size: 80,
                                color: AppColor.primary.withValues(alpha: 0.3),
                              ),
                            ),
                          ),
                    // Gradient overlay at bottom
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              AppColor.backgroundLight,
                              AppColor.backgroundLight.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Type badge top-right
                    if (v.type != null)
                      Positioned(
                        top: 56,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColor.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            v.type!,
                            style: const TextStyle(
                              color: AppColor.whiteColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // ── Main content ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Name + price row ──
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                v.name ?? '',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge!
                                    .copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: AppColor.darkColor,
                                      fontSize: 22,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              if (v.vechicleModel != null)
                                Text(
                                  v.vechicleModel!,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith(color: AppColor.lightColor),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColor.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColor.primary.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Rs. ${v.priceRange ?? v.price ?? '—'}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium!
                                    .copyWith(
                                      color: AppColor.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              Text(
                                'per day',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall!
                                    .copyWith(color: AppColor.lightColor),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ── Quick chips row ──
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _quickChip(
                              context,
                              Icons.event_seat_rounded,
                              '${v.totalSeats ?? "–"} Seats'),
                          const SizedBox(width: 8),
                          if (v.fuelType != null)
                            _quickChip(
                                context,
                                Icons.local_gas_station_outlined,
                                v.fuelType!),
                          const SizedBox(width: 8),
                          if (v.color != null)
                            _quickChip(context, Icons.circle, v.color!,
                                iconColor: _colorFromName(v.color)),
                          const SizedBox(width: 8),
                          if (v.source != null)
                            _quickChip(context, Icons.location_on_outlined,
                                v.source!),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── Specifications card ──
                    _sectionTitle(context, 'Specifications',
                        Icons.info_outline_rounded),
                    const SizedBox(height: 10),
                    _card(
                      child: Column(
                        children: [
                          _specRow(context,
                              icon: Icons.airport_shuttle_outlined,
                              label: 'Vehicle Type',
                              value: v.type ?? ''),
                          _divider(),
                          _specRow(context,
                              icon: Icons.confirmation_number_outlined,
                              label: 'Vehicle No.',
                              value: v.vechicleNumber ?? ''),
                          _divider(),
                          _specRow(context,
                              icon: Icons.directions_car_outlined,
                              label: 'Model',
                              value: v.vechicleModel ?? ''),
                          _divider(),
                          _specRow(context,
                              icon: Icons.airline_seat_recline_normal_rounded,
                              label: 'Total Seats',
                              value: '${v.totalSeats ?? "—"}'),
                          _divider(),
                          _specRow(context,
                              icon: Icons.local_gas_station_outlined,
                              label: 'Fuel Type',
                              value: v.fuelType ?? ''),
                          _divider(),
                          _specRow(context,
                              icon: Icons.palette_outlined,
                              label: 'Color',
                              value: v.color ?? ''),
                          if (v.source != null) ...[
                            _divider(),
                            _specRow(context,
                                icon: Icons.location_on_outlined,
                                label: 'Source',
                                value: v.source!),
                          ],
                        ],
                      ),
                    ),


                  ],
                ),
              ),
            ),
          ],
        ),

        // ── Fixed bottom Book button ──
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            decoration: BoxDecoration(
              color: AppColor.whiteColor,
              boxShadow: [
                BoxShadow(
                  color: AppColor.darkColor.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Price summary
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Starting from',
                      style: Theme.of(context).textTheme.labelSmall!.copyWith(
                            color: AppColor.lightColor,
                          ),
                    ),
                    Text(
                      'Rs. ${v.priceRange ?? v.price ?? "—"}',
                      style:
                          Theme.of(context).textTheme.titleMedium!.copyWith(
                                color: AppColor.primary,
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                // Book button
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          '/bookVehicle',
                          arguments: v,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.calendar_month_rounded,
                              color: AppColor.whiteColor, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Book Vehicle',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall!
                                .copyWith(
                                  color: AppColor.whiteColor,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Helpers ──

  Widget _sectionTitle(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColor.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColor.primary, size: 16),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall!.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColor.darkColor,
              ),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColor.darkColor.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _quickChip(BuildContext context, IconData icon, String label,
      {Color? iconColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColor.borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColor.darkColor.withValues(alpha: 0.04),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor ?? AppColor.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall!.copyWith(
                  color: AppColor.darkColor,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  Widget _specRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColor.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColor.primary, size: 15),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: AppColor.lightColor,
                ),
          ),
          const Spacer(),
          Text(
            value.isEmpty ? '—' : value,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColor.darkColor,
                ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Divider(
        height: 12,
        thickness: 1,
        color: AppColor.borderColor,
      );

  Widget _crewTile(
    BuildContext context, {
    required IconData icon,
    required String role,
    required String name,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              role,
              style: Theme.of(context).textTheme.labelSmall!.copyWith(
                    color: AppColor.lightColor,
                    letterSpacing: 0.4,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              name,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColor.darkColor,
                  ),
            ),
          ],
        ),
      ],
    );
  }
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
