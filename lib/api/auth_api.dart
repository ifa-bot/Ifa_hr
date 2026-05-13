import 'dart:convert';

import 'package:dio/dio.dart';

class AuthApi {
  // ✅ SINGLE DIO INSTANCE
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://ifayacapi.theworkpc.com/api',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // ================= WHOAMI =================
  static Future<Map<String, dynamic>> getWhoAmI(String empCode) async {
    try {
      final response = await dio.get('/reports/whoami/$empCode');

      if (response.statusCode == 200 && response.data is List) {
        return response.data.isNotEmpty ? response.data[0] : {};
      }
      return {};
    } catch (e) {
      print('❌ WhoAmI Error: $e');
      return {};
    }
  }
  // In auth_api.dart

  static Future<Map<String, dynamic>> getAllEmployees() async {
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      final response = await dio.get(
        'https://ifayacapi.theworkpc.com/api/hr/getallemployees',
      );

      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Failed to fetch employees');
      }
    } catch (e) {
      print('Error fetching employees: $e');
      rethrow;
    }
  }

  static Future<String> getShiftName(String shiftId) async {
    try {
      final response = await dio.get('/emp/shift/Master');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['recordsets'] is List && data['recordsets'].isNotEmpty) {
          final records = data['recordsets'][0] as List;
          for (var shift in records) {
            if (shift['SHIFT_ID'].toString() == shiftId) {
              return shift['SHIFT_DESC']?.toString() ?? 'Unknown Shift';
            }
          }
        }
      }
    } catch (e) {
      print('Error fetching shift name: $e');
    }
    return 'Shift $shiftId';
  }

  static Future<String> getPremisesName(String premisesId) async {
    try {
      final response = await dio.get('/emp/premises');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['recordsets'] is List && data['recordsets'].isNotEmpty) {
          final records = data['recordsets'][0] as List;
          for (var premises in records) {
            if (premises['PREMISESID'].toString() == premisesId) {
              return premises['PREMISESNAME']?.toString() ?? 'Unknown Premises';
            }
          }
        }
      }
    } catch (e) {
      print('Error fetching premises name: $e');
    }
    return premisesId;
  }

  static Future<List<Map<String, dynamic>>> fetchEmployeeRotation(
    String empNo, // This should be empno (like "675")
    int year,
    int month,
  ) async {
    try {
      print('📊 Fetching employee rotation for empNo: $empNo, $year-$month');
      final response = await dio.get(
        '/reports/empRotationReport/$empNo/$year/$month', // Send empNo directly
      );

      if (response.statusCode == 200) {
        // Check if response is a string with error message
        if (response.data is String) {
          if (response.data.toString().contains('Oops') ||
              response.data.toString().contains('Required data not found')) {
            return [];
          }
        }

        // Handle Map response
        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;

          // Check for 'recordset' (singular)
          if (data['recordset'] != null && data['recordset'] is List) {
            return List<Map<String, dynamic>>.from(data['recordset']);
          }

          // Check for 'recordsets' (plural)
          if (data['recordsets'] != null &&
              data['recordsets'] is List &&
              data['recordsets'].isNotEmpty) {
            final recordsets = data['recordsets'] as List;
            if (recordsets.isNotEmpty && recordsets[0] is List) {
              return List<Map<String, dynamic>>.from(recordsets[0]);
            }
          }
        }
        // Handle List response
        else if (response.data is List) {
          return List<Map<String, dynamic>>.from(response.data);
        }
      }

      return [];
    } on DioException catch (e) {
      print('❌ DioError fetching employee rotation: $e');
      return [];
    } catch (e) {
      print('❌ Error fetching employee rotation: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> getProjectBySONO(String sono) async {
    try {
      final response = await dio.get('/projects/by-sono/$sono');
      if (response.statusCode == 200 && response.data != null) {
        return Map<String, dynamic>.from(response.data);
      }
      return null;
    } catch (e) {
      print('Error getting project by SONO: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>> getWagesReport(String empId) async {
    try {
      final response = await dio.get('/REPORTS/empwages');

      if (response.statusCode == 200 && response.data != null) {
        List<dynamic> allRecords = [];

        if (response.data['recordsets'] != null &&
            response.data['recordsets'].isNotEmpty) {
          allRecords = response.data['recordsets'][0] ?? [];
        } else if (response.data['recordset'] != null) {
          allRecords = response.data['recordset'];
        }

        final filteredRecords = allRecords
            .where((record) => record['empid']?.toString() == empId)
            .toList();

        return {'success': true, 'data': filteredRecords};
      }

      return {'success': false, 'data': []};
    } catch (e) {
      print('Error fetching wages report: $e');
      return {'success': false, 'data': [], 'error': e.toString()};
    }
  }

  // ================= PROJECTS / JOBS =================
  static Future<dynamic> searchProjects(String searchTerm) async {
    try {
      final response = await dio.get('/emp/getprojobso/$searchTerm');
      return response.data;
    } catch (e) {
      print('Error searching projects: $e');
      rethrow;
    }
  }

  static Future<dynamic> getProjectsByExactMatch(String projectCode) async {
    try {
      final response = await dio.get('/emp/getprojobso/$projectCode');
      return response.data;
    } catch (e) {
      print('Error getting projects by exact match: $e');
      rethrow;
    }
  }

  static Future<List<dynamic>> getJobsByProject(String projectId) async {
    try {
      print('📡 Fetching jobs for project: $projectId');

      final response = await dio.get(
        '/emp/getprojobso/$projectId',
        options: Options(
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 60),
        ),
      );

      print('✅ Response status: ${response.statusCode}');

      if (response.statusCode != 200 || response.data == null) {
        print('⚠️ No data received');
        return [];
      }

      List<dynamic> allJobs = [];

      if (response.data is Map<String, dynamic>) {
        final Map<String, dynamic> data = response.data;

        if (data.containsKey('recordsets') && data['recordsets'] is List) {
          final recordsets = data['recordsets'] as List;
          if (recordsets.isNotEmpty && recordsets[0] is List) {
            allJobs = recordsets[0] as List<dynamic>;
            print('📊 Extracted ${allJobs.length} jobs from recordsets[0]');
          }
        } else if (data.containsKey('recordset') && data['recordset'] is List) {
          allJobs = data['recordset'] as List<dynamic>;
          print('📊 Extracted ${allJobs.length} jobs from recordset');
        }
      } else if (response.data is List) {
        allJobs = response.data as List<dynamic>;
        print('📊 Extracted ${allJobs.length} jobs from direct list');
      }

      print('✅ Returning ${allJobs.length} jobs for project $projectId');

      if (allJobs.isNotEmpty) {
        print('📋 First 3 jobs:');
        int count = allJobs.length > 3 ? 3 : allJobs.length;
        for (int i = 0; i < count; i++) {
          print(
            '   - SONO: ${allJobs[i]['sono']}, Project: ${allJobs[i]['projectid']}',
          );
        }
      }

      return allJobs;
    } on DioException catch (e) {
      print('❌ Dio Error in getJobsByProject: ${e.type}');
      if (e.response != null) {
        print('Response data: ${e.response?.data}');
        print('Response status: ${e.response?.statusCode}');
      }
      return [];
    } catch (e) {
      print('❌ Unexpected error in getJobsByProject: $e');
      return [];
    }
  }

  // ================= PREMISES =================
  static Future<Map<String, dynamic>> getAllPremises() async {
    try {
      final response = await dio.get('/emp/premises');
      return response.data;
    } catch (e) {
      print('❌ Get Premises Error: $e');
      return {};
    }
  }

  static Future<Map<String, dynamic>> addPremises(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await dio.post('/emp/addPremises', data: data);
      return response.data;
    } catch (e) {
      print('❌ Add Premises Error: $e');
      return {'success': false};
    }
  }
  // In auth_api.dart

  static Future<Map<String, dynamic>> updateEmpRate({
    required String empcd,
    required double rate,
  }) async {
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers: {'Content-Type': 'application/json'},
        ),
      );

      final response = await dio.post(
        'https://ifayacapi.theworkpc.com/api/emp/updateEmpRate',
        data: {'empcd': empcd, 'rate': rate},
      );

      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Failed to update employee rate');
      }
    } catch (e) {
      print('Error updating employee rate: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> insertEmpRate({
    required String empcd,
    required double rate,
  }) async {
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers: {'Content-Type': 'application/json'},
        ),
      );

      final response = await dio.post(
        'https://ifayacapi.theworkpc.com/api/emp/insertEmpRate',
        data: {'empcd': empcd, 'rate': rate},
      );

      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Failed to insert employee rate');
      }
    } catch (e) {
      print('Error inserting employee rate: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> updatePremises(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await dio.post('/emp/updatePremises', data: data);
      return response.data;
    } catch (e) {
      print('❌ Update Premises Error: $e');
      return {'success': false};
    }
  }

  // ================= PREMISES JOB =================
  static Future<Map<String, dynamic>> searchPremisesJob(
    Map<String, dynamic> params,
  ) async {
    try {
      final response = await dio.get(
        '/emp/searchPremisesJob',
        queryParameters: params,
      );
      return response.data;
    } catch (e) {
      print('❌ Search Premises Job Error: $e');
      return {};
    }
  }

  static Future<Map<String, dynamic>> insertPremisesJob(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await dio.post('/emp/insertPremisesJob', data: data);
      return response.data;
    } catch (e) {
      print('❌ Insert Premises Job Error: $e');
      return {'success': false};
    }
  }

  static Future<Map<String, dynamic>> updatePremisesJob(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await dio.post('/emp/updatePremisesJob', data: data);
      return response.data;
    } catch (e) {
      print('❌ Update Premises Job Error: $e');
      return {'success': false};
    }
  }

  // ================= ROTATION =================

  static Future<Map<String, dynamic>> updateEmployeeRotation({
    required String empNo,
    required String shiftId,
    required String premisesid,
    required String jobName,
    required String sono,
    required String projectId,
    required String wasDesignationId,
    required String wsDesignationName,
    required String fromDate,
    required String toDate,
    required String remark,
  }) async {
    try {
      print('📤 Updating employee rotation for empno: $empNo');
      print('URL: /emp/UpdateempRotation');

      final response = await dio.post(
        '/emp/UpdateempRotation',
        data: {
          'empid': empNo,
          'shiftid': shiftId,
          'premisesid': premisesid,
          'jobname': jobName,
          'sono': sono,
          'remark': remark,
          'wsdesignationname': wsDesignationName,
          'fromdate': fromDate,
          'todate': toDate,
        },
        options: Options(
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      if (response.statusCode == 200) {
        print('✅ Update successful for employee: $empNo');
        return {'success': true, 'data': response.data};
      } else {
        print(
          '❌ Update failed for employee: $empNo. Status: ${response.statusCode}',
        );
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      print('❌ Error updating employee $empNo: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // ================= UPDATE SINGLE ROTATION =================
  static Future<Map<String, dynamic>> updateSingleRotation({
    required String rotaId,
    required String empNo,
    required String punchDate,
    required String shiftId,
    required String premisesId,
    required String jobName,
    required String workedAs,
    required String sono,
    required String projectId,
    required String remark,
  }) async {
    try {
      final String finalSONO = (sono.isEmpty || sono == 'null') ? '' : sono;
      final String finalJobName = (jobName.isEmpty || jobName == 'null')
          ? ''
          : jobName;
      final String finalWorkedAs = (workedAs.isEmpty || workedAs == 'null')
          ? ''
          : workedAs;
      final String finalProjectId = (projectId.isEmpty || projectId == 'null')
          ? ''
          : projectId;

      final Map<String, dynamic> requestData = {
        'empid': empNo,
        'shiftid': shiftId,
        'premisesid': premisesId,
        'jobname': finalJobName,
        'wsdesignationname': finalWorkedAs,
        'sono': finalSONO,
        'projectid': finalProjectId,
        'remark': remark,
        'fromdate': punchDate,
        'todate': punchDate,
      };

      print('Request Data: $requestData');

      final response = await dio.post(
        '/emp/UpdateempRotation',
        data: requestData,
        options: Options(
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        bool success = false;
        if (response.data is Map<String, dynamic>) {
          if (response.data['rowsAffected'] != null) {
            if (response.data['rowsAffected'] is List) {
              final rows = response.data['rowsAffected'] as List;
              if (rows.isNotEmpty && rows[0] > 0) {
                success = true;
              }
            } else if (response.data['rowsAffected'] > 0) {
              success = true;
            }
          }
        }
        return {
          'success': success,
          'data': response.data,
          'message': success ? 'Update successful' : 'No records updated',
        };
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode}',
          'data': response.data,
        };
      }
    } on DioException catch (e) {
      print('❌ Dio Error in Update Rotation: $e');
      return {
        'success': false,
        'error': e.message,
        'response': e.response?.data,
      };
    } catch (e) {
      print('❌ Update Rotation Error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // ================= UPDATE ROTATION FOR DATE RANGE =================
  static Future<Map<String, dynamic>> updateRotationRange({
    required String empNo,
    required DateTime startDate,
    required DateTime endDate,
    required String shiftId,
    required String premisesId,
    required String jobName,
    required String workedAs,
    required String sono,
    required String projectId,
    required String remark,
  }) async {
    try {
      print('📝 API Call: Updating rotation range for employee empno: $empNo');
      print('Date range: $startDate to $endDate');

      final formattedStartDate =
          '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}';
      final formattedEndDate =
          '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}';

      final String finalSONO = (sono.isEmpty || sono == 'null') ? '' : sono;
      final String finalRemark = (remark.isEmpty || remark == 'null')
          ? ''
          : remark;
      final String finalJobName = (jobName.isEmpty || jobName == 'null')
          ? ''
          : jobName;
      final String finalWorkedAs = (workedAs.isEmpty || workedAs == 'null')
          ? ''
          : workedAs;
      final String finalProjectId = (projectId.isEmpty || projectId == 'null')
          ? ''
          : projectId;

      final Map<String, dynamic> requestData = {
        'empid': empNo,
        'shiftid': shiftId,
        'premisesid': premisesId,
        'jobname': finalJobName,
        'wsdesignationname': finalWorkedAs,
        'sono': finalSONO,
        'projectid': finalProjectId,
        'remark': finalRemark,
        'fromdate': formattedStartDate,
        'todate': formattedEndDate,
      };

      print('Request Data: $requestData');

      final response = await dio.post(
        '/emp/UpdateempRotation',
        data: requestData,
        options: Options(
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      print('✅ Update Response Status: ${response.statusCode}');
      print('Response data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        int rowsAffected = 0;
        if (response.data is Map<String, dynamic>) {
          if (response.data['rowsAffected'] != null) {
            if (response.data['rowsAffected'] is List) {
              final rows = response.data['rowsAffected'] as List;
              if (rows.isNotEmpty) {
                rowsAffected = rows[0] ?? 0;
              }
            } else if (response.data['rowsAffected'] is int) {
              rowsAffected = response.data['rowsAffected'];
            }
          }
        }

        return {
          'success': rowsAffected > 0,
          'rowsAffected': rowsAffected,
          'data': response.data,
        };
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode}',
        };
      }
    } on DioException catch (e) {
      print('❌ Dio Error in Update Rotation Range: $e');
      return {'success': false, 'error': e.message};
    } catch (e) {
      print('❌ Update Rotation Range Error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // ================= PREMISE JOBS (GET BY PREMISE ID) =================
  static Future<Map<String, dynamic>> getPremiseJobs(String premiseId) async {
    try {
      final response = await dio.get('/emp/getprjobso/$premiseId');

      if (response.statusCode == 200) {
        return response.data;
      } else {
        return {
          'recordsets': [[]],
          'message': 'Failed to fetch premise jobs',
        };
      }
    } catch (e) {
      print('❌ Get Premise Jobs Error: $e');
      return {
        'recordsets': [[]],
        'message': 'Error fetching premise jobs',
      };
    }
  }

  // ================= SHIFT ROTATION =================
  static Future<Map<String, dynamic>> getEmpShiftRotation(String empId) async {
    try {
      final now = DateTime.now();
      final month = now.month;
      final year = now.year;

      final response = await dio.get(
        '/reports/empRotationReport/$empId/$year/$month',
      );

      if (response.statusCode == 200) {
        return response.data;
      } else {
        return {
          'recordsets': [[]],
        };
      }
    } catch (e) {
      print('❌ Get Shift Rotation Error: $e');
      return {
        'recordsets': [[]],
      };
    }
  }

  // ================= INSERT ALL ROTATION =================
  static Future<Map<String, dynamic>> insertEmployeeRotation({
    required String empId,
    required int month,
    required int year,
  }) async {
    try {
      print('📝 API Call: Inserting template for Emp: $empId ($month/$year)');

      final response = await dio.post(
        '/emp/InsertempRotation',
        data: {'empid': empId, 'month': month, 'year': year},
        options: Options(sendTimeout: null, receiveTimeout: null),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'data': response.data};
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      print('❌ API Error in Insert: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // ================= UPDATE PROFILE =================
  static Future<Map<String, dynamic>> updateEmployeeProfile({
    required String empcd,
    required String password,
    required int shiftId,
    required int userGroupCode,
    required int divisionId,
    required int geoFenceType,
  }) async {
    try {
      final response = await dio.post(
        '/reports/UpdateEmployeeProfile',
        data: {
          'empcd': empcd,
          'PASSWORD': password,
          'SHIFT_ID': shiftId,
          'USERGROUPCODE': userGroupCode,
          'ACTIVE': 1,
          'DIVISION_ID': divisionId,
          'GeoFenceType': geoFenceType,
        },
      );

      return {'success': response.statusCode == 200, 'data': response.data};
    } catch (e) {
      print('❌ Update Profile Error: $e');
      return {'success': false};
    }
  }

  // ================= WAGES =================
  static Future<Map<String, dynamic>> insertWagesAllocation({
    required String rotaid,
    required String punchLinkId,
    required int year,
    required int month,
    required int day,
    required double nor,
    required double nott,
    required double hott,
    required String sott,
    required String mBreak,
    required String empId,
    required String premisesId,
    required String jobNo,
    required String soNo,
    required int contractorId,
    String? remark,
  }) async {
    try {
      final data = {
        'rotaid': rotaid.toString(),
        'PunchLinkid': punchLinkId.toString(),
        'year': year.toString(),
        'month': month.toString(),
        'day': day.toString(),
        'nor': nor,
        'NOTT': nott,
        'HOTT': hott,
        'SOTT': double.tryParse(sott) ?? 0.0,
        'mBREAK': int.tryParse(mBreak) ?? 0,
        'empid': empId.toString(),
        'premisesid': premisesId.toString(),
        'job_no': jobNo.toString(),
        'sono': soNo.toString(),
        'contractorid': contractorId,
      };

      if (remark != null && remark.isNotEmpty) {
        data['remark'] = remark;
      }

      print('📤 Sending wage allocation data: ${jsonEncode(data)}');

      final response = await dio.post(
        '/reports/InsertWagesAllocation',
        data: data,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': response.data.toString(),
          'data': response.data,
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to save wage allocation: ${response.statusCode}',
        };
      }
    } catch (e) {
      print('❌ Error inserting wage allocation: $e');
      if (e is DioException) {
        print('Response data: ${e.response?.data}');
        print('Response status: ${e.response?.statusCode}');
      }
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> deleteWagesAllocation({
    required String rotaid,
    required String sono,
  }) async {
    try {
      final response = await dio.post(
        '/reports/DeleteWagesAllocation',
        data: {'rotaid': rotaid, 'sono': sono},
        options: Options(
          headers: {'Content-Type': 'application/json'},
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      print('📥 Delete response status: ${response.statusCode}');
      print('📥 Delete response data: ${response.data}');

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData is String && responseData == "Delete success") {
          return {'success': true, 'message': responseData};
        }
        return {'success': true, 'message': responseData.toString()};
      } else if (response.statusCode == 404) {
        print(
          '⚠️ Record not found for rotaid: $rotaid, sono: $sono - nothing to delete',
        );
        return {
          'success': true,
          'message': 'Record not found (already deleted)',
        };
      }

      return {
        'success': false,
        'message': 'Delete failed with status: ${response.statusCode}',
      };
    } catch (e) {
      print('❌ Error deleting wage allocation: $e');
      if (e is DioException && e.response?.statusCode == 404) {
        return {
          'success': true,
          'message': 'Record not found (already deleted)',
        };
      }
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<List<Map<String, dynamic>>> getWagesAllocationByRotaId(
    String rotaid,
  ) async {
    try {
      final response = await dio.get(
        '/reports/empwagesrotaid/$rotaid',
        options: Options(
          responseType: ResponseType.json,
          validateStatus: (status) => status == 200 || status == 404,
        ),
      );

      print(
        '📥 getWagesAllocationByRotaId response status: ${response.statusCode}',
      );

      if (response.statusCode == 404) {
        print('⚠️ No records found for rotaid: $rotaid');
        return [];
      }

      if (response.statusCode == 200 && response.data != null) {
        List<Map<String, dynamic>> records = [];

        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;

          if (data.containsKey('recordset') && data['recordset'] is List) {
            records = List<Map<String, dynamic>>.from(data['recordset']);
          } else if (data.containsKey('recordsets') &&
              data['recordsets'] is List &&
              data['recordsets'].isNotEmpty) {
            final firstRecordset = data['recordsets'][0];
            if (firstRecordset is List) {
              records = List<Map<String, dynamic>>.from(firstRecordset);
            }
          }
        } else if (response.data is List) {
          records = List<Map<String, dynamic>>.from(response.data);
        }

        print('📊 Found ${records.length} records for rotaid: $rotaid');
        return records;
      }

      return [];
    } catch (e) {
      print('❌ Error fetching wages allocation by rotaid: $e');
      return [];
    }
  }

  // ================= INSERT SINGLE ROTATION =================
  static Future<Map<String, dynamic>> insertSingleRotation({
    required String empNo,
    required String punchDate,
    required String shiftId,
    required String premisesId,
    required String jobName,
    required String workedAs,
    required String sono,
    required String projectId,
    required String remark,
    required int year,
    required int month,
  }) async {
    try {
      final String finalProjectId = (projectId.isEmpty || projectId == 'null')
          ? ''
          : projectId;
      final String finalSONO = (sono.isEmpty || sono == 'null') ? '' : sono;
      final String finalRemark = (remark.isEmpty || remark == 'null')
          ? ''
          : remark;
      final String finalJobName = (jobName.isEmpty || jobName == 'null')
          ? ''
          : jobName;
      final String finalWorkedAs = (workedAs.isEmpty || workedAs == 'null')
          ? ''
          : workedAs;

      final Map<String, dynamic> requestData = {
        'empid': empNo,
        'punchdate': punchDate,
        'shift_id': shiftId,
        'premisesid': premisesId,
        'jobname': finalJobName,
        'workedas': finalWorkedAs,
        'sono': finalSONO,
        'projectid': finalProjectId,
        'remark': finalRemark,
        'year': year,
        'month': month,
      };

      print('Request Data: $requestData');

      final response = await dio.post(
        '/emp/InsertempRotation',
        data: requestData,
        options: Options(
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'data': response.data};
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode}',
          'data': response.data,
        };
      }
    } on DioException catch (e) {
      print('❌ Dio Error in Insert Single Rotation: $e');
      return {
        'success': false,
        'error': e.message,
        'response': e.response?.data,
      };
    } catch (e) {
      print('❌ Insert Single Rotation Error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // ================= EMPLOYEE SEARCH =================
  static Future<Map<String, dynamic>> searchEmployee(String empno) async {
    try {
      final response = await dio.get('/reports/searchEmp/$empno');
      return response.data;
    } catch (e) {
      print('❌ Search Employee Error: $e');
      return {};
    }
  }
  // In auth_api.dart

  static Future<Map<String, dynamic>> searchEmployeeNew({
    required String empcd,
  }) async {
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      final response = await dio.get(
        'https://ifayacapi.theworkpc.com/api/reports/searchEmployee/$empcd',
      );

      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Failed to search employee');
      }
    } catch (e) {
      print('Error searching employee: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> searchEmployeeByCode(String empcd) async {
    try {
      final response = await dio.get('/reports/searchEmployee/$empcd');
      return response.data;
    } catch (e) {
      print('❌ Search Employee Code Error: $e');
      return {};
    }
  }

  static Future<Map<String, dynamic>> searchEmployeeByNumber(
    String empno,
  ) async {
    try {
      final response = await dio.get('/reports/searchEmployee/$empno');
      return response.data;
    } catch (e) {
      print('❌ Search Employee Number Error: $e');
      return {};
    }
  }

  static Future<Map<String, dynamic>> searchEmployeeByName(String name) async {
    try {
      final response = await dio.get('/reports/searchEmployeeByName/$name');
      return response.data;
    } catch (e) {
      print('❌ Search Employee Name Error: $e');
      return {};
    }
  }

  // ================= ROTATION =================
  static Future<Map<String, dynamic>> getEmployeeRotationByDateRange({
    required String empId,
    required String startDate,
    required String endDate,
  }) async {
    try {
      print('📡 Fetching rotation for empId: $empId');
      final response = await dio.get(
        '/reports/searchEmpRota/$empId/$startDate/$endDate',
      );

      print('Response status: ${response.statusCode}');
      print('Response data: ${response.data}');

      if (response.data is String) {
        print('⚠️ Received string response: ${response.data}');
        return {
          'recordsets': [[]],
        };
      }

      if (response.data is Map) {
        return response.data as Map<String, dynamic>;
      }

      return {
        'recordsets': [[]],
      };
    } catch (e) {
      print('❌ Rotation Error: $e');
      return {
        'recordsets': [[]],
      };
    }
  }

  // ================= CHECK IF ROTATION EXISTS FOR EMPLOYEE =================
  static Future<bool> checkIfEmployeeRotationExists({
    required String empNo,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final formattedStartDate =
          '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}';
      final formattedEndDate =
          '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}';

      print('🔍 Checking if rotation exists for employee empno: $empNo');
      print('Date range: $formattedStartDate to $formattedEndDate');

      final response = await getEmployeeRotationByDateRange(
        empId: empNo,
        startDate: formattedStartDate,
        endDate: formattedEndDate,
      );

      if (response['recordsets'] != null &&
          response['recordsets'] is List &&
          response['recordsets'].isNotEmpty) {
        final firstRecordset = response['recordsets'][0];
        if (firstRecordset is List && firstRecordset.isNotEmpty) {
          print('✅ Rotation already exists for employee empno: $empNo');
          return true;
        }
      }

      if (response['rowsAffected'] != null) {
        if (response['rowsAffected'] is List &&
            response['rowsAffected'].isNotEmpty) {
          if (response['rowsAffected'][0] > 0) {
            print('✅ Rotation already exists for employee empno: $empNo');
            return true;
          }
        } else if (response['rowsAffected'] > 0) {
          print('✅ Rotation already exists for employee empno: $empNo');
          return true;
        }
      }

      print('❌ No rotation found for employee empno: $empNo');
      return false;
    } catch (e) {
      print('⚠️ Error checking employee rotation: $e');
      return false;
    }
  }

  // ================= INSERT ALL ROTATION (BULK) =================
  static Future<Map<String, dynamic>> insertRotationForAllEmployees({
    required int month,
    required int year,
  }) async {
    try {
      final String formattedMonth = month.toString().padLeft(2, '0');
      final String url = '/emp/InsertEmpRotAll/$formattedMonth/$year';

      print('📝 API Call: Inserting rotation for ALL employees');
      print('URL: $url');
      print('Month: $formattedMonth, Year: $year');

      final response = await dio.get(
        url,
        options: Options(
          sendTimeout: const Duration(seconds: 120),
          receiveTimeout: const Duration(seconds: 120),
          headers: {'Content-Type': 'application/json'},
        ),
      );

      print('✅ Response Status: ${response.statusCode}');
      print('Response data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'rowsAffected': response.data?.length ?? 0,
          'data': response.data,
        };
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode}',
          'data': response.data,
        };
      }
    } on DioException catch (e) {
      print('❌ Dio Error in Insert Rotation All: $e');
      if (e.response != null) {
        print('Response data: ${e.response?.data}');
        print('Response status: ${e.response?.statusCode}');
      }
      return {
        'success': false,
        'error': e.message,
        'response': e.response?.data,
      };
    } catch (e) {
      print('❌ Insert Rotation Error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // ================= MENU =================
  static Future<Map<String, dynamic>?> getHeaderMenu(String empNo) async {
    try {
      final response = await dio.get('/emp/Menu/getHrHeaderMenu/$empNo');
      return response.data;
    } catch (e) {
      print('❌ Header Menu Error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getSubMenu(
    String empNo,
    String category,
  ) async {
    try {
      final response = await dio.get('/emp/menu/getHrSubMenu/$empNo/$category');
      return response.data;
    } catch (e) {
      print('❌ Sub Menu Error: $e');
      return null;
    }
  }

  // ================= MASTER DATA =================
  static Future<Map<String, dynamic>> getDivisionMaster() async {
    try {
      final response = await dio.get('/getDivisionMaster');
      return response.data;
    } catch (e) {
      print('❌ Division Error: $e');
      return {};
    }
  }

  static Future<Map<String, dynamic>> getDesignations() async {
    try {
      final response = await dio.get('/emp/Designation');
      return response.data;
    } catch (e) {
      print('❌ Designation Error: $e');
      return {};
    }
  }

  static Future<Map<String, dynamic>> getShifts() async {
    try {
      final response = await dio.get('/emp/shift/Master');
      return response.data;
    } catch (e) {
      print('❌ Shift Error: $e');
      return {};
    }
  }

  static Future<Map<String, dynamic>> updateEmployeeRotationNew({
    required String empIds,
    required String shiftId,
    required String premisesId,
    required String jobName,
    required String sono,
    required String projectId,
    required String workedAs,
    required String fromDate,
    required String toDate,
    required String remark,
  }) async {
    try {
      print('📤 Updating employee rotation for empIds: $empIds');
      print('Remark value being sent: $remark');

      final response = await dio.post(
        '/emp/UpdateempRotation',
        data: {
          'empid': empIds,
          'shiftid': shiftId,
          'premisesid': premisesId,
          'jobname': jobName,
          'sono': sono,
          'projectid': projectId,
          'wsdesignationname': workedAs,
          'remark': remark,
          'fromdate': fromDate,
          'todate': toDate,
        },
        options: Options(
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      if (response.statusCode == 200) {
        print('✅ Update successful');
        return {'success': true, 'data': response.data};
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      print('❌ Error updating rotation: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // ==================== INSERT ROTATION FOR ALL EMPLOYEES (BULK) ====================
  static Future<Map<String, dynamic>> insertRotationForAllEmployeesNew({
    required int month,
    required int year,
  }) async {
    try {
      print('📝 API Call: Inserting rotation for ALL employees');
      print('Month: $month, Year: $year');

      final response = await dio.post(
        '/emp/InsertEmpRotAll/$month/$year',
        options: Options(
          sendTimeout: const Duration(seconds: 120),
          receiveTimeout: const Duration(seconds: 120),
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'data': response.data};
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode}',
        };
      }
    } on DioException catch (e) {
      print('❌ Dio Error: $e');
      return {'success': false, 'error': e.message};
    } catch (e) {
      print('❌ Error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // ==================== DELETE MONTHLY SCHEDULE ====================
  static Future<Map<String, dynamic>> deleteMonthlySchedule({
    required int month,
    required int year,
  }) async {
    try {
      print('📝 API Call: Deleting monthly schedule');
      print('Month: $month, Year: $year');

      final response = await dio.post(
        '/reports/DeleteEmployeeMonthlySchedule',
        data: {'month': month, 'year': year},
        options: Options(
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      if (response.statusCode == 200) {
        print('✅ Delete successful');
        return {'success': true, 'message': 'Schedule deleted successfully'};
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode}',
        };
      }
    } on DioException catch (e) {
      print('❌ Dio Error: $e');
      return {'success': false, 'error': e.message};
    } catch (e) {
      print('❌ Error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // ==================== SEARCH EMPLOYEE ROTATION BY DATE RANGE ====================
  static Future<Map<String, dynamic>> searchEmployeeRotationByDateRange({
    required String empId,
    required String fromDate,
    required String toDate,
  }) async {
    try {
      print('🔍 Fetching rotation for Emp: $empId');
      print('Date range: $fromDate to $toDate');

      final response = await dio.get(
        '/reports/searchEmpRota/$empId/$fromDate/$toDate',
        options: Options(
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      if (response.statusCode == 200) {
        print('✅ Rotation data fetched successfully');
        return {'success': true, 'data': response.data};
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode}',
          'data': {
            'recordsets': [[]],
          },
        };
      }
    } on DioException catch (e) {
      print('❌ Dio Error: $e');
      return {
        'success': false,
        'error': e.message,
        'data': {
          'recordsets': [[]],
        },
      };
    } catch (e) {
      print('❌ Error: $e');
      return {
        'success': false,
        'error': e.toString(),
        'data': {
          'recordsets': [[]],
        },
      };
    }
  }

  // In auth_api.dart
  // In auth_api.dart
  static Future<Map<String, dynamic>> getEmployeeRateNew({
    required String empcd,
  }) async {
    print('📡 getEmployeeRate API called for empcd: $empcd');

    try {
      final url = '/emp/getEmpRate/$empcd';
      print('🌐 API URL: $url');

      final response = await dio.get(url);

      print('✅ API Response Status: ${response.statusCode}');
      print('📦 API Response Data: ${response.data}');

      if (response.statusCode == 200) {
        double? rate;
        List<double> history = [];

        // Parse recordsets format
        if (response.data['recordsets'] != null &&
            response.data['recordsets'] is List) {
          print('📊 Parsing recordsets format...');
          final recordsets = response.data['recordsets'] as List;
          if (recordsets.isNotEmpty && recordsets[0] is List) {
            final rates = recordsets[0] as List;
            print('   Found ${rates.length} rate records');
            for (var rateData in rates) {
              if (rateData['Payrate'] != null) {
                final rateValue = double.tryParse(
                  rateData['Payrate'].toString(),
                );
                if (rateValue != null) {
                  history.add(rateValue);
                  print('   Added rate: $rateValue');
                }
              }
            }
          }
        }

        // Parse recordset format (alternative)
        if (history.isEmpty &&
            response.data['recordset'] != null &&
            response.data['recordset'] is List) {
          print('📊 Parsing recordset format...');
          final rates = response.data['recordset'] as List;
          for (var rateData in rates) {
            if (rateData['Payrate'] != null) {
              final rateValue = double.tryParse(rateData['Payrate'].toString());
              if (rateValue != null) {
                history.add(rateValue);
                print('   Added rate: $rateValue');
              }
            }
          }
        }

        if (history.isNotEmpty) {
          rate = history.last;
          print('💰 Latest rate: $rate BHD/hr');
          print('📜 Rate history: $history');
        } else {
          print('⚠️ No Payrate found in response');
        }

        return {'rate': rate, 'history': history, 'hasRate': rate != null};
      } else {
        print('❌ API returned status code: ${response.statusCode}');
        throw Exception('Failed to fetch employee rate');
      }
    } catch (e) {
      print('❌ Error in getEmployeeRate for $empcd: $e');
      if (e is DioException) {
        print('   Dio error type: ${e.type}');
        print('   Dio error message: ${e.message}');
        if (e.response != null) {
          print('   Response status: ${e.response?.statusCode}');
          print('   Response data: ${e.response?.data}');
        }
      }
      return {'rate': null, 'history': [], 'hasRate': false};
    }
  }

  static Future<Map<String, dynamic>> getEmployeeRate({
    required String empcd,
  }) async {
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      final response = await dio.get(
        'https://ifayacapi.theworkpc.com/api/emp/getEmpRate/$empcd',
      );

      if (response.statusCode == 200) {
        return response.data; // Return the full response
      } else {
        throw Exception('Failed to fetch employee rate');
      }
    } catch (e) {
      print('Error fetching employee rate: $e');
      rethrow;
    }
  }
}
