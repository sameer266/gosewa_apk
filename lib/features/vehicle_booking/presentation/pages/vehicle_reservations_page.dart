import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/widgets/loading_card.dart';
import 'package:gosewabooking/core/widgets/no_internet_card.dart';
import 'package:gosewabooking/features/vehicle_booking/domain/models/vehicle_reservations_model.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/bloc/reservations/reservations_bloc.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/widgets/booking_container.dart';
import 'package:intl/intl.dart';

class VehicleReservationsPage extends StatefulWidget {
  const VehicleReservationsPage({super.key});

  @override
  State<VehicleReservationsPage> createState() =>
      _VehicleReservationsPageState();
}

class _VehicleReservationsPageState extends State<VehicleReservationsPage> {
  int _tabIndex = 0;

  static const _tabs = [
    _Tab('All', Icons.grid_view_rounded, null),
    _Tab('Pending', Icons.hourglass_top_rounded, 'pending'),
    _Tab('Confirmed', Icons.check_circle_outline_rounded, 'confirmed'),
    _Tab('Cancelled', Icons.cancel_outlined, 'cancelled'),
  ];

  // Filters
  String? _filterSortBy;
  DateTimeRange? _filterDateRange;

  static const _sortOptions = [
    _SortOpt('Start Date ↑', 'start_asc'),
    _SortOpt('Start Date ↓', 'start_desc'),
    _SortOpt('Booked ↑', 'booked_asc'),
    _SortOpt('Booked ↓', 'booked_desc'),
  ];

  bool get _hasActiveFilters =>
      _filterSortBy != null || _filterDateRange != null;

  void _clearFilters() => setState(() {
        _filterSortBy = null;
        _filterDateRange = null;
      });

  List<VehicleReservationModel> _applyFilters(
      List<VehicleReservationModel> all) {
    final targetStatus = _tabs[_tabIndex].status;

    var list = all.where((r) {
      if (targetStatus == null) return true;
      final s = (r.status ?? '').toLowerCase();
      // 'booked' and 'confirmed' are the same visually
      if (targetStatus == 'confirmed') return s == 'confirmed' || s == 'booked';
      return s == targetStatus;
    }).toList();

    if (_filterDateRange != null) {
      list = list.where((r) {
        final d = r.startDate;
        if (d == null) return false;
        return !d.isBefore(_filterDateRange!.start) &&
            !d.isAfter(
                _filterDateRange!.end.add(const Duration(days: 1)));
      }).toList();
    }

    if (_filterSortBy == 'start_asc') {
      list.sort((a, b) =>
          (a.startDate ?? DateTime(0)).compareTo(b.startDate ?? DateTime(0)));
    } else if (_filterSortBy == 'start_desc') {
      list.sort((a, b) =>
          (b.startDate ?? DateTime(0)).compareTo(a.startDate ?? DateTime(0)));
    } else if (_filterSortBy == 'booked_asc') {
      list.sort((a, b) =>
          (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0)));
    } else if (_filterSortBy == 'booked_desc') {
      list.sort((a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
    }

    return list;
  }

  void _showFilterSheet(BuildContext context) {
    String? tmpSort = _filterSortBy;
    DateTimeRange? tmpDate = _filterDateRange;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          decoration: const BoxDecoration(
            color: AppColor.whiteColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
              24, 12, 24, MediaQuery.of(context).viewInsets.bottom + 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColor.borderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filter & Sort',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium!
                          .copyWith(fontWeight: FontWeight.w700)),
                  TextButton(
                    onPressed: () => setSheet(() {
                      tmpSort = null;
                      tmpDate = null;
                    }),
                    child: const Text('Reset all'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Date range
              Text('Date Range',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge!
                      .copyWith(color: AppColor.lightColor)),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2024),
                    lastDate:
                        DateTime.now().add(const Duration(days: 365)),
                    builder: (ctx2, child) => Theme(
                      data: Theme.of(ctx2).copyWith(
                        colorScheme: const ColorScheme.light(
                            primary: AppColor.primary),
                      ),
                      child: child!,
                    ),
                  );
                  if (picked != null) setSheet(() => tmpDate = picked);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: tmpDate != null
                            ? AppColor.primary
                            : AppColor.borderColor),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.date_range_rounded,
                          size: 18,
                          color: tmpDate != null
                              ? AppColor.primary
                              : AppColor.lightColor),
                      const SizedBox(width: 10),
                      Text(
                        tmpDate != null
                            ? '${DateFormat('MMM d').format(tmpDate!.start)} – ${DateFormat('MMM d').format(tmpDate!.end)}'
                            : 'Pick a date range',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium!
                            .copyWith(
                              color: tmpDate != null
                                  ? AppColor.darkColor
                                  : AppColor.lightColor,
                            ),
                      ),
                      const Spacer(),
                      if (tmpDate != null)
                        GestureDetector(
                          onTap: () => setSheet(() => tmpDate = null),
                          child: const Icon(Icons.close,
                              size: 16, color: AppColor.lightColor),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Sort
              Text('Sort By',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge!
                      .copyWith(color: AppColor.lightColor)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _sortOptions.map((opt) {
                  final sel = tmpSort == opt.value;
                  return FilterChip(
                    label: Text(opt.label,
                        style: TextStyle(
                            fontSize: 12,
                            color: sel
                                ? AppColor.whiteColor
                                : AppColor.darkColor)),
                    selected: sel,
                    onSelected: (_) =>
                        setSheet(() => tmpSort = sel ? null : opt.value),
                    backgroundColor: AppColor.backgroundLight,
                    selectedColor: AppColor.primary,
                    checkmarkColor: AppColor.whiteColor,
                    side: BorderSide(
                        color: sel
                            ? AppColor.primary
                            : AppColor.borderColor),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _filterSortBy = tmpSort;
                      _filterDateRange = tmpDate;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    context.read<ReservationsBloc>().add(FetchVehiclesReservations());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundLight,
      body: Column(
        children: [
          // ── Gradient header ──
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColor.primary,
                  AppColor.primary.withValues(alpha: 0.85),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back + title + filter
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColor.whiteColor
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: AppColor.whiteColor,
                                size: 18),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Vehicle Reservations',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(
                                  color: AppColor.whiteColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                ),
                          ),
                        ),
                        // Filter button
                        GestureDetector(
                          onTap: () => _showFilterSheet(context),
                          child: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: _hasActiveFilters
                                  ? AppColor.whiteColor
                                  : AppColor.whiteColor
                                      .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.tune_rounded,
                              size: 20,
                              color: _hasActiveFilters
                                  ? AppColor.primary
                                  : AppColor.whiteColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Status tabs ──
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColor.whiteColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color:
                                AppColor.whiteColor.withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        children: List.generate(_tabs.length, (i) {
                          final active = i == _tabIndex;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _tabIndex = i),
                              child: AnimatedContainer(
                                duration:
                                    const Duration(milliseconds: 200),
                                height: double.infinity,
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColor.whiteColor
                                      : Colors.transparent,
                                  borderRadius:
                                      BorderRadius.circular(9),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _tabs[i].icon,
                                      size: 13,
                                      color: active
                                          ? AppColor.primary
                                          : AppColor.whiteColor
                                              .withValues(alpha: 0.75),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _tabs[i].label,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall!
                                          .copyWith(
                                            color: active
                                                ? AppColor.primary
                                                : AppColor.whiteColor
                                                    .withValues(alpha: 0.85),
                                            fontWeight: active
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Active filter chips ──
          if (_hasActiveFilters)
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          if (_filterDateRange != null)
                            _ActiveChip(
                              label:
                                  '${DateFormat('MMM d').format(_filterDateRange!.start)} – ${DateFormat('MMM d').format(_filterDateRange!.end)}',
                              onRemove: () => setState(
                                  () => _filterDateRange = null),
                            ),
                          if (_filterSortBy != null)
                            _ActiveChip(
                              label: _sortOptions
                                  .firstWhere(
                                      (o) => o.value == _filterSortBy)
                                  .label,
                              onRemove: () =>
                                  setState(() => _filterSortBy = null),
                            ),
                        ],
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _clearFilters,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColor.errorColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('Clear',
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium!
                              .copyWith(
                                  color: AppColor.errorColor,
                                  fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),

          // ── Content ──
          Expanded(
            child: BlocBuilder<ReservationsBloc, ReservationsState>(
              builder: (context, state) {
                if (state is ReservationsLoading ||
                    state is ReservationsInitial) {
                  return const LoadingCard();
                }

                if (state is NoInternetAccess) {
                  return NoInternetCard(
                      displayText:
                          'Check your internet connection and try again!');
                }

                if (state is ReservationsError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.wifi_off_rounded,
                              size: 48, color: AppColor.lightColor),
                          const SizedBox(height: 16),
                          Text(state.errorMessage,
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(color: AppColor.lightColor)),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: () => context
                                .read<ReservationsBloc>()
                                .add(FetchVehiclesReservations()),
                            icon: const Icon(Icons.refresh_rounded,
                                size: 18),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (state is ReservationsLoaded) {
                  final filtered = _applyFilters(state.vehicleReservationList);

                  if (filtered.isEmpty) {
                    return _EmptyState(
                      tabLabel: _tabs[_tabIndex].label,
                      hasFilters: _hasActiveFilters,
                      onClearFilters: _clearFilters,
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async => context
                        .read<ReservationsBloc>()
                        .add(FetchVehiclesReservations()),
                    child: ListView.builder(
                      padding:
                          const EdgeInsets.fromLTRB(0, 12, 0, 100),
                      itemCount: filtered.length,
                      itemBuilder: (ctx, i) =>
                          smallBookingContainer(ctx, filtered[i]),
                    ),
                  );
                }

                return _EmptyState(
                  tabLabel: _tabs[_tabIndex].label,
                  hasFilters: false,
                  onClearFilters: _clearFilters,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── helpers ───────────────────────────────────────────────────────────────

class _Tab {
  final String label;
  final IconData icon;
  final String? status; // null = All
  const _Tab(this.label, this.icon, this.status);
}

class _SortOpt {
  final String label;
  final String value;
  const _SortOpt(this.label, this.value);
}

class _ActiveChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;
  const _ActiveChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.fromLTRB(10, 5, 6, 5),
      decoration: BoxDecoration(
        color: AppColor.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: AppColor.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: Theme.of(context).textTheme.labelSmall!.copyWith(
                  color: AppColor.primary,
                  fontWeight: FontWeight.w600)),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close_rounded,
                size: 14, color: AppColor.primary),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String tabLabel;
  final bool hasFilters;
  final VoidCallback onClearFilters;
  const _EmptyState(
      {required this.tabLabel,
      required this.hasFilters,
      required this.onClearFilters});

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
                hasFilters
                    ? Icons.search_off_rounded
                    : Icons.directions_car_outlined,
                size: 38,
                color: AppColor.primary.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              hasFilters
                  ? 'No results found'
                  : 'No ${tabLabel.toLowerCase()} reservations',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium!
                  .copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              hasFilters
                  ? 'Try adjusting your filters.'
                  : "You don't have any ${tabLabel.toLowerCase()} vehicle reservations yet.",
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium!
                  .copyWith(color: AppColor.lightColor),
            ),
            const SizedBox(height: 24),
            if (hasFilters)
              OutlinedButton.icon(
                onPressed: onClearFilters,
                icon: const Icon(Icons.close_rounded, size: 16),
                label: const Text('Clear Filters'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColor.primary),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
