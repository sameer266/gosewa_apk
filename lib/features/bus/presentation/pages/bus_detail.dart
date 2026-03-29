import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/constants/images.dart';
import 'package:gosewabooking/core/functions/small_functions.dart';
import 'package:gosewabooking/core/widgets/bus_features_widget.dart';
import 'package:gosewabooking/core/widgets/custom_toast.dart';
import 'package:gosewabooking/core/widgets/loading_card.dart';
import 'package:gosewabooking/core/widgets/no_bus_card.dart';
import 'package:gosewabooking/features/bus/data/models/bus_seats.dart';
import 'package:gosewabooking/features/bus/presentation/bloc/bus_seats/bus_seats_bloc.dart';
import 'package:gosewabooking/features/payment/data/models/request_booking_model.dart';
import 'package:gosewabooking/features/payment/presentation/bloc/payment/payment_bloc.dart';
import 'package:gosewabooking/features/payment/presentation/pages/payment_page.dart';
import 'package:gosewabooking/features/profile/presentation/bloc/bloc/profile_bloc.dart';
import 'package:intl/intl.dart';

class BusDetailPage extends StatefulWidget {
  final String? source;
  final String? destination;
  const BusDetailPage({super.key, this.source, this.destination});

  @override
  State<BusDetailPage> createState() => _BusDetailPageState();
}

class _BusDetailPageState extends State<BusDetailPage> {
  List<String> selectedSeats = [];
  String? _scheduleId;

  @override
  void dispose() {
    // SSE is managed by BusSeatsBloc — it cleans up in bloc.close()
    super.dispose();
  }

  // ─── helpers ───────────────────────────────────────────────────────────────

  /// Header shown while loading or on error
  Widget _minimalHeader({required BuildContext context}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColor.primary, AppColor.primary.withValues(alpha: 0.85)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColor.whiteColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: AppColor.whiteColor, size: 18),
                ),
              ),
            ),
            if (widget.source != null && widget.destination != null) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Text(
                  '${widget.source} → ${widget.destination}',
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        color: AppColor.whiteColor,
                        fontWeight: FontWeight.w700,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ] else
              const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// Rich gradient header with route info + bus info
  Widget _richHeader(BuildContext context, BusSeatsLoaded state) {
    final schedule = state.seatsDetails.busSchedule!;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColor.primary, AppColor.primary.withValues(alpha: 0.82)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back button row
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColor.whiteColor.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: AppColor.whiteColor, size: 18),
                    ),
                  ),
                  // Live refresh indicator
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColor.whiteColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColor.secondary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Live',
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall!
                              .copyWith(
                                color: AppColor.whiteColor,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Route: SRC ──bus── DST
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          getFirstThreeUpper(
                              schedule.route?.source ?? ''),
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(
                                color: AppColor.whiteColor,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                              ),
                        ),
                        Text(
                          schedule.route?.source ?? '',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall!
                              .copyWith(
                                color: AppColor.whiteColor
                                    .withValues(alpha: 0.8),
                              ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: AppColor.whiteColor.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.directions_bus_rounded,
                            color: AppColor.whiteColor, size: 22),
                      ),
                      const SizedBox(height: 4),
                      if (schedule.route?.estimatedTime != null)
                        Text(
                          '${schedule.route!.estimatedTime}h',
                          style:
                              Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: AppColor.whiteColor
                                        .withValues(alpha: 0.7),
                                  ),
                        ),
                    ],
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          getFirstThreeUpper(
                              schedule.route?.destination ?? ''),
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(
                                color: AppColor.whiteColor,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                              ),
                        ),
                        Text(
                          schedule.route?.destination ?? '',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall!
                              .copyWith(
                                color: AppColor.whiteColor
                                    .withValues(alpha: 0.8),
                              ),
                          textAlign: TextAlign.right,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Info pills row
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Row(
                children: [
                  _infoPill(
                    context,
                    Icons.calendar_today_rounded,
                    schedule.departureTime != null
                        ? DateFormat('MMM d, h:mm a')
                            .format(schedule.departureTime!)
                        : '—',
                  ),
                  const SizedBox(width: 8),
                  _infoPill(
                    context,
                    Icons.star_rounded,
                    '4.4',
                    iconColor: Colors.amber,
                  ),
                  const Spacer(),
                  _infoPill(
                    context,
                    Icons.event_seat_rounded,
                    '${schedule.availableSeats ?? 0} left',
                    iconColor: (schedule.availableSeats ?? 0) <= 5
                        ? AppColor.pendingColor
                        : AppColor.secondary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoPill(BuildContext context, IconData icon, String label,
      {Color? iconColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColor.whiteColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 13,
              color: iconColor ?? AppColor.whiteColor.withValues(alpha: 0.9)),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall!.copyWith(
                  color: AppColor.whiteColor,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  // ─── build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundLight,
      body: BlocBuilder<BusSeatsBloc, BusSeatsState>(
        builder: (context, state) {
          // ── Loading ──
          if (state is BusSeatsLoading) {
            return Column(
              children: [
                _minimalHeader(context: context),
                const Expanded(child: LoadingCard()),
              ],
            );
          }

          // ── Error ──
          if (state is! BusSeatsLoaded) {
            return Column(
              children: [
                _minimalHeader(context: context),
                Expanded(
                    child: NoBusCard(displayText: 'Something went wrong.')),
              ],
            );
          }

          // ── Loaded ──
          _scheduleId = state.seatsDetails.busSchedule?.id?.toString();

          // Remove seats booked by someone else during polling
          final allCells = state.seatsDetails.layout?.layoutData
              ?.expand((r) => r)
              .whereType<Map<String, dynamic>>()
              .toList();
          if (allCells != null) {
            final bookedByOther = allCells
                .where((c) => c['status'] != 'available')
                .map((c) => c['seat']?.toString() ?? '')
                .toSet();
            final removed =
                selectedSeats.where(bookedByOther.contains).toList();
            if (removed.isNotEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                setState(
                    () => selectedSeats.removeWhere(bookedByOther.contains));
                CustomToast.show(
                  context: context,
                  type: ToastType.alert,
                  message:
                      'Seat(s) ${removed.join(", ").toUpperCase()} were just booked',
                );
              });
            }
          }

          final schedule = state.seatsDetails.busSchedule!;
          final pricePerSeat =
              double.tryParse(schedule.price ?? '0') ?? 0;
          final totalPrice = selectedSeats.length * pricePerSeat;

          return Column(
            children: [
              // ── Gradient header ──
              _richHeader(context, state),

              // ── Legend strip ──
              Container(
                color: AppColor.whiteColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: _legend(context),
              ),

              // ── Seat map ──
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
                  child: Column(
                    children: [
                      // Bus number + steering
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 14),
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
                            // Bus info row
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColor.lightPrimary,
                                        borderRadius:
                                            BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                          Icons.directions_bus_rounded,
                                          color: AppColor.primary,
                                          size: 18),
                                    ),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          schedule.bus?.busNumber ?? '',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall!
                                              .copyWith(
                                                  fontWeight: FontWeight.w800),
                                        ),
                                        Text(
                                          schedule.bus?.busType ?? 'Bus',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall!
                                              .copyWith(
                                                  color: AppColor.lightColor),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                // Steering wheel
                                SizedBox(
                                  height: 34,
                                  width: 34,
                                  child: SvgPicture.asset(steeringWheelSVG),
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),
                            const Divider(height: 1),
                            const SizedBox(height: 20),

                            // Seat grid
                            _seatGrid(state.seatsDetails.layout!),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Bus amenities
                      if ((schedule.bus?.features ?? []).isNotEmpty)
                        BusFeaturesSection(
                          features: schedule.bus!.features!,
                        ),
                    ],
                  ),
                ),
              ),

              // ── Bottom bar ──
              AnimatedSlide(
                offset:
                    selectedSeats.isEmpty ? const Offset(0, 1) : Offset.zero,
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: selectedSeats.isEmpty ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: _bottomBar(context, state, totalPrice),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ─── Legend ────────────────────────────────────────────────────────────────
  Widget _legend(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendItem(context, AppColor.borderColor, 'Booked'),
        const SizedBox(width: 20),
        _legendItem(context, AppColor.secondary, 'Available'),
        const SizedBox(width: 20),
        _legendItem(context, AppColor.primary, 'Selected',
            border: true),
      ],
    );
  }

  Widget _legendItem(BuildContext context, Color color, String label,
      {bool border = false}) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: border
                ? AppColor.lightPrimary
                : color.withValues(alpha: border ? 0.12 : 1.0),
            borderRadius: BorderRadius.circular(5),
            border: border
                ? Border.all(color: AppColor.primary, width: 2)
                : Border.all(color: color, width: 1.5),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: AppColor.darkColor,
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }

  // ─── Seat Grid ─────────────────────────────────────────────────────────────
  Widget _seatGrid(SeatLayout seatLayout) {
    return Column(
      children: List.generate(seatLayout.layoutData!.length, (rowIdx) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
                seatLayout.layoutData![rowIdx].length, (colIdx) {
              final cell = seatLayout.layoutData![rowIdx][colIdx];

              // Empty cell
              if (cell == 0) return const SizedBox(width: 44, height: 44);

              final layout = LayoutClass.fromJson(cell);

              // Aisle
              if (layout.seat?.toUpperCase() == 'AISLE') {
                return const SizedBox(width: 44, height: 44);
              }

              final isSelected = selectedSeats.contains(layout.seat);
              final isAvailable = layout.status == 'available';

              Color bgColor;
              Color borderColor;
              Color textColor;

              if (isSelected) {
                bgColor = AppColor.lightPrimary;
                borderColor = AppColor.primary;
                textColor = AppColor.primary;
              } else if (isAvailable) {
                bgColor = AppColor.secondary.withValues(alpha: 0.08);
                borderColor = AppColor.secondary;
                textColor = AppColor.secondary;
              } else {
                bgColor = AppColor.borderColor.withValues(alpha: 0.5);
                borderColor = AppColor.borderColor;
                textColor = AppColor.lightColor;
              }

              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isAvailable) {
                      if (isSelected) {
                        selectedSeats.remove(layout.seat);
                      } else {
                        if (selectedSeats.length >= 4) {
                          CustomToast.show(
                            context: context,
                            type: ToastType.alert,
                            message: 'Maximum 4 seats can be selected.',
                          );
                        } else {
                          selectedSeats.add(layout.seat!);
                        }
                      }
                    } else if (isSelected) {
                      selectedSeats.remove(layout.seat);
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: borderColor, width: 1.8),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColor.primary.withValues(alpha: 0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      layout.seat!.toUpperCase(),
                      style:
                          Theme.of(context).textTheme.labelSmall!.copyWith(
                                color: textColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }



  // ─── Passenger details sheet ────────────────────────────────────────────────
  void _showPassengerSheet(BuildContext context, BusSeatsLoaded state, double totalPrice) {
    final schedule = state.seatsDetails.busSchedule!;
    final subRoutes = schedule.route?.subRoutes ?? [];

    // Pre-fill name & phone from logged-in user profile
    final profileState = context.read<ProfileBloc>().state;
    String defaultName = '';
    String defaultPhone = '';
    if (profileState is ProfileLoaded) {
      defaultName = profileState.profile.fullName ?? '';
      defaultPhone = profileState.profile.phone ?? '';
    }

    final nameCtrl = TextEditingController(text: defaultName);
    final phoneCtrl = TextEditingController(text: defaultPhone);
    final formKey = GlobalKey<FormState>();
    String? selectedBoardingPoint;
    final boardingTextCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColor.whiteColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // drag handle
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(
                        color: AppColor.borderColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('Passenger Details',
                      style: Theme.of(context).textTheme.titleMedium!
                          .copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    'Seats: ${selectedSeats.map((s) => s.toUpperCase()).join(", ")}  ·  Rs ${totalPrice.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.bodySmall!
                        .copyWith(color: AppColor.lightColor),
                  ),
                  const SizedBox(height: 20),

                  // Passenger name
                  _sheetField(
                    context,
                    controller: nameCtrl,
                    label: 'Passenger Name',
                    hint: 'Full name',
                    icon: Icons.person_outline_rounded,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                  ),
                  const SizedBox(height: 12),

                  // Phone
                  _sheetField(
                    context,
                    controller: phoneCtrl,
                    label: 'Phone Number',
                    hint: '98XXXXXXXX',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Phone is required';
                      if (v.trim().length < 10) return 'Enter a valid phone number';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // ── Boarding point ──
                  // If backend provided sub-routes → show dropdown
                  // Otherwise → show plain text field
                  if (subRoutes.isNotEmpty)
                    _boardingDropdown(
                      context,
                      source: schedule.route?.source ?? '',
                      subRoutes: subRoutes,
                      selected: selectedBoardingPoint,
                      onChanged: (v) => setSheetState(() => selectedBoardingPoint = v),
                    )
                  else
                    _sheetField(
                      context,
                      controller: boardingTextCtrl,
                      label: 'Boarding Point (optional)',
                      hint: 'e.g. Kalanki, Koteshwor',
                      icon: Icons.location_on_outlined,
                    ),

                  const SizedBox(height: 24),

                  // Confirm button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        if (!formKey.currentState!.validate()) return;
                        Navigator.pop(context);
                        context.read<PaymentBloc>().add(
                              CheckBooking(
                                BookSeatRequestModel(
                                  seats: selectedSeats,
                                  scheduleId: schedule.id.toString(),
                                  passengerName: nameCtrl.text.trim(),
                                  passengerPhone: phoneCtrl.text.trim(),
                                  boardingPoint: selectedBoardingPoint ?? boardingTextCtrl.text.trim(),
                                ),
                              ),
                            );
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const PaymentPage()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Proceed to Payment',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Boarding point dropdown (when sub-routes exist) ──
  Widget _boardingDropdown(
    BuildContext context, {
    required String source,
    required List<String> subRoutes,
    required String? selected,
    required ValueChanged<String?> onChanged,
  }) {
    // Always include the main source as the first boarding option,
    // followed by any intermediate sub-route stops.
    final allPoints = [
      if (source.isNotEmpty) source,
      ...subRoutes,
    ];

    return DropdownButtonFormField<String>(
      value: selected,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Boarding Point (optional)',
        prefixIcon: const Icon(Icons.location_on_outlined,
            size: 20, color: AppColor.lightColor),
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
          borderSide: const BorderSide(color: AppColor.primary, width: 1.8),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      hint: const Text('Select boarding point'),
      items: allPoints
          .map((point) => DropdownMenuItem<String>(
                value: point,
                child: Row(
                  children: [
                    Text(point),
                    if (point == source) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColor.lightPrimary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Origin',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColor.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _sheetField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: AppColor.lightColor),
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
          borderSide: const BorderSide(color: AppColor.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColor.errorColor),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }

  // ─── Bottom bar ────────────────────────────────────────────────────────────
  Widget _bottomBar(
      BuildContext context, BusSeatsLoaded state, double totalPrice) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: AppColor.darkColor.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Selected seats chips
          if (selectedSeats.isNotEmpty)
            SizedBox(
              height: 32,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: selectedSeats.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (ctx, i) => Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColor.lightPrimary,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppColor.primary.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    selectedSeats[i].toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall!.copyWith(
                          color: AppColor.primary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 12),

          Row(
            children: [
              // Price info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${selectedSeats.length} seat${selectedSeats.length > 1 ? 's' : ''} selected',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            color: AppColor.lightColor,
                          ),
                    ),
                    const SizedBox(height: 2),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Rs ${totalPrice.toStringAsFixed(0)}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(
                                  color: AppColor.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          TextSpan(
                            text: '  total',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(color: AppColor.lightColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Continue button → opens passenger sheet
              GestureDetector(
                onTap: () => _showPassengerSheet(context, state, totalPrice),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 28, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColor.primary, Color(0xFF0052CC)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.primary.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Continue',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium!
                            .copyWith(
                              color: AppColor.whiteColor,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded,
                          color: AppColor.whiteColor, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
