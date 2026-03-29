import 'package:flutter/material.dart';
import 'package:gosewabooking/core/constants/global_variables.dart';
import 'package:gosewabooking/core/widgets/custom_button.dart';

class PaymentStatusWidget extends StatelessWidget {
  final String status;
  final VoidCallback onPressed;

  const PaymentStatusWidget({
    super.key,
    required this.status,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    GlobalVariables.init(context);
    Color circleColor;
    IconData icon;
    String buttonText;

    switch (status.toLowerCase()) {
      case "completed":
        circleColor = Colors.green;
        icon = Icons.check_circle;
        buttonText = "View Ticket";
        break;
      case "pending":
        circleColor = Color.fromARGB(255, 255, 191, 62);
        icon = Icons.hourglass_empty;
        buttonText = "Go to Bookings";
        break;
      // case "payment failed":
      //   circleColor = Colors.red;
      //   icon = Icons.cancel_outlined;
      //   buttonText = "Go Back";
      //   break;
      default:
        circleColor = Colors.red;
        icon = Icons.cancel_outlined;
        buttonText = "Retry";
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: circleColor.withValues(alpha: 0.2),
            ),
            padding: const EdgeInsets.all(10),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: circleColor,
              ),
              padding: const EdgeInsets.all(21),
              child: Icon(icon, size: 50, color: Colors.white),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            status,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            getDescription(status),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey[700]),
          ),
          SizedBox(height: GlobalVariables.screenHeight * 0.25),
          CustomButton(text: buttonText, onPressed: onPressed)
        ],
      ),
    );
  }

  String getDescription(String status) {
    switch (status.toLowerCase()) {
      case "completed":
        return "Your payment is processed and your ticket is confirmed!";
      case "pending":
        return "Your payment is pending. Please wait before making another attempt.";
      default:
        return "Your payment has failed. Please try again later.";
    }
  }
}
