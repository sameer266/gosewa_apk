import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/data/model/response/search_model.dart';
import 'package:gosewabooking/core/functions/small_functions.dart';
import 'package:gosewabooking/core/widgets/loading_card.dart';
import 'package:gosewabooking/core/widgets/no_bus_card.dart';
import 'package:gosewabooking/core/widgets/no_internet_card.dart';
import 'package:gosewabooking/features/route_details/presentation/bloc/route_buses/route_buses_bloc.dart';
import 'package:gosewabooking/features/route_details/presentation/widgets/bus_container.dart';
import 'package:intl/intl.dart';

class RouteDetailPage extends StatefulWidget {
  final SearchBusesModel searchModel;
  const RouteDetailPage({super.key, required this.searchModel});

  @override
  State<RouteDetailPage> createState() => _RouteDetailPageState();
}

class _RouteDetailPageState extends State<RouteDetailPage> {
  int _howMany = 0;
  List<DateTime> _dates = [];
  int _selectedIndex = 0;
  late ScrollController _dateScrollController;

  String? _sortBy;
  bool _showFilterBar = false;

  static const double _dateItemWidth = 56.0;

  static const _sortOptions = [
    _SortOpt('Price ↑', Icons.arrow_upward_rounded, 'price_asc'),
    _SortOpt('Price ↓', Icons.arrow_downward_rounded, 'price_desc'),
    _SortOpt('Most Seats', Icons.event_seat_rounded, 'seats'),
    _SortOpt('Earliest', Icons.schedule_rounded, 'departure'),
  ];

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    final nextMonth = DateTime(today.year, today.month + 1, today.day);
    _dates = List.generate(
        nextMonth.difference(today).inDays + 1,
        (i) => today.add(Duration(days: i)));
    _dateScrollController = ScrollController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<RouteBusesBloc>().state;
      if (state is RouteBusesLoaded) {
        final dep = state.routeDetails.departureDate ?? DateTime.now();
        final idx = _dates.indexWhere((d) =>
            d.year == dep.year && d.month == dep.month && d.day == dep.day);
        if (idx != -1) {
          setState(() => _selectedIndex = idx);
          _scrollToIndex(idx);
        }
      }
    });
  }

  @override
  void dispose() {
    _dateScrollController.dispose();
    super.dispose();
  }

  // ── Scroll the date strip so the selected item is centred ──
  void _scrollToIndex(int idx) {
    if (!_dateScrollController.hasClients) return;
    final screenWidth = MediaQuery.of(context).size.width;
    final offset =
        (idx * _dateItemWidth) - (screenWidth / 2) + (_dateItemWidth / 2);
    _dateScrollController.animateTo(
      offset.clamp(0.0, _dateScrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  // ── Select a date by index, scroll strip, and fire the API ──
  void _selectDate(int idx) {
    if (idx < 0 || idx >= _dates.length || idx == _selectedIndex) return;
    setState(() => _selectedIndex = idx);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToIndex(idx));
    context.read<RouteBusesBloc>().add(FetchRouteBuses(
          SearchBusesModel(
            source: widget.searchModel.source,
            destination: widget.searchModel.destination,
            departureDate: _dates[idx],
          ),
        ));
  }

  void _updateSelectedDate(DateTime dep) {
    _howMany = 1;
    final idx = _dates.indexWhere((d) =>
        d.year == dep.year && d.month == dep.month && d.day == dep.day);
    if (idx != -1 && _selectedIndex != idx) {
      setState(() => _selectedIndex = idx);
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToIndex(idx));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundLight,
      body: GestureDetector(
        // ── Swipe left/right on the whole screen to change date ──
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity == null) return;
          if (details.primaryVelocity! < -300) {
            _selectDate(_selectedIndex + 1); // swipe left → next date
          } else if (details.primaryVelocity! > 300) {
            _selectDate(_selectedIndex - 1); // swipe right → previous date
          }
        },
        child: BlocBuilder<RouteBusesBloc, RouteBusesState>(
          builder: (context, state) {
            // ── Handle date sync once loaded ──
            if (state is RouteBusesLoaded && _howMany == 0) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _updateSelectedDate(
                    state.routeDetails.departureDate ?? DateTime.now());
              });
            }

            // ── Loading: show full-screen loading without the back button ──
            if (state is RouteBusesLoading) {
              return _buildLoadingScreen();
            }

            // ── Build full layout when loaded or error ──
            return Column(
              children: [
                // ── Gradient header ──
                _buildHeader(),

                // ── Sort bar ──
                if (_showFilterBar)
                  Container(
                    color: AppColor.whiteColor,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _sortOptions.map((opt) {
                          final active = _sortBy == opt.value;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => setState(
                                  () => _sortBy = active ? null : opt.value),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColor.primary
                                      : AppColor.backgroundLight,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: active
                                          ? AppColor.primary
                                          : AppColor.borderColor),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(opt.icon,
                                        size: 13,
                                        color: active
                                            ? AppColor.whiteColor
                                            : AppColor.lightColor),
                                    const SizedBox(width: 5),
                                    Text(opt.label,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall!
                                            .copyWith(
                                              color: active
                                                  ? AppColor.whiteColor
                                                  : AppColor.darkColor,
                                              fontWeight: active
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                            )),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                // ── Content ──
                Expanded(child: _buildContent(state)),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── Full-screen loading ──
  Widget _buildLoadingScreen() {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColor.primary,
                AppColor.primary.withValues(alpha: 0.85)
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
                // Back button row
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColor.whiteColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: AppColor.whiteColor, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${widget.searchModel.source ?? ''} → ${widget.searchModel.destination ?? ''}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium!
                                  .copyWith(
                                    color: AppColor.whiteColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Searching for available buses...',
                              style:
                                  Theme.of(context).textTheme.bodySmall!.copyWith(
                                        color: AppColor.whiteColor
                                            .withValues(alpha: 0.75),
                                      ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const Expanded(child: LoadingCard()),
      ],
    );
  }

  Widget _buildContent(RouteBusesState state) {
    if (state is RouteBusesLoaded &&
        (state.routeDetails.data?.isNotEmpty ?? false)) {
      var buses = state.routeDetails.data!;

      if (_sortBy == 'price_asc') {
        buses = [...buses]..sort((a, b) =>
            (num.tryParse(a.price ?? '0') ?? 0)
                .compareTo(num.tryParse(b.price ?? '0') ?? 0));
      } else if (_sortBy == 'price_desc') {
        buses = [...buses]..sort((a, b) =>
            (num.tryParse(b.price ?? '0') ?? 0)
                .compareTo(num.tryParse(a.price ?? '0') ?? 0));
      } else if (_sortBy == 'seats') {
        buses = [...buses]..sort((a, b) =>
            (b.availableSeats ?? 0).compareTo(a.availableSeats ?? 0));
      } else if (_sortBy == 'departure') {
        buses = [...buses]..sort((a, b) =>
            (a.departureTime ?? DateTime(0))
                .compareTo(b.departureTime ?? DateTime(0)));
      }

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
        itemCount: buses.length,
        itemBuilder: (ctx, i) =>
            busContainer(ctx, state.routeDetails, buses[i]),
      );
    } else if (state is NoInternetAccess) {
      return NoInternetCard(
          displayText: 'Check your internet connection and try again.');
    } else if (state is RouteBusesError) {
      return NoBusCard(displayText: state.errorMessage);
    } else {
      return NoBusCard(displayText: 'No buses scheduled for this date.');
    }
  }

  Widget _buildHeader() {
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
            // Back + sort toggle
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
                        color: AppColor.whiteColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: AppColor.whiteColor, size: 18),
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        setState(() => _showFilterBar = !_showFilterBar),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: _showFilterBar
                            ? AppColor.whiteColor
                            : AppColor.whiteColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.sort_rounded,
                              size: 16,
                              color: _showFilterBar
                                  ? AppColor.primary
                                  : AppColor.whiteColor),
                          const SizedBox(width: 5),
                          Text(
                            'Sort',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium!
                                .copyWith(
                                  color: _showFilterBar
                                      ? AppColor.primary
                                      : AppColor.whiteColor,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          if (_sortBy != null) ...[
                            const SizedBox(width: 4),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColor.pendingColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ]
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Route display
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          getFirstThreeUpper(widget.searchModel.source ?? ''),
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
                          widget.searchModel.source ?? '',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall!
                              .copyWith(
                                color:
                                    AppColor.whiteColor.withValues(alpha: 0.8),
                              ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColor.whiteColor.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.directions_bus_rounded,
                            color: AppColor.whiteColor, size: 22),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          getFirstThreeUpper(
                              widget.searchModel.destination ?? ''),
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
                          widget.searchModel.destination ?? '',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall!
                              .copyWith(
                                color:
                                    AppColor.whiteColor.withValues(alpha: 0.8),
                              ),
                          textAlign: TextAlign.right,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Date strip: tap a date OR swipe the whole screen ──
            SizedBox(
              height: 54,
              child: ListView.builder(
                controller: _dateScrollController,
                scrollDirection: Axis.horizontal,
                itemCount: _dates.length,
                itemExtent: _dateItemWidth,
                padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.of(context).size.width / 2 -
                        _dateItemWidth / 2),
                itemBuilder: (ctx, i) {
                  final active = i == _selectedIndex;
                  return GestureDetector(
                    onTap: () => _selectDate(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(
                          horizontal: 3, vertical: 4),
                      decoration: BoxDecoration(
                        color: active
                            ? AppColor.whiteColor.withValues(alpha: 0.2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat('d').format(_dates[i]),
                            style: TextStyle(
                              color: AppColor.whiteColor,
                              fontSize: active ? 18 : 15,
                              fontWeight: active
                                  ? FontWeight.w800
                                  : FontWeight.w400,
                            ),
                          ),
                          Text(
                            DateFormat('MMM').format(_dates[i]),
                            style: TextStyle(
                              color: AppColor.whiteColor
                                  .withValues(alpha: active ? 1.0 : 0.6),
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}

class _SortOpt {
  final String label;
  final IconData icon;
  final String value;
  const _SortOpt(this.label, this.icon, this.value);
}
