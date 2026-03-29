// import 'package:flutter/material.dart';
// import 'package:gosewabooking/config/constants/colors.dart';
// import 'package:gosewabooking/core/constants/images.dart';
// import 'package:gosewabooking/core/widgets/payment_status_widget.dart';
// import 'package:gosewabooking/features/payment/data/services/payment_services.dart';
// import 'package:khalti_checkout_flutter/khalti_checkout_flutter.dart';
// import 'dart:developer';

// class PayWithKhaltiPage extends StatefulWidget {
//   const PayWithKhaltiPage({super.key, required this.pidx});
//   final String pidx;
//   @override
//   State<PayWithKhaltiPage> createState() => _PayWithKhaltiPageState();
// }

// class _PayWithKhaltiPageState extends State<PayWithKhaltiPage> {
//   late final Future<Khalti?> khalti;

//   String pidx =
//       'ZyzCEMLFz2QYFYfERGh8LE'; // Should be generated via a server-side POST request.

//   PaymentResult? paymentResult;

//   @override
//   void initState() {
//     super.initState();
//     final payConfig = KhaltiPayConfig(
//       publicKey:
//           '4372f60a67114b948e34b4db4fcc405e', 
//       pidx: widget.pidx,
//       environment: Environment.test,
//     );

//     khalti = Khalti.init(
//       enableDebugging: true,
//       payConfig: payConfig,
//       onPaymentResult: (paymentResult, khalti) {
//         log(paymentResult.toString());
//         setState(() {
//           this.paymentResult = paymentResult;
//         });
//         khalti.close(context);
//       },
//       onMessage: (
//         khalti, {
//         description,
//         statusCode,
//         event,
//         needsPaymentConfirmation,
//       }) async {
//         log(
//           'Description: $description, Status Code: $statusCode, Event: $event, NeedsPaymentConfirmation: $needsPaymentConfirmation',
//         );
//         khalti.close(context);
//       },
//       onReturn: () => log('Successfully redirected to return_url.'),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     PaymentServices paymentServices = PaymentServices();
//     int? paymentSelectedIndex;
//     List payemntMethods = [khaltiIcon];

//     if (paymentResult != null) {
//       if (paymentResult!.payload!.status == "Completed") {
//         String bookingId = paymentResult!.payload!.purchaseOrderId ?? '';
//         num priceAmount = paymentResult!.payload!.totalAmount;
//         String transactionId = paymentResult!.payload!.transactionId ?? '';
//         paymentServices.onPaymentSuccess(bookingId, priceAmount, transactionId);
//       }

//       return Scaffold(
//         body: Expanded(
//           child: PaymentStatusWidget(
//             status: paymentResult!.payload!.status ?? '',
//             onPressed: () {
//               Navigator.pushNamedAndRemoveUntil(
//                   context, '/root', (route) => false);
//             },
//           ),
//         ),
//       );
//     } else {
//       return Scaffold(
//         backgroundColor: AppColor.backgroundLight,
//         appBar: AppBar(
//           toolbarHeight: 00,
//           backgroundColor: AppColor.primary,
//         ),
//         body: Column(
//           children: [
//             SizedBox(
//               height: 70,
//               width: double.infinity,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   SizedBox(
//                     height: 70,
//                     width: 90,
//                     child: IconButton(
//                       onPressed: () {
//                         Navigator.pop(context);
//                       },
//                       icon: Center(
//                         child: Icon(
//                           Icons.arrow_back_ios,
//                           color: AppColor.primary,
//                         ),
//                       ),
//                     ),
//                   ),
//                   Center(
//                     child: Text(
//                       "Payment",
//                       style: Theme.of(context).textTheme.titleMedium!.copyWith(
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                             color: AppColor.primary,
//                           ),
//                     ),
//                   ),
//                   SizedBox(
//                     height: 70,
//                     width: 90,
//                   ),
//                 ],
//               ),
//             ),
//             FutureBuilder(
//               future: khalti,
//               initialData: null,
//               builder: (context, snapshot) {
//                 final khaltiSnapshot = snapshot.data;
//                 if (khaltiSnapshot == null) {
//                   return const CircularProgressIndicator.adaptive();
//                 }

//                 return Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const SizedBox(height: 120),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 30),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             "Pay using :",
//                             style: Theme.of(context)
//                                 .textTheme
//                                 .titleMedium!
//                                 .copyWith(
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                           ),
//                           SizedBox(height: 8),
//                           Container(
//                             padding: EdgeInsets.all(16),
//                             decoration: BoxDecoration(
//                               color: AppColor.whiteColor,
//                               borderRadius: BorderRadius.circular(6),
//                             ),
//                             child: Wrap(
//                               children:
//                                   List.generate(payemntMethods.length, (index) {
//                                 return InkWell(
//                                   onTap: () {
//                                     setState(() {
//                                       paymentSelectedIndex = index;
//                                       khaltiSnapshot.open(context);
//                                     });
//                                   },
//                                   child: Container(
//                                     height: 70,
//                                     margin: EdgeInsets.symmetric(horizontal: 4),
//                                     padding: EdgeInsets.all(8),
//                                     decoration: BoxDecoration(
//                                       borderRadius: BorderRadius.circular(6),
//                                       border: Border.all(
//                                           width: 2,
//                                           color: paymentSelectedIndex == index
//                                               ? AppColor.primary
//                                               : AppColor.borderColor),
//                                     ),
//                                     child: Image.asset(payemntMethods[index]),
//                                   ),
//                                 );
//                               }),
//                             ),
//                           ),
//                           SizedBox(height: 16),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 120),
//                   ],
//                 );
//               },
//             ),
//           ],
//         ),
//       );
//     }
//   }
// }
