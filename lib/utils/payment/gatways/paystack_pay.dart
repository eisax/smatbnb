import 'dart:developer';

import 'package:smatbnb/data/model/subscription_pacakage_model.dart';
import 'package:smatbnb/exports/main_export.dart';
import 'package:smatbnb/utils/payment/gatways/paystack.dart';
import 'package:smatbnb/utils/payment/lib/payment.dart';
import 'package:smatbnb/utils/payment/lib/purchase_package.dart';

class Paystack extends Payment {
  SubscriptionPackageModel? _modal;
  @override
  void pay(BuildContext context) {
    if (_modal == null) {
      log('Please set modal');
    }
    isPaymentGatewayOpen = true;
    Navigator.push<dynamic>(
      context,
      CupertinoPageRoute(
        builder: (context) {
          return PaystackWidget(
            pacakge: _modal!,
            onSuccess: (msg) {
              Navigator.pop(context, {
                'msg': msg,
                'type': 'success',
              });
            },
            onFail: (msg) {
              Navigator.pop(context, {'msg': msg, 'type': 'fail'});
            },
          );
        },
      ),
    ).then((value) {
      isPaymentGatewayOpen = false;
      if (value != null && value is bool) {
        HelperUtils.showSnackBarMessage(
          context,
          value == true ? '' : 'Payment Failed',
        );
        return;
      }
      if (value != null) {
        Future.delayed(
          const Duration(milliseconds: 1000),
          () {
            UiUtils.showBlurredDialoge(
              context,
              dialog: BlurredDialogBox(
                title: UiUtils.translate(
                  context,
                  value['type'] == 'success' ? 'success' : 'Failed',
                ),
                onAccept: () async {
                  if (value['type'] == 'success') {
                    emit(Success(message: 'Success'));
                    // _purchase(context);
                  }
                  if (value['type'] == 'Failed') {
                    emit(
                      Failure(
                        message: 'Something went wrong while making payment',
                      ),
                    );
                  }
                },
                onCancel: () {
                  if (value['type'] == 'success') {
                    emit(Success(message: 'Success'));
                  }
                  if (value['type'] == 'Failed') {
                    emit(
                      Failure(
                        message: 'Something went wrong while making payment',
                      ),
                    );
                  }
                },
                isAcceptContainesPush: true,
                content: CustomText(value['msg']?.toString() ?? ''),
              ),
            );
          },
        );
      }
    });
  }

  @override
  Paystack setPackage(SubscriptionPackageModel modal) {
    _modal = modal;
    return this;
  }

  @override
  Future<void> onEvent(
    BuildContext context,
    covariant PaymentStatus currentStatus,
  ) async {
    if (currentStatus is Success) {
      await PurchasePackage().purchase(context);
    }
  }
}
