import 'dart:developer';

import 'package:smatbnb/data/model/subscription_pacakage_model.dart';
import 'package:smatbnb/exports/main_export.dart';
import 'package:smatbnb/utils/payment/lib/payment.dart';

class EcocashPay extends Payment {
  late SubscriptionPackageModel? _model;
  String? paymentTransactionID;

  @override
  EcocashPay setPackage(SubscriptionPackageModel modal) {
    _model = modal;
    return this;
  }

  Future<bool> _createPaymentIntent(BuildContext context) async {
    try {
      final response = await Api.post(
        url: Api.createPaymentIntent,
        parameter: {
          'platform_type': 'app',
          'package_id': _model!.id,
        },
      );

      if (response['error'] == false) {
        // Store transaction id if present
        try {
          paymentTransactionID = response['data']['payment_intent']
                  ['payment_transaction_id']
              ?.toString();
        } catch (e) {
          log('Ecocash payment_transaction_id missing: $e');
        }

        await HelperUtils.showSnackBarMessage(
          context,
          'ecocashIntentCreated'.translate(context),
        );
        return true;
      } else {
        await HelperUtils.showSnackBarMessage(
          context,
          response['message']?.toString() ??
              UiUtils.translate(context, 'purchaseFailed'),
        );
        return false;
      }
    } catch (e) {
      await HelperUtils.showSnackBarMessage(
        context,
        'Failed to create Ecocash intent: $e',
      );
      return false;
    }
  }

  Future<void> _paymentTransactionFail() async {
    if (paymentTransactionID == null || paymentTransactionID!.isEmpty) {
      return;
    }
    try {
      await Api.post(
        url: Api.paymentTransactionFail,
        useAuthToken: true,
        parameter: {
          'payment_transaction_id': paymentTransactionID,
        },
      );
    } catch (e) {
      log('Failed to cancel Ecocash payment transaction: $e');
    }
  }

  @override
  Future<void> pay(BuildContext context) async {
    final success = await _createPaymentIntent(context);
    if (!success) {
      await _paymentTransactionFail();
      emit(Failure(message: 'Ecocash intent failed'));
      return;
    }

    // Backend will handle the rest of the Ecocash flow.
    emit(Success(message: 'Ecocash intent created'));
  }

  @override
  Future<void> onEvent(
    BuildContext context,
    covariant PaymentStatus currentStatus,
  ) async {
    // For Ecocash we do not automatically refresh subscriptions here,
    // backend will update package after payment completion.
  }
}
