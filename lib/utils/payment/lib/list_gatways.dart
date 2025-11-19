import 'package:smatbnb/utils/payment/gatways/ecocash_pay.dart';
import 'package:smatbnb/utils/payment/lib/gatway.dart';

List<Gatway> gatways = [
  Gatway(key: 'ecocash', instance: EcocashPay()),
];
