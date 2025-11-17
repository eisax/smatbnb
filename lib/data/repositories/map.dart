// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'package:smatbnb/exports/main_export.dart';

class GMap {
  static Future<List<PropertyModel>> getNearByProperty(
    String city,
    String latitude,
    String longitude,
  ) async {
    try {
      final response = await Api.get(
        url: Api.getNearByProperties,
        queryParameters: {
          'city': city,
          'latitude': latitude,
          'longitude': longitude,
        },
        useAuthToken: false,
      );
      response.mlog('City response');
      final points = (response['data'] as List).map((e) {
        return PropertyModel.fromMap(e as Map<String, dynamic>? ?? {});
      }).toList();
      return points;
    } catch (e) {
      rethrow;
    }
  }
}