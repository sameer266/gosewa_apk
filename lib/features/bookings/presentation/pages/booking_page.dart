import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/widgets/loading_card.dart';
import 'package:gosewabooking/features/bookings/data/models/booking_history.dart';
import 'package:gosewabooking/features/bookings/presentation/bloc/booking_history/booking_history_bloc.dart';
import 'package:gosewabooking/features/ticket/presentation/widgets/ticket_container.dart';
import 'package:intl/intl.dart';

class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage>
    with SingleTickerProviderStateMixin {

  @override
  void initState() {
    super.initState();
    // Fetch fresh data every time this page is shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingHistoryBloc>().add(FetchBookingHistory());
    });
  }
  // Status tab
  int _tabIndex = 0;
  final List<_StatusTab> _tabs = const [
    _StatusTab('Upcoming', Icons.schedule_rounded, 'upcoming'),
    _StatusTab('Ongoing', Icons.directions_bus_rounded, 'ongoing'),
    _StatusTab('Completed', Icons.check_circle_outline_rounded, 'finished'),
  ];

  // Filters
  String? _filterRoute;       // "Ktm → Pkr" style
  String? _filterSortBy;     // 'date_asc' | 'date_desc' | 'price_asc' | 'price_desc'
  DateTimeRange? _filterDateRange;

  List<BookingHistoryModel> _applyFilters(List<BookingHistoryModel> all) {
    final targetScheduleStatus = _tabs[_tabIndex].status; // 'upcoming' | 'ongoing' | 'finished'

    var list = all.where((b) {
      // Only show confirmed/booked tickets (not cancelled or pending)
      if (b.bookingStatus != 'booked') return false;

      // If schedule status is available, use it to filter by tab
      final schedStatus = b.schedule?.status;
      if (schedStatus != null && schedStatus.isNotEmpty) {
        return schedStatus == targetScheduleStatus;
      }

      // Fallback: estimate from departure time when schedule.status is missing
      final dep = b.schedule?.departureTime;
      if (dep == null) {
        // No date info — show under Upcoming
        return targetScheduleStatus == 'upcoming';
      }
      final now = DateTime.now();
      final arr = b.schedule?.arrivalTime ?? dep.add(const Duration(hours: 4));
      if (now.isBefore(dep)) return targetScheduleStatus == 'upcoming';
      if (now.isAfter(arr)) return targetScheduleStatus == 'finished';
      return targetScheduleStatus == 'ongoing';
    }).toList();

    // Route filter
    if (_filterRoute != null) {
      list = list.where((b) {
        final src = b.schedule?.route?.source ?? '';
        final dst = b.schedule?.route?.destination ?? '';
        return '$src → $dst' == _filterRoute;
      }).toList();
    }

    // Date range filter
    if (_filterDateRange != null) {
      list = list.where((b) {
        final d = b.schedule?.departureTime;
        if (d == null) return false;
        return !d.isBefore(_filterDateRange!.start) &&
            !d.isAfter(_filterDateRange!.end.add(const Duration(days: 1)));
      }).toList();
    }

    // Sort
    if (_filterSortBy == 'date_asc') {
      list.sort((a, b) =>
          (a.schedule?.departureTime ?? DateTime(0))
              .compareTo(b.schedule?.departureTime ?? DateTime(0)));
    } else if (_filterSortBy == 'date_desc') {
      list.sort((a, b) =>
          (b.schedule?.departureTime ?? DateTime(0))
              .compareTo(a.schedule?.departureTime ?? DateTime(0)));
    } else if (_filterSortBy == 'price_asc') {
      list.sort((a, b) =>
          (num.tryParse(a.schedule?.price ?? '0') ?? 0)
              .compareTo(num.tryParse(b.schedule?.price ?? '0') ?? 0));
    } else if (_filterSortBy == 'price_desc') {
      list.sort((a, b) =>
          (num.tryParse(b.schedule?.price ?? '0') ?? 0)
              .compareTo(num.tryParse(a.schedule?.price ?? '0') ?? 0));
    }

    return list;
  }

  Set<String> _uniqueRoutes(List<BookingHistoryModel> all) {
    return all
        .where((b) => b.schedule?.route != null)
        .map((b) =>
            '${b.schedule!.route!.source} → ${b.schedule!.route!.destination}')
        .toSet();
  }

  bool get _hasActiveFilters =>
      _filterRoute != null ||
      _filterSortBy != null ||
      _filterDateRange != null;

  void _clearFilters() => setState(() {
        _filterRoute = null;
        _filterSortBy = null;
        _filterDateRange = null;
      });

  void _showFilterSheet(
      BuildContext context, List<BookingHistoryModel> allBookings) {
    final routes = _uniqueRoutes(allBookings).toList();
    String? tmpRoute = _filterRoute;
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
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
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
                      tmpRoute = null;
                      tmpSort = null;
                      tmpDate = null;
                    }),
                    child: const Text('Reset all'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Route
              if (routes.isNotEmpty) ...[
                Text('Route',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge!
                        .copyWith(color: AppColor.lightColor)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: routes.map((r) {
                    final sel = tmpRoute == r;
                    return FilterChip(
                      label: Text(r,
                          style: TextStyle(
                              fontSize: 12,
                              color: sel
                                  ? AppColor.whiteColor
                                  : AppColor.darkColor)),
                      selected: sel,
                      onSelected: (_) =>
                          setSheet(() => tmpRoute = sel ? null : r),
                      backgroundColor: AppColor.backgroundLight,
                      selectedColor: AppColor.primary,
                      checkmarkColor: AppColor.whiteColor,
                      side: BorderSide(
                          color: sel ? AppColor.primary : AppColor.borderColor),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
              ],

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
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    builder: (ctx, child) => Theme(
                      data: Theme.of(ctx).copyWith(
                        colorScheme:
                            const ColorScheme.light(primary: AppColor.primary),
                      ),
                      child: child!,
                    ),
                  );
                  if (picked != null) setSheet(() => tmpDate = picked);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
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
                        color: sel ? AppColor.primary : AppColor.borderColor),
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
                      _filterRoute = tmpRoute;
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

  static const _sortOptions = [
    _SortOption('Date ↑', 'date_asc'),
    _SortOption('Date ↓', 'date_desc'),
    _SortOption('Price ↑', 'price_asc'),
    _SortOption('Price ↓', 'price_desc'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundLight,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('My Bookings',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge!
                          .copyWith(fontWeight: FontWeight.w800)),
                  BlocBuilder<BookingHistoryBloc, BookingHistoryState>(
                    builder: (context, state) {
                      final all = state is BookingHistoryLoaded
                          ? state.bookingHistory
                          : <BookingHistoryModel>[];
                      return Row(
                        children: [
                          if (_hasActiveFilters)
                            GestureDetector(
                              onTap: _clearFilters,
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColor.errorColor
                                      .withValues(alpha: 0.1),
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
                          GestureDetector(
                            onTap: () => _showFilterSheet(context, all),
                            child: Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: _hasActiveFilters
                                    ? AppColor.primary
                                    : AppColor.whiteColor,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: _hasActiveFilters
                                        ? AppColor.primary
                                        : AppColor.borderColor),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        AppColor.darkColor.withValues(alpha: 0.04),
                                    blurRadius: 6,
                                  )
                                ],
                              ),
                              child: Icon(
                                Icons.tune_rounded,
                                size: 20,
                                color: _hasActiveFilters
                                    ? AppColor.whiteColor
                                    : AppColor.darkColor,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // ── Status tabs ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 46,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColor.whiteColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColor.borderColor),
                ),
                child: Row(
                  children: List.generate(_tabs.length, (i) {
                    final active = i == _tabIndex;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _tabIndex = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          height: double.infinity,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColor.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(_tabs[i].icon,
                                  size: 14,
                                  color: active
                                      ? AppColor.whiteColor
                                      : AppColor.lightColor),
                              const SizedBox(width: 4),
                              Text(
                                _tabs[i].label,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium!
                                    .copyWith(
                                      color: active
                                          ? AppColor.whiteColor
                                          : AppColor.lightColor,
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

            // ── Active filter chips ──
            if (_hasActiveFilters) ...[
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    if (_filterRoute != null)
                      _ActiveChip(
                          label: _filterRoute!,
                          onRemove: () =>
                              setState(() => _filterRoute = null)),
                    if (_filterDateRange != null)
                      _ActiveChip(
                          label:
                              '${DateFormat('MMM d').format(_filterDateRange!.start)} – ${DateFormat('MMM d').format(_filterDateRange!.end)}',
                          onRemove: () =>
                              setState(() => _filterDateRange = null)),
                    if (_filterSortBy != null)
                      _ActiveChip(
                          label: _sortOptions
                              .firstWhere((o) => o.value == _filterSortBy)
                              .label,
                          onRemove: () =>
                              setState(() => _filterSortBy = null)),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),

            // ── Booking list ──
            Expanded(
              child: BlocBuilder<BookingHistoryBloc, BookingHistoryState>(
                builder: (context, state) {
                  if (state is BookingHistoryLoading ||
                      state is BookingHistoryInitial) {
                    return const LoadingCard();
                  }

                  if (state is BookingHistoryError) {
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
                                  .read<BookingHistoryBloc>()
                                  .add(FetchBookingHistory()),
                              icon: const Icon(Icons.refresh_rounded,
                                  size: 18),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (state is BookingHistoryLoaded &&
                      state.bookingHistory.isNotEmpty) {
                    final filtered = _applyFilters(state.bookingHistory);

                    if (filtered.isEmpty) {
                      return _EmptyState(
                        status: _tabs[_tabIndex].label,
                        hasFilters: _hasActiveFilters,
                        onClearFilters: _clearFilters,
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async => context
                          .read<BookingHistoryBloc>()
                          .add(FetchBookingHistory()),
                      child: ListView.builder(
                        padding:
                            const EdgeInsets.fromLTRB(20, 0, 20, 120),
                        itemCount: filtered.length,
                        itemBuilder: (ctx, i) =>
                            ticketContainer(ctx, filtered[i]),
                      ),
                    );
                  }

                  return _EmptyState(
                    status: _tabs[_tabIndex].label,
                    hasFilters: false,
                    onClearFilters: _clearFilters,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── helpers ───

class _StatusTab {
  final String label;
  final IconData icon;
  final String status;
  const _StatusTab(this.label, this.icon, this.status);
}

class _SortOption {
  final String label;
  final String value;
  const _SortOption(this.label, this.value);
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
        border: Border.all(color: AppColor.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: Theme.of(context).textTheme.labelSmall!.copyWith(
                  color: AppColor.primary, fontWeight: FontWeight.w600)),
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
  final String status;
  final bool hasFilters;
  final VoidCallback onClearFilters;
  const _EmptyState(
      {required this.status,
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
                    : Icons.confirmation_num_outlined,
                size: 38,
                color: AppColor.primary.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              hasFilters
                  ? 'No results found'
                  : 'No ${status.toLowerCase()} bookings',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium!
                  .copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              hasFilters
                  ? 'Try adjusting your filters to see more results.'
                  : "You don't have any ${status.toLowerCase()} trips yet.",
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
              )
            else
              ElevatedButton.icon(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context, '/root', (r) => false),
                icon: const Icon(Icons.search_rounded, size: 18),
                label: const Text('Find Buses'),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
