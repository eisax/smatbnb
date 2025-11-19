// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/widgets.dart';
import 'package:smatbnb/data/model/subscription_pacakage_model.dart';

/// Legacy multi-gateway helper. Left as a no-op so older call sites compile,
/// but actual payments are handled via Ecocash only.
class PaymentGatways {
  static void openEnabled(
    BuildContext context,
    dynamic price,
    SubscriptionPackageModel package,
  ) {
    // No-op: all online payments now use Ecocash via PaymentService.
  }
}
