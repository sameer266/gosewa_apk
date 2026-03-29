import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/widgets/custom_toast.dart';
import 'package:gosewabooking/core/widgets/safe_image.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/book_vehicle_model.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_details_model.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/bloc/book_vehicle/book_vehicle_bloc.dart';
import 'package:intl/intl.dart';

class VehicleBookPage extends StatefulWidget {
  final VehicleDetailsModel vehicleData;
  const VehicleBookPage({super.key, required this.vehicleData});

  @override
  State<VehicleBookPage> createState() => _VehicleBookPageState();
}

class _VehicleBookPageState extends State<VehicleBookPage> {
  int? selectedDays;
  late final TextEditingController _sourceController;
  final TextEditingController _destinationController = TextEditingController();
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    // Pre-fill source from vehicle's registered source before first build
    final initialSource = (widget.vehicleData.source != null &&
            widget.vehicleData.source!.isNotEmpty)
        ? widget.vehicleData.source!
        : '';
    _sourceController = TextEditingController(text: initialSource);
    context.read<BookVehicleBloc>().add(BookInitial());
  }

  @override
  void dispose() {
    _sourceController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColor.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  void _onConfirm() {
    if (selectedDate == null ||
        selectedDays == null ||
        _sourceController.text.trim().isEmpty ||
        _destinationController.text.trim().isEmpty) {
      CustomToast.show(
        context: context,
        type: ToastType.error,
        message: 'Please fill in all fields.',
      );
      return;
    }
    context.read<BookVehicleBloc>().add(
          BookVehicle(
            BookVehicleRequestModel(
              date: DateFormat('yyyy/M/d').format(selectedDate!),
              vehicleId: widget.vehicleData.id,
              days: selectedDays,
              source: _sourceController.text.trim(),
              destination: _destinationController.text.trim(),
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.vehicleData;

    return BlocConsumer<BookVehicleBloc, BookVehicleState>(
      listener: (context, state) {
        if (state is BookVehicleSuccess) {
          CustomToast.show(
            context: context,
            type: ToastType.success,
            message: 'Vehicle booked successfully!',
          );
          Navigator.pushNamedAndRemoveUntil(
              context, '/root', (route) => false);
        } else if (state is BookVehicleError) {
          CustomToast.show(
            context: context,
            type: ToastType.error,
            message: state.errorMessage,
          );
        }
      },
      builder: (context, state) {
        final bool isLoading = state is BookVehicleLoading;

        return Scaffold(
          backgroundColor: AppColor.backgroundLight,
          body: Column(
            children: [
              // ── Gradient header ──
              _buildHeader(context),

              // ── Scrollable content ──
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Vehicle summary card ──
                      _buildVehicleCard(context, v),

                      const SizedBox(height: 20),

                      // ── Trip Details section ──
                      _sectionTitle(context, 'Trip Details',
                          Icons.route_outlined),
                      const SizedBox(height: 12),

                      // From
                      _fieldLabel(context, 'From'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: _sourceController,
                        hint: 'e.g. Kathmandu',
                        icon: Icons.trip_origin_rounded,
                        iconColor: AppColor.primary,
                      ),

                      const SizedBox(height: 14),

                      // To
                      _fieldLabel(context, 'To'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: _destinationController,
                        hint: 'e.g. Pokhara',
                        icon: Icons.location_on_rounded,
                        iconColor: AppColor.errorColor,
                      ),

                      const SizedBox(height: 20),

                      // ── Schedule section ──
                      _sectionTitle(context, 'Schedule',
                          Icons.calendar_today_outlined),
                      const SizedBox(height: 12),

                      // Duration picker
                      _fieldLabel(context, 'Duration (days)'),
                      const SizedBox(height: 6),
                      _buildDaysPicker(context),

                      const SizedBox(height: 14),

                      // Date picker
                      _fieldLabel(context, 'Start Date'),
                      const SizedBox(height: 6),
                      _buildDatePicker(context),

                      const SizedBox(height: 20),

                      // ── Booking summary ──
                      if (selectedDays != null && selectedDate != null)
                        _buildSummaryCard(context, v),

                      const SizedBox(height: 24),

                      // ── Confirm button ──
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _onConfirm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColor.primary,
                            disabledBackgroundColor: AppColor.borderColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: AppColor.whiteColor,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.check_circle_outline_rounded,
                                      color: AppColor.whiteColor,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Confirm Booking',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall!
                                          .copyWith(
                                            color: AppColor.whiteColor,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16,
                                          ),
                                    ),
                                  ],
                                ),
                        ),
                      ),

                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          'Our team will contact you to confirm the details',
                          style:
                              Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: AppColor.lightColor,
                                  ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────────
  // Widgets
  // ─────────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColor.primary, Color(0xFF3385FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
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
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Book Vehicle',
                      style:
                          Theme.of(context).textTheme.titleMedium!.copyWith(
                                color: AppColor.whiteColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                    ),
                    Text(
                      'Fill in your trip details below',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            color:
                                AppColor.whiteColor.withValues(alpha: 0.75),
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

  Widget _buildVehicleCard(BuildContext context, VehicleDetailsModel v) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppColor.primary.withValues(alpha: 0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColor.primary.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Vehicle thumbnail
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(16),
            ),
            child: SizedBox(
              width: 110,
              height: 90,
              child: v.image != null && v.image!.isNotEmpty
                  ? SafeImage(
                      image: v.image,
                      width: 110,
                      height: 90,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: AppColor.primary.withValues(alpha: 0.08),
                      child: Icon(
                        Icons.directions_car_rounded,
                        size: 36,
                        color: AppColor.primary.withValues(alpha: 0.35),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          v.name ?? 'Vehicle',
                          style:
                              Theme.of(context).textTheme.titleSmall!.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColor.darkColor,
                                  ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (v.type != null)
                        Container(
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColor.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            v.type!,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColor.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  if (v.vechicleModel != null)
                    Text(
                      v.vechicleModel!,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            color: AppColor.lightColor,
                          ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.event_seat_rounded,
                          size: 13, color: AppColor.lightColor),
                      const SizedBox(width: 4),
                      Text(
                        '${v.totalSeats ?? "–"} seats',
                        style:
                            Theme.of(context).textTheme.labelSmall!.copyWith(
                                  color: AppColor.lightColor,
                                ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Rs. ${v.priceRange ?? v.price ?? "—"}/day',
                        style:
                            Theme.of(context).textTheme.labelSmall!.copyWith(
                                  color: AppColor.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColor.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColor.primary, size: 15),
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

  Widget _fieldLabel(BuildContext context, String label) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelMedium!.copyWith(
            color: AppColor.darkColor,
            fontWeight: FontWeight.w600,
          ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    Color iconColor = AppColor.primary,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColor.darkColor.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.next,
        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: AppColor.darkColor,
              fontWeight: FontWeight.w500,
            ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: AppColor.lightColor,
              ),
          prefixIcon: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 52, minHeight: 52),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildDaysPicker(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selectedDays != null
              ? AppColor.primary.withValues(alpha: 0.5)
              : AppColor.borderColor,
          width: selectedDays != null ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColor.darkColor.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.calendar_view_week_rounded,
            color:
                selectedDays != null ? AppColor.primary : AppColor.lightColor,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: selectedDays,
                hint: Text(
                  'Select number of days',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: AppColor.lightColor,
                      ),
                ),
                isExpanded: true,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: selectedDays != null
                      ? AppColor.primary
                      : AppColor.lightColor,
                ),
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: AppColor.darkColor,
                      fontWeight: FontWeight.w500,
                    ),
                onChanged: (int? val) => setState(() => selectedDays = val),
                items: List.generate(30, (i) {
                  final d = i + 1;
                  return DropdownMenuItem<int>(
                    value: d,
                    child: Text('$d ${d == 1 ? "Day" : "Days"}'),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    return GestureDetector(
      onTap: () => _selectDate(context),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selectedDate != null
                ? AppColor.primary.withValues(alpha: 0.5)
                : AppColor.borderColor,
            width: selectedDate != null ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColor.darkColor.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_month_rounded,
              color: selectedDate != null
                  ? AppColor.primary
                  : AppColor.lightColor,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                selectedDate != null
                    ? DateFormat('EEEE, MMM d, yyyy').format(selectedDate!)
                    : 'Select start date',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: selectedDate != null
                          ? AppColor.darkColor
                          : AppColor.lightColor,
                      fontWeight: selectedDate != null
                          ? FontWeight.w500
                          : FontWeight.w400,
                    ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: selectedDate != null
                  ? AppColor.primary
                  : AppColor.lightColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, VehicleDetailsModel v) {
    final endDate = selectedDate!.add(Duration(days: selectedDays! - 1));

    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColor.secondary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.receipt_long_outlined,
                  color: AppColor.secondary, size: 15),
            ),
            const SizedBox(width: 10),
            Text(
              'Booking Summary',
              style: Theme.of(context).textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColor.darkColor,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColor.primary.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColor.primary.withValues(alpha: 0.15),
            ),
          ),
          child: Column(
            children: [
              _summaryRow(
                context,
                label: 'Duration',
                value:
                    '$selectedDays ${selectedDays == 1 ? "day" : "days"}',
              ),
              const SizedBox(height: 8),
              _summaryRow(
                context,
                label: 'Start Date',
                value: DateFormat('MMM d, yyyy').format(selectedDate!),
              ),
              const SizedBox(height: 8),
              _summaryRow(
                context,
                label: 'End Date',
                value: DateFormat('MMM d, yyyy').format(endDate),
              ),

            ],
          ),
        ),
        const SizedBox(height: 6),
      ],
    );
  }

  Widget _summaryRow(
    BuildContext context, {
    required String label,
    required String value,
    Color? valueColor,
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: AppColor.lightColor,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: valueColor ?? AppColor.darkColor,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                fontSize: bold ? 14 : 12,
              ),
        ),
      ],
    );
  }
}
