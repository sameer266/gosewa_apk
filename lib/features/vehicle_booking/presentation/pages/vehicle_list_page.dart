import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/widgets/loading_card.dart';
import 'package:gosewabooking/core/widgets/no_bus_card.dart';
import 'package:gosewabooking/core/widgets/no_internet_card.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/bloc/vehicle_list/vehicle_list_bloc.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/widgets/vehicle_container.dart';

class VehicleListPage extends StatefulWidget {
  const VehicleListPage({super.key});

  @override
  State<VehicleListPage> createState() => _VehicleListPageState();
}

class _VehicleListPageState extends State<VehicleListPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundLight,
      body: Column(
        children: [
          // ── Modern AppBar ──
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                child: Row(
                  children: [
                    // Back button
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 20),
                      color: AppColor.darkColor,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColor.backgroundLight,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Available Vehicles',
                        style:
                            Theme.of(context).textTheme.titleMedium!.copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.darkColor,
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Content ──
          Expanded(
            child: BlocBuilder<VehicleListBloc, VehicleListState>(
              builder: (context, state) {
                if (state is VehicleListLoaded) {
                  if (state.vehicleList.isEmpty) {
                    return NoBusCard(displayText: 'No vehicles found.');
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 24),
                    itemCount: state.vehicleList.length,
                    itemBuilder: (context, index) {
                      return vehicleSmallContainer(
                          context, state.vehicleList[index], true);
                    },
                  );
                } else if (state is VehicleListLoading) {
                  return const LoadingCard();
                } else if (state is NoInternetAccess) {
                  return NoInternetCard(
                      displayText:
                          'Check your internet connection and try again!');
                }
                return NoBusCard(displayText: 'No vehicles found.');
              },
            ),
          ),
        ],
      ),
    );
  }
}
