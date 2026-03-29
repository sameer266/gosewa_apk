import 'package:flutter/material.dart';
import 'package:gosewabooking/config/constants/colors.dart';

class NoInternetCard extends StatelessWidget {
  final String displayText;
  const NoInternetCard({super.key, required this.displayText});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        color: AppColor.backgroundLight,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(child: SizedBox()),
                Icon(
                  Icons.wifi_off,
                  size: 50,
                  color: AppColor.primary,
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
                Expanded(child: SizedBox()),
                SizedBox(
                  width: 200,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      'Retry',
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColor.whiteColor,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}