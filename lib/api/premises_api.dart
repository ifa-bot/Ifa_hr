import 'package:dio/dio.dart';

import '../utils/api_endpoints.dart';
import 'auth_api.dart';
import 'dio_client.dart';

class PremisesApi {
  static final Dio dio = DioClient.dio;

  static Future<Map<String, dynamic>> fetchAllPremises() async {
    try {
      print('🏢 Fetching all premises via PremisesApi');
      return await AuthApi.getAllPremises();
    } catch (e) {
      print('❌ Error in PremisesApi.fetchAllPremises: $e');
      return {
        'success': false,
        'message': 'Error fetching premises: $e',
        'data': null,
      };
    }
  }

  static Future<Map<String, dynamic>> fetchPremisesJobs(
    String premiseId,
  ) async {
    try {
      print('🏗️ Fetching jobs for premise: $premiseId via PremisesApi');
      return await AuthApi.getPremiseJobs(premiseId);
    } catch (e) {
      print('❌ Error in PremisesApi.fetchPremisesJobs: $e');
      return {
        'success': false,
        'message': 'Error fetching premises jobs: $e',
        'data': null,
      };
    }
  }

  static Future<Map<String, dynamic>> getAllPremisesDirect() async {
    try {
      print('🏢 Fetching all premises directly');
      print('📡 Endpoint: ${ApiEndpoints.allPremises}');

      final Response response = await dio.get(
        ApiEndpoints.allPremises,
        options: Options(responseType: ResponseType.json),
      );

      print('📡 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return {'success': true, 'data': response.data, 'message': 'Success'};
      } else {
        return {
          'success': false,
          'message': 'Failed to fetch premises: ${response.statusCode}',
          'data': null,
        };
      }
    } on DioException catch (e) {
      print('❌ Dio error in getAllPremisesDirect: ${e.message}');
      return {
        'success': false,
        'message': 'Network error: ${e.message}',
        'data': null,
      };
    }
  }

  static Future<Map<String, dynamic>> getPremiseJobsDirect(
    String premiseId,
  ) async {
    try {
      print('🏗️ Fetching jobs for premise: $premiseId directly');
      print('📡 Endpoint: ${ApiEndpoints.premiseJobs}/$premiseId');

      final Response response = await dio.get(
        '${ApiEndpoints.premiseJobs}/$premiseId',
        options: Options(responseType: ResponseType.json),
      );

      print('📡 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return {'success': true, 'data': response.data, 'message': 'Success'};
      } else {
        return {
          'success': false,
          'message': 'Failed to fetch premise jobs: ${response.statusCode}',
          'data': null,
        };
      }
    } on DioException catch (e) {
      print('❌ Dio error in getPremiseJobsDirect: ${e.message}');
      return {
        'success': false,
        'message': 'Network error: ${e.message}',
        'data': null,
      };
    }
  }
}
