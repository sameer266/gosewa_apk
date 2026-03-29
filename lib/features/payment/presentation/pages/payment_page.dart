import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/config/constants/colors.dart';
import 'package:gosewabooking/core/constants/images.dart';
import 'package:gosewabooking/core/widgets/custom_toast.dart';
import 'package:gosewabooking/features/payment/data/models/data_for_payment.dart';
import 'package:gosewabooking/features/payment/data/services/payment_services.dart';
import 'package:gosewabooking/features/payment/presentation/bloc/payment/payment_bloc.dart';
import 'package:gosewabooking/features/home/presentation/pages/root_page.dart';
import 'package:gosewabooking/features/payment/presentation/pages/status_pages.dart';
import 'package:intl/intl.dart';
import 'package:khalti_checkout_flutter/khalti_checkout_flutter.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final PaymentServices _paymentServices = PaymentServices();

  bool _khaltiSelected = false;
  bool _isLoading = false;
  DataForPayment? _bookingData;
  Khalti? _khalti;

  // ── Initialize Khalti SDK once we have pidx ───────────────────────────
  Future<void> _initKhalti(DataForPayment data) async {
    final pidx = data.pidx ?? '';
    if (pidx.isEmpty) {
      log('[Khalti] No pidx returned from backend');
      if (mounted) {
        CustomToast.show(
          context: context,
          type: ToastType.error,
          message: 'Could not initiate payment. Please try again.',
        );
      }
      return;
    }

    try {
      final payConfig = KhaltiPayConfig(
        publicKey: 'a2f746730d854483a5f605d0b2f74f8e', // Synced with backend .env
        pidx: pidx,
        environment: Environment.test,
      );

      final khalti = await Khalti.init(
        enableDebugging: true,
        payConfig: payConfig,

        // ── Payment completed ─────────────────────────────────────────
        onPaymentResult: (result, inst) async {
          log('[Khalti] onPaymentResult: ${result.payload?.status}');
          inst.close(context);

          final status = result.payload?.status ?? '';

          if (status == 'Completed') {
            setState(() => _isLoading = true);

            // Tell Django: payment succeeded — verify with Khalti + confirm booking
            final confirmResult = await _paymentServices.onPaymentSuccess(
              data.bookingId.toString(),
              data.totalPrice ?? 0,         // rupees
              result.payload?.transactionId ?? '',
              pidx: pidx,
            );

            setState(() => _isLoading = false);

            confirmResult.fold(
              (error) {
                log('[Khalti] Backend confirmation failed: $error');
                if (mounted) {
                  CustomToast.show(
                    context: context,
                    type: ToastType.error,
                    message: 'Payment done but confirmation failed: $error',
                  );
                }
              },
              (_) {
                log('[Khalti] Booking confirmed!');
                if (mounted) {
                  CustomToast.show(
                    context: context,
                    type: ToastType.success,
                    message: 'Booking confirmed! Welcome aboard.',
                  );
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RootHomePage(initialIndex: 1),
                    ),
                    (route) => false,
                  );
                }
              },
            );
          } else {
            log('[Khalti] Payment not completed — status: $status');
            if (mounted) {
              CustomToast.show(
                context: context,
                type: ToastType.error,
                message: 'Payment not completed (status: $status). Try again.',
              );
            }
          }
        },

        // ── SDK messages / interruptions ──────────────────────────────
        onMessage: (inst,
            {description,
            statusCode,
            event,
            needsPaymentConfirmation}) async {
          log('[Khalti] onMessage: $description | $statusCode | $event');
          if (needsPaymentConfirmation == true) {
            await inst.verify();
            return;
          }
          inst.close(context);
          if (mounted) {
            CustomToast.show(
              context: context,
              type: ToastType.error,
              message: description?.toString() ?? 'Payment was interrupted.',
            );
          }
        },

        onReturn: () => log('[Khalti] onReturn'),
      );

      if (mounted) {
        setState(() => _khalti = khalti);
        log('[Khalti] Initialized — ready to open');
      }
    } catch (e) {
      log('[Khalti] Init error: $e');
      if (mounted) {
        CustomToast.show(
          context: context,
          type: ToastType.error,
          message: 'Failed to initialize payment. Please try again.',
        );
      }
    }
  }

  // ── Pay button ────────────────────────────────────────────────────────
  void _onPayPressed() {
    if (_isLoading || _khalti == null) return;
    _khalti!.open(context);
  }

  // ── Build ─────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: AppColor.primary, size: 20),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Confirm Payment',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium!
                            .copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColor.primary,
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            Expanded(
              child: BlocConsumer<PaymentBloc, PaymentState>(
                listener: (context, state) async {
                  if (state is BookingSuccess) {
                    _bookingData = state.dataNeededForPayment;
                    await _initKhalti(state.dataNeededForPayment);
                  }
                  if (state is BookingError) {
                    if (mounted) {
                      CustomToast.show(
                        context: context,
                        type: ToastType.error,
                        message: state.errorMessage,
                      );
                    }
                  }
                },
                builder: (context, state) {
                  if (state is BookingLoading || state is PaymentInitial) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Processing your booking...'),
                        ],
                      ),
                    );
                  }

                  if (state is BookingError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline,
                                color: Colors.red, size: 48),
                            const SizedBox(height: 16),
                            Text(
                              state.errorMessage,
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(color: AppColor.lightColor),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Go Back'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (state is BookingSuccess) {
                    return _buildBody(context, state.dataNeededForPayment);
                  }

                  return const Center(child: CircularProgressIndicator());
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, DataForPayment data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),

          // Booking Details
          _sectionLabel(context, 'Booking Details'),
          _infoCard(context, [
            _infoRow(context, 'Route',
                '${data.source ?? ''} → ${data.destination ?? ''}'),
            _infoRow(context, 'Bus No.', data.busNumber ?? ''),
            _infoRow(
                context, 'Seats', (data.seat?.join(', ') ?? '').toUpperCase()),
            _infoRow(
              context,
              'Date',
              data.bookedAt != null
                  ? DateFormat('MMM d, yyyy').format(data.bookedAt!)
                  : '',
            ),
            _infoRow(
                context, 'Status', (data.bookingStatus ?? '').toUpperCase()),
          ]),
          const SizedBox(height: 16),

          // Payment Details
          _sectionLabel(context, 'Payment Details'),
          _infoCard(context, [
            _infoRow(context, 'No. of Seats', '${data.totalSeat ?? 0}'),
            _infoRow(context, 'Fare per Seat',
                'Rs. ${data.pricePerSeat?.toStringAsFixed(0) ?? 0}'),
            const Divider(height: 20),
            _infoRow(
              context,
              'Total Amount',
              'Rs. ${data.totalPrice?.toStringAsFixed(0) ?? 0}',
              bold: true,
            ),
          ]),
          const SizedBox(height: 16),

          // Payment Method
          _sectionLabel(context, 'Choose Payment Method'),
          GestureDetector(
            onTap: () => setState(() => _khaltiSelected = !_khaltiSelected),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColor.whiteColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      _khaltiSelected ? AppColor.primary : AppColor.borderColor,
                  width: _khaltiSelected ? 2 : 1,
                ),
                boxShadow: _khaltiSelected
                    ? [
                        BoxShadow(
                          color: AppColor.primary.withValues(alpha: 0.12),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.asset(khaltiIcon, height: 36),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Khalti',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall!
                              .copyWith(fontWeight: FontWeight.w700)),
                      Text('Digital wallet & cards',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall!
                              .copyWith(color: AppColor.lightColor)),
                    ],
                  ),
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _khaltiSelected
                        ? const Icon(Icons.check_circle_rounded,
                            color: AppColor.primary,
                            size: 24,
                            key: ValueKey('checked'))
                        : Container(
                            key: const ValueKey('unchecked'),
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: AppColor.borderColor, width: 2),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Pay button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: (_khaltiSelected && !_isLoading && _khalti != null)
                  ? _onPayPressed
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary,
                disabledBackgroundColor: AppColor.borderColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white),
                    )
                  : Text(
                      _khaltiSelected
                          ? 'Pay Rs. ${data.totalPrice?.toStringAsFixed(0) ?? 0} via Khalti'
                          : 'Select a payment method',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 12),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline_rounded,
                    size: 13, color: AppColor.lightColor),
                const SizedBox(width: 4),
                Text(
                  'Secured by Khalti',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall!
                      .copyWith(color: AppColor.lightColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title,
          style: Theme.of(context)
              .textTheme
              .titleSmall!
              .copyWith(fontWeight: FontWeight.w700)),
    );
  }

  Widget _infoCard(BuildContext context, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.borderColor),
      ),
      child: Column(children: children),
    );
  }

  Widget _infoRow(BuildContext context, String label, String value,
      {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium!
                  .copyWith(color: AppColor.lightColor)),
          Text(value,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                    color: bold ? AppColor.primary : AppColor.darkColor,
                  )),
        ],
      ),
    );
  }
}
