import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/features/bookings/presentation/bloc/booking_history/booking_history_bloc.dart';
import 'package:gosewabooking/features/bookings/presentation/pages/booking_page.dart';
import 'package:gosewabooking/features/home/presentation/pages/home_page.dart';
import 'package:gosewabooking/features/profile/presentation/bloc/bloc/profile_bloc.dart';
import 'package:gosewabooking/features/profile/presentation/pages/profile_page.dart';

class RootHomePage extends StatefulWidget {
  final int initialIndex;
  const RootHomePage({super.key, this.initialIndex = 0});

  @override
  State<RootHomePage> createState() => _RootHomePageState();
}

class _RootHomePageState extends State<RootHomePage> {
  late int _selPage;
  // Track which tabs have already loaded their data
  final Set<int> _loaded = {};

  int get selPage => _selPage;

  final List<Map<String, dynamic>> _barItems = [
    {
      'icon': Icons.home_outlined,
      'active_icon': Icons.home_rounded,
      'tag': 'Home',
      'page': const HomePage(),
    },
    {
      'icon': Icons.airplane_ticket_outlined,
      'active_icon': Icons.airplane_ticket_rounded,
      'tag': 'Bookings',
      'page': const BookingsPage(),
    },
    {
      'icon': Icons.person_outline_rounded,
      'active_icon': Icons.person_rounded,
      'tag': 'Profile',
      'page': const ProfilePage(),
    },
  ];

  @override
  void initState() {
    super.initState();
    _selPage = widget.initialIndex;
    _loadDataForTab(_selPage);
  }

  void _loadDataForTab(int index) {
    if (index == 1) {
      // Bookings tab — always re-fetch so newly booked tickets appear immediately
      context.read<BookingHistoryBloc>().add(FetchBookingHistory());
      return;
    }
    // Other tabs only load once
    if (_loaded.contains(index)) return;
    _loaded.add(index);
    if (index == 2) {
      // Profile tab
      context.read<ProfileBloc>().add(FetchProfile());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: Stack(
        children: [
          IndexedStack(
            index: _selPage,
            children: _barItems.map((item) => item['page'] as Widget).toList(),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _bottomNav(),
          ),
        ],
      ),
    );
  }

  Widget _bottomNav() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: AppColor.primary,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: AppColor.primary.withValues(alpha: 0.35),
              blurRadius: 24,
              spreadRadius: 0,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(_barItems.length, (index) {
            final isActive = selPage == index;
            return GestureDetector(
              onTap: () {
                setState(() => _selPage = index);
                _loadDataForTab(index);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 42,
                padding: EdgeInsets.symmetric(
                    horizontal: isActive ? 16 : 12, vertical: 0),
                decoration: BoxDecoration(
                  color:
                      isActive ? AppColor.whiteColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isActive
                          ? _barItems[index]['active_icon'] as IconData
                          : _barItems[index]['icon'] as IconData,
                      color:
                          isActive ? AppColor.primary : AppColor.whiteColor,
                      size: 22,
                    ),
                    if (isActive) ...[
                      const SizedBox(width: 6),
                      Text(
                        _barItems[index]['tag'] as String,
                        style: Theme.of(context).textTheme.titleSmall!.copyWith(
                              color: AppColor.primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
