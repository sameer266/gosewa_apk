import 'package:flutter/material.dart';
import 'package:gosewabooking/core/constants/global_variables.dart';
import 'package:gosewabooking/core/widgets/custom_button.dart';

class ErrorStatusWidget extends StatelessWidget {
  final String errorType;
  final VoidCallback onPressed;

  const ErrorStatusWidget({
    super.key,
    required this.errorType,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    GlobalVariables.init(context);
    IconData icon;
    String title;
    String description;

    switch (errorType.toLowerCase()) {
      case "authentication":
        icon = Icons.lock_outline;
        title = "Authentication Error";
        description =
            "Your session has expired or you are not authorized. Please sign in again.";
        break;
      case "network":
        icon = Icons.wifi_off;
        title = "Network Error";
        description =
            "Unable to connect to the server. Please check your internet connection.";
        break;
      case "unknown":
      default:
        icon = Icons.error_outline;
        title = "Something Went Wrong";
        description = "An unexpected error occurred. Please try again later.";
    }

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red.withValues(alpha: 0.2),
              ),
              padding: const EdgeInsets.all(10),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red,
                ),
                padding: const EdgeInsets.all(21),
                child: Icon(icon, size: 50, color: Colors.white),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            ),
            SizedBox(height: GlobalVariables.screenHeight * 0.25),
            CustomButton(text: "Retry", onPressed: onPressed)
          ],
        ),
      ),
    );
  }
}
