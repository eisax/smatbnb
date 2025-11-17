import 'dart:convert';

import 'package:smatbnb/utils/hive_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalization {
  AppLocalization(this.locale);
  final Locale locale;

  late Map<String, String> _localizedValues;
  static AppLocalization? of(BuildContext context) {
    return Localizations.of(context, AppLocalization);
  }

  Future<dynamic> loadJson() async {
    final jsonStringValues =
        await rootBundle.loadString('assets/languages/template.json');
    var mappedJson = <String, dynamic>{};

    final languageIsNull = HiveUtils.getLanguage() == null ||
        HiveUtils.getLanguage()['data'] == null;
    if (languageIsNull) {
      mappedJson = json.decode(jsonStringValues) as Map<String, dynamic>;
    } else {
      mappedJson = Map<String, dynamic>.from(
        HiveUtils.getLanguage()['data'] as Map<dynamic, dynamic>,
      );
    }
    _localizedValues =
        mappedJson.map((key, value) => MapEntry(key, value.toString()));
  }

  String? getTranslatedValues(String? key) {
    return _localizedValues[key!];
  }

  static const LocalizationsDelegate<AppLocalization> delegate =
      _AppLocalizationDelegate();
}

class _AppLocalizationDelegate extends LocalizationsDelegate<AppLocalization> {
  const _AppLocalizationDelegate();


  @override
  bool isSupported(Locale locale) {
    return true;
  }

  @override
  Future<AppLocalization> load(Locale locale) async {
    final localization = AppLocalization(locale);
    await localization.loadJson();
    return localization;
  }

  @override
  bool shouldReload(LocalizationsDelegate<AppLocalization> old) {
    return true;
  }
}
