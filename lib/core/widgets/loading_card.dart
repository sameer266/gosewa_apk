import 'package:flutter/material.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:lottie/lottie.dart';

class LoadingCard extends StatelessWidget {
  final String? message;
  const LoadingCard({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: ColoredBox(
        color: AppColor.backgroundLight,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LottieBuilder.asset(
                'assets/images/bus_loading.json',
                height: 120,
                width: 120,
              ),
              if (message != null) ...[
                const SizedBox(height: 12),
                Text(
                  message!,
                  style: TextStyle(
                    color: AppColor.lightColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
