import 'package:dio/dio.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  final Dio _dio;

  ApiService._internal()
    : _dio = Dio(
        BaseOptions(
          baseUrl: 'https://ifayacapi.theworkpc.com/api',
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      ) {
    _dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
      ),
    );
  }

  Future<Response> searchEmployeeByCode(String empCode) async {
    try {
      print('🔍 Searching employee with code: $empCode');
      print('📡 Endpoint: /reports/searchEmp/$empCode');

      final response = await _dio.get(
        '/reports/searchEmp/$empCode',
        options: Options(
          responseType: ResponseType.json,
          validateStatus: (status) => true,
        ),
      );

      print('📡 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Employee data received');
        return response;
      } else {
        print('⚠️ Failed with status: ${response.statusCode}');
        return Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: response.statusCode,
          data: {
            'recordsets': [[]],
            'message': 'Failed to fetch employee: ${response.statusCode}',
          },
        );
      }
    } on DioException catch (e) {
      print('❌ Dio error in searchEmployeeByCode:');
      print('  - Message: ${e.message}');
      print('  - Error type: ${e.type}');
      print('  - Response: ${e.response?.data}');
      print('  - Status: ${e.response?.statusCode}');

      return Response(
        requestOptions: RequestOptions(path: ''),
        statusCode: e.response?.statusCode ?? 500,
        data: {
          'recordsets': [[]],
          'message': 'Network error: ${e.message}',
        },
      );
    } catch (e) {
      print('❌ Other error in searchEmployeeByCode: $e');
      return Response(
        requestOptions: RequestOptions(path: ''),
        statusCode: 500,
        data: {
          'recordsets': [[]],
          'message': 'Error: $e',
        },
      );
    }
  }

  Future<List<Map<String, dynamic>>> searchMultipleEmployees(
    List<String> empCodes,
  ) async {
    try {
      print('👥 Searching multiple employees: $empCodes');

      List<Map<String, dynamic>> allEmployees = [];

      for (var empCode in empCodes) {
        try {
          final response = await searchEmployeeByCode(empCode);

          if (response.statusCode == 200) {
            final data = response.data;

            if (data['recordsets'] != null &&
                data['recordsets'].isNotEmpty &&
                data['recordsets'][0].isNotEmpty) {
              final employee = data['recordsets'][0][0];
              allEmployees.add(employee);
              print('✅ Found employee: ${employee['empname']}');
            }
          }

          await Future.delayed(const Duration(milliseconds: 100));
        } catch (e) {
          print('⚠️ Error searching employee $empCode: $e');
        }
      }

      print('📊 Total employees found: ${allEmployees.length}');
      return allEmployees;
    } catch (e) {
      print('❌ Error in searchMultipleEmployees: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getAllEmployees({
    List<String>? employeeCodes,
  }) async {
    try {
      final codesToSearch = employeeCodes ?? ['618', '106', '314'];

      return await searchMultipleEmployees(codesToSearch);
    } catch (e) {
      print('❌ Error in getAllEmployees: $e');
      return [];
    }
  }

  Future<Response> getEmployeeAttendance(
    String empCode,
    int year,
    int month,
  ) async {
    try {
      print('📊 Fetching attendance for: $empCode, $year-$month');
      print('📡 Endpoint: /reports/empYacAttReport/$empCode/$year/$month');

      final response = await _dio.get(
        '/reports/empYacAttReport/$empCode/$year/$month',
        options: Options(
          responseType: ResponseType.json,
          validateStatus: (status) => true,
        ),
      );

      print('📡 Response status: ${response.statusCode}');
      return response;
    } on DioException catch (e) {
      print('❌ Dio error in getEmployeeAttendance: ${e.message}');
      return Response(
        requestOptions: RequestOptions(path: ''),
        statusCode: e.response?.statusCode ?? 500,
        data: {
          'recordsets': [[]],
          'message': 'Network error: ${e.message}',
        },
      );
    }
  }

  Future<Response> getEmployeesByDivision(int divisionId) async {
    return await _dio.get('/emp/getEmployeeBaseOnDivision/$divisionId');
  }

  Future<Response> getAllDesignations() async {
    return await _dio.get('/emp/Desgination');
  }

  Future<Response> updateDesignation(Map<String, dynamic> data) async {
    return await _dio.post(
      '/emp/designation/update',
      data: data,
      options: Options(headers: {'Content-Type': 'application/json'}),
    );
  }

  Future<Response> updateDesignationRate(Map<String, dynamic> data) async {
    return await updateDesignation(data);
  }

  Future<Response> getAllPremises() async {
    return await _dio.get('/emp/premises');
  }
}
