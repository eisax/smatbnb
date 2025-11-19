// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'dart:developer';

import 'package:smatbnb/exports/main_export.dart';
import 'package:smatbnb/utils/encryption/rsa.dart';

class GetApiKeysCubit extends Cubit<GetApiKeysState> {
  GetApiKeysCubit() : super(GetApiKeysInitial());

  Future<void> fetch() async {
    try {
      emit(GetApiKeysInProgress());

      final result = await Api.get(
        url: Api.getPaymentApiKeys,
        queryParameters: {},
      );

      final data = result['data'] as List;
      final bankTransferStatus = _getDataFromKey(data, 'bank_transfer_status');
      final ecocashStatus = _getDataFromKey(data, 'ecocash_status');

      // Ecocash is the only supported online payment method now
      var enabledGatway = '';
      if (ecocashStatus?.toString() == '1') {
        enabledGatway = 'ecocash';
      }

      emit(
        GetApiKeysSuccess(
          bankTransferStatus: bankTransferStatus?.toString() ?? '',
          razorPayKey: '',
          enabledPaymentGatway: enabledGatway,
          razorPaySecret: '',
          paystackPublicKey: '',
          paystackCurrency: '',
          paystackSecret: '',
          stripeCurrency: '',
          stripePublishableKey: '',
          stripeSecretKey: '',
          flutterwaveStatus: '',
        ),
      );
    } catch (e) {
      emit(GetApiKeysFail(e.toString()));
    }
  }

  void setAPIKeys() {
    //setKeys
    if (state is GetApiKeysSuccess) {
      final st = state as GetApiKeysSuccess;

      // Only Ecocash is used as online payment gateway
      AppSettings.enabledPaymentGatway = st.enabledPaymentGatway;
    }
    if (state is GetApiKeysFail) {
      log((state as GetApiKeysFail).error.toString(), name: 'API KEY FAIL');
    }
  }

  dynamic _getDataFromKey(List<dynamic> data, String key) {
    try {
      return data.where((element) => element['type'] == key).first['data'];
    } catch (e) {
      if (e.toString().contains('Bad state')) {
        log('The key>>> $key is not comming from API');
      }
    }
  }
}

abstract class GetApiKeysState {}

class GetApiKeysInitial extends GetApiKeysState {}

class GetApiKeysInProgress extends GetApiKeysState {}

class GetApiKeysSuccess extends GetApiKeysState {
  final String bankTransferStatus;
  final String razorPayKey;
  final String razorPaySecret;
  final String paystackPublicKey;
  final String paystackSecret;
  final String paystackCurrency;
  final String enabledPaymentGatway;
  final String stripeCurrency;
  final String stripePublishableKey;
  final String stripeSecretKey;
  final String flutterwaveStatus;
  GetApiKeysSuccess({
    required this.bankTransferStatus,
    required this.razorPayKey,
    required this.razorPaySecret,
    required this.paystackPublicKey,
    required this.paystackSecret,
    required this.paystackCurrency,
    required this.enabledPaymentGatway,
    required this.stripeCurrency,
    required this.stripePublishableKey,
    required this.stripeSecretKey,
    required this.flutterwaveStatus,
  });

  @override
  String toString() {
    return 'GetApiKeysSuccess(razorPayKey: $razorPayKey, razorPaySecret: $razorPaySecret, paystackPublicKey: $paystackPublicKey, paystackSecret: $paystackSecret, paystackCurrency: $paystackCurrency, enabledPaymentGatway: $enabledPaymentGatway, stripeCurrency: $stripeCurrency, stripePublishableKey: $stripePublishableKey, stripeSecretKey: $stripeSecretKey, flutterwaveStatus: $flutterwaveStatus)';
  }
}

class GetApiKeysFail extends GetApiKeysState {
  final dynamic error;
  GetApiKeysFail(this.error);
}
