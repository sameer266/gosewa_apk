import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:gosewabooking/features/profile/presentation/bloc/bloc/profile_bloc.dart';
import 'package:gosewabooking/features/profile/presentation/pages/about_us_page.dart';
import 'package:gosewabooking/features/vehicle_booking/presentation/pages/vehicle_reservations_page.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundLight,
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          final name = state is ProfileLoaded
              ? (state.profile.fullName ?? 'User')
              : state is ProfileError
                  ? 'User'
                  : 'Loading...';
          final phone = state is ProfileLoaded
              ? (state.profile.phone ?? '')
              : '';
          final isLoading =
              state is ProfileLoading || state is ProfileInitial;

          return CustomScrollView(
            slivers: [
              // ── Hero header ──
              SliverToBoxAdapter(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColor.primary,
                        AppColor.primary.withValues(alpha: 0.82),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                  ),
                  padding: EdgeInsets.fromLTRB(
                      24, MediaQuery.of(context).padding.top + 20, 24, 32),
                  child: Column(
                    children: [
                      // Avatar + info
                      Row(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColor.whiteColor.withValues(alpha: 0.18),
                              border: Border.all(
                                  color:
                                      AppColor.whiteColor.withValues(alpha: 0.4),
                                  width: 2),
                            ),
                            child: isLoading
                                ? const Center(
                                    child: SizedBox(
                                      width: 26,
                                      height: 26,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: AppColor.whiteColor,
                                      ),
                                    ),
                                  )
                                : const Icon(Icons.person_rounded,
                                    size: 38, color: AppColor.whiteColor),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge!
                                      .copyWith(
                                        color: AppColor.whiteColor,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 20,
                                      ),
                                ),
                                if (phone.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 3),
                                    child: Row(
                                      children: [
                                        Icon(Icons.phone_outlined,
                                            size: 14,
                                            color: AppColor.whiteColor
                                                .withValues(alpha: 0.8)),
                                        const SizedBox(width: 5),
                                        Text(
                                          phone,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(
                                                color: AppColor.whiteColor
                                                    .withValues(alpha: 0.85),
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
                      const SizedBox(height: 24),
                      // Quick stats row
                      Builder(builder: (context) {
                        final stats = state is ProfileLoaded
                            ? state.stats
                            : null;
                        final statsLoading =
                            isLoading || (state is ProfileLoaded && stats == null);
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: AppColor.whiteColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: AppColor.whiteColor
                                    .withValues(alpha: 0.25)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _statItem(
                                context,
                                Icons.confirmation_num_outlined,
                                'Bookings',
                                statsLoading
                                    ? null
                                    : '${stats?.totalBooking ?? 0}',
                              ),
                              _vDivider(),
                              _statItem(
                                context,
                                Icons.directions_car_outlined,
                                'Vehicles',
                                statsLoading
                                    ? null
                                    : '${stats?.totalReservation ?? 0}',
                              ),
                              _vDivider(),
                              _statItem(
                                context,
                                Icons.star_outline_rounded,
                                'Reviews',
                                statsLoading
                                    ? null
                                    : '${stats?.totalReviews ?? 0}',
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ── Menu sections ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionHeader(context, 'My Account'),
                      const SizedBox(height: 10),
                      _menuCard(context, [
                        _MenuItem(
                          icon: Icons.airport_shuttle_rounded,
                          label: 'Vehicle Reservations',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => VehicleReservationsPage()),
                          ),
                        ),
                      ]),

                      const SizedBox(height: 20),
                      _sectionHeader(context, 'Support'),
                      const SizedBox(height: 10),
                      _menuCard(context, [
                        _MenuItem(
                          icon: Icons.call_outlined,
                          label: 'Call Support',
                          trailing: Text('+977 9801669287',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall!
                                  .copyWith(color: AppColor.lightColor)),
                          onTap: () =>
                              launchUrl(Uri.parse('tel://+9779801669287')),
                        ),
                        _MenuItem(
                          icon: Icons.mail_outline_rounded,
                          label: 'Email Support',
                          onTap: () => launchUrl(Uri.parse(
                              'mailto:gosewaprivatelimited@gmail.com?subject=BookingAppSupport&body=')),
                        ),
                        _MenuItem(
                          icon: Icons.chat_bubble_outline_rounded,
                          label: 'WhatsApp Support',
                          iconColor: const Color(0xFF25D366),
                          onTap: () => launchUrl(
                              Uri.parse('https://wa.me/+9779801669287'),
                              mode: LaunchMode.externalApplication),
                        ),
                      ]),

                      const SizedBox(height: 20),
                      _sectionHeader(context, 'More'),
                      const SizedBox(height: 10),
                      _menuCard(context, [
                        _MenuItem(
                          icon: Icons.info_outline_rounded,
                          label: 'About Us',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => AboutUsPage()),
                          ),
                        ),
                        _MenuItem(
                          icon: Icons.dashboard_outlined,
                          label: 'Operator Dashboard',
                          onTap: () => launchUrl(Uri.parse(
                              'https://booking.gosewa.com.np/login/')),
                        ),
                        _MenuItem(
                          icon: Icons.privacy_tip_outlined,
                          label: 'Privacy Policy',
                          onTap: () => launchUrl(
                              Uri.parse('${ApiConfig.baseUrl}/privacy')),
                        ),
                      ]),

                      const SizedBox(height: 20),
                      // Logout card
                      _menuCard(context, [
                        _MenuItem(
                          icon: Icons.logout_rounded,
                          label: 'Logout',
                          iconColor: AppColor.errorColor,
                          labelColor: AppColor.errorColor,
                          onTap: () => _showLogoutDialog(context),
                        ),
                      ]),

                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _statItem(
      BuildContext context, IconData icon, String label, String? value) {
    return Column(
      children: [
        Icon(icon, color: AppColor.whiteColor, size: 22),
        const SizedBox(height: 4),
        value == null
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppColor.whiteColor),
              )
            : Text(
                value,
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: AppColor.whiteColor, fontWeight: FontWeight.w700),
              ),
        const SizedBox(height: 2),
        Text(label,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: AppColor.whiteColor.withValues(alpha: 0.75))),
      ],
    );
  }

  Widget _vDivider() => Container(
        height: 40,
        width: 1,
        color: AppColor.whiteColor.withValues(alpha: 0.25),
      );

  Widget _sectionHeader(BuildContext context, String title) => Text(
        title,
        style: Theme.of(context).textTheme.labelLarge!.copyWith(
              color: AppColor.lightColor,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
      );

  Widget _menuCard(BuildContext context, List<_MenuItem> items) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColor.darkColor.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(items.length, (i) {
          final item = items[i];
          final isLast = i == items.length - 1;
          return Column(
            children: [
              InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.vertical(
                  top: i == 0 ? const Radius.circular(16) : Radius.zero,
                  bottom: isLast ? const Radius.circular(16) : Radius.zero,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 15),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: (item.iconColor ?? AppColor.primary)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          item.icon,
                          color: item.iconColor ?? AppColor.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          item.label,
                          style:
                              Theme.of(context).textTheme.bodyLarge!.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color:
                                        item.labelColor ?? AppColor.darkColor,
                                  ),
                        ),
                      ),
                      if (item.trailing != null) item.trailing!,
                      if (item.trailing == null)
                        Icon(Icons.chevron_right_rounded,
                            color: AppColor.lightColor, size: 20),
                    ],
                  ),
                ),
              ),
              if (!isLast)
                Divider(
                    height: 1,
                    indent: 70,
                    endIndent: 18,
                    color: AppColor.borderColor),
            ],
          );
        }),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.errorColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              context.read<AuthBloc>().add(LogOutRequested());
              Navigator.pushNamedAndRemoveUntil(
                  context, '/login', (route) => false);
            },
            child: const Text('Logout',
                style: TextStyle(color: AppColor.whiteColor)),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? labelColor;
  final Widget? trailing;

  _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
    this.labelColor,
    this.trailing,
  });
}
