import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/data/model/response/search_model.dart';
import 'package:gosewabooking/features/home/domain/models/bus_routes.dart';
import 'package:gosewabooking/features/route_details/presentation/bloc/route_buses/route_buses_bloc.dart';
import 'package:gosewabooking/core/widgets/safe_image.dart';

Widget popularRoutes(BuildContext context, List<PopularRoutesModel> routes) {
  return _PopularRoutesWidget(routes: routes);
}

class _PopularRoutesWidget extends StatefulWidget {
  final List<PopularRoutesModel> routes;
  const _PopularRoutesWidget({required this.routes});

  @override
  State<_PopularRoutesWidget> createState() => _PopularRoutesWidgetState();
}

class _PopularRoutesWidgetState extends State<_PopularRoutesWidget> {
  static const int _initialCount = 4;
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final visibleRoutes = _showAll
        ? widget.routes
        : widget.routes.take(_initialCount).toList();
    final hasMore = widget.routes.length > _initialCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Horizontal scrollable cards
        SizedBox(
          height: 108,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: visibleRoutes.length,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemBuilder: (context, index) {
              return _RouteCard(
                route: visibleRoutes[index],
                isLast: index == visibleRoutes.length - 1 && !hasMore,
              );
            },
          ),
        ),
        // Show more / show less button
        if (hasMore)
          Padding(
            padding: const EdgeInsets.only(left: 24, top: 10),
            child: GestureDetector(
              onTap: () => setState(() => _showAll = !_showAll),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _showAll ? 'Show Less' : 'Show More',
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          color: AppColor.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: _showAll ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColor.primary,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _RouteCard extends StatelessWidget {
  final PopularRoutesModel route;
  final bool isLast;

  const _RouteCard({required this.route, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: isLast ? 0 : 12),
      child: GestureDetector(
        onTap: () {
          context.read<RouteBusesBloc>().add(
                FetchRouteBuses(
                  SearchBusesModel(
                    source: route.source ?? '',
                    destination: route.destination ?? '',
                    departureDate: DateTime.now(),
                  ),
                ),
              );
          Navigator.pushNamed(
            context,
            '/busesInRoute',
            arguments: SearchBusesModel(
              source: route.source ?? '',
              destination: route.destination ?? '',
              departureDate: DateTime.now(),
            ),
          );
        },
        child: Container(
          width: 200,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColor.whiteColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColor.borderColor, width: 1),
            boxShadow: [
              BoxShadow(
                color: AppColor.darkColor.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              // Route image
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SafeImage(
                  image: route.image,
                  width: 68,
                  height: 88,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Source
                    Text(
                      route.source ?? '',
                      style: Theme.of(context).textTheme.titleSmall!.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Container(
                            height: 1,
                            width: 14,
                            color: AppColor.lightColor.withValues(alpha: 0.4),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              size: 12,
                              color: AppColor.primary,
                            ),
                          ),
                          Container(
                            height: 1,
                            width: 14,
                            color: AppColor.lightColor.withValues(alpha: 0.4),
                          ),
                        ],
                      ),
                    ),
                    // Destination
                    Text(
                      route.destination ?? '',
                      style: Theme.of(context).textTheme.titleSmall!.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    // Price tag
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColor.lightPrimary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'from Rs. 1000',
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColor.primary,
                              fontSize: 10,
                            ),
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
}
