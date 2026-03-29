import 'package:flutter/material.dart';
import 'package:gosewabooking/config/constants/colors.dart';

class NoBusCard extends StatelessWidget {
  final String displayText;
  const NoBusCard({super.key,required this.displayText});

  @override
  Widget build(BuildContext context) {
    return Container(
        color: AppColor.backgroundLight,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/no_bus.png',
                  height: 100,
                  width: 100,
                ),
                SizedBox(
                  height: 16,
                ),
                Text(
                  displayText,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColor.secondary,
                      ),
                ),
              ],
            ),
          ),
        ),
    );
  }
}
