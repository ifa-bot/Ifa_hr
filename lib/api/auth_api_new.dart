// lib/api/auth_api_new.dart
import 'package:dio/dio.dart';

class AuthApiService {
  static const String baseUrl = 'https://ifayacapi.theworkpc.com/api';
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // Search employee by ID (empcd, empno, or empid)
  static Future<Map<String, dynamic>?> searchEmployeeById(String id) async {
    try {
      print('🔍 Searching employee by code: $id');

      final response = await _dio.get('$baseUrl/reports/searchEmployee/$id');

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;

        // Check if we have valid employee data
        if (data['recordsets'] != null &&
            data['recordsets'] is List &&
            data['recordsets'].isNotEmpty &&
            data['recordsets'][0] is List &&
            (data['recordsets'][0] as List).isNotEmpty) {
          final employeeData =
              (data['recordsets'][0] as List)[0] as Map<String, dynamic>;
          print(
            '✅ Employee found via searchEmployee: ${employeeData['empname']}',
          );
          return employeeData;
        }
      }

      print('⚠️ No employee found for ID: $id');
      return null;
    } catch (e) {
      print('❌ Error searching employee: $e');
      return null;
    }
  }

  // Get header menu using empno (NOT empcd)
  static Future<Map<String, dynamic>?> getHeaderMenu(String empno) async {
    try {
      print('📡 Fetching header menu for empno: $empno');

      final response = await _dio.get(
        '$baseUrl/emp/Menu/getHrHeaderMenu/$empno',
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;

        // Handle string response "Oops!!! Required data not found..."
        if (data is String) {
          print('⚠️ API returned string: $data');
          return null;
        }

        // Check if we have valid menu data
        if (data['recordsets'] != null &&
            data['recordsets'] is List &&
            data['recordsets'].isNotEmpty) {
          print('✅ Found header menu for empno: $empno');
          return data;
        }
      }

      print('⚠️ No header menu found for empno: $empno');
      return null;
    } catch (e) {
      print('❌ Error loading header menu: $e');
      return null;
    }
  }

  // Get submenu using empno and subCategory
  static Future<Map<String, dynamic>?> getSubMenu(
    String empno,
    int subCategory,
  ) async {
    try {
      print('📡 Fetching submenu for empno: $empno, category: $subCategory');

      final response = await _dio.get(
        '$baseUrl/emp/menu/getHrSubMenu/$empno/$subCategory',
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;

        // Handle string response
        if (data is String) {
          print('⚠️ API returned string: $data');
          return null;
        }

        // Check if we have valid submenu data
        if (data['recordsets'] != null &&
            data['recordsets'] is List &&
            data['recordsets'].isNotEmpty) {
          print(
            '✅ Found ${(data['recordsets'][0] as List).length} submenu items for category: $subCategory',
          );
          return data;
        }
      }

      print('⚠️ No submenu found for empno: $empno, category: $subCategory');
      return null;
    } catch (e) {
      print('❌ Error loading submenu: $e');
      return null;
    }
  }

  // Get shifts for dropdown
  static Future<Map<String, dynamic>> getShifts() async {
    try {
      final response = await _dio.get('$baseUrl/shifts');
      return response.data ??
          {
            'recordsets': [[]],
          };
    } catch (e) {
      print('❌ Error loading shifts: $e');
      return {
        'recordsets': [[]],
      };
    }
  }

  // Get divisions for dropdown
  static Future<Map<String, dynamic>> getDivisionMaster() async {
    try {
      final response = await _dio.get('$baseUrl/division-master');
      return response.data ??
          {
            'recordsets': [[]],
          };
    } catch (e) {
      print('❌ Error loading divisions: $e');
      return {
        'recordsets': [[]],
      };
    }
  }

  // Update employee profile
  static Future<Map<String, dynamic>?> updateEmployeeProfile({
    required String empcd,
    required String password,
    required int shiftId,
    required int userGroupCode,
    required int divisionId,
    required int geoFenceType,
  }) async {
    try {
      final response = await _dio.post(
        '$baseUrl/employee/update-profile',
        data: {
          'empcd': empcd,
          'password': password,
          'shift_id': shiftId,
          'user_group_code': userGroupCode,
          'division_id': divisionId,
          'geo_fence_type': geoFenceType,
        },
      );

      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      print('❌ Error updating profile: $e');
      return null;
    }
  }

  // Check-in functionality
  static Future<Map<String, dynamic>?> checkIn({
    required String empno,
    required String empcd,
    required double latitude,
    required double longitude,
    required String checkInTime,
  }) async {
    try {
      final response = await _dio.post(
        '$baseUrl/attendance/check-in',
        data: {
          'empno': empno,
          'empcd': empcd,
          'latitude': latitude,
          'longitude': longitude,
          'check_in_time': checkInTime,
        },
      );

      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      print('❌ Error during check-in: $e');
      return null;
    }
  }

  // Check-out functionality
  static Future<Map<String, dynamic>?> checkOut({
    required String empno,
    required String empcd,
    required double latitude,
    required double longitude,
    required String checkOutTime,
  }) async {
    try {
      final response = await _dio.post(
        '$baseUrl/attendance/check-out',
        data: {
          'empno': empno,
          'empcd': empcd,
          'latitude': latitude,
          'longitude': longitude,
          'check_out_time': checkOutTime,
        },
      );

      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      print('❌ Error during check-out: $e');
      return null;
    }
  }
}
