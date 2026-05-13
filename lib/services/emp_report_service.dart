// employee_reports_service.dart - Improved version using empwages API
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class EmployeeReportService {
  static const Color successColor = Color(0xFF27AE60);
  static const Color warningColor = Color(0xFFF39C12);
  static const Color dangerColor = Color(0xFFE74C3C);
  static const Color infoColor = Color(0xFF3498DB);
  static const Color primaryDark = Color(0xFF1E2A5A);
  static const Color accentGold = Color(0xFFD4AF37);

  /// Get complete employee report using the empwages API
  static Future<EmployeeCompleteReport?> getEmployeeCompleteReport({
    required String empId,
    required String empCode,
    required String empName,
    required int year,
    int? month,
  }) async {
    try {
      print(
        '📊 Fetching wages data for empId: $empId, Year: $year, Month: $month',
      );

      // Fetch wages data from API
      final wagesData = await _fetchEmployeeWages(empId);

      if (wagesData == null || wagesData.isEmpty) {
        print('⚠️ No wages data found for employee $empId');
        return null;
      }

      print('✅ Found ${wagesData.length} wage records');

      // Filter by year/month
      List<Map<String, dynamic>> filteredData = wagesData;
      if (month != null) {
        filteredData = wagesData.where((record) {
          final recordYear = int.tryParse(record['YEAR']?.toString() ?? '0');
          final recordMonth = int.tryParse(record['MONTH']?.toString() ?? '0');
          return recordYear == year && recordMonth == month;
        }).toList();
        print('📊 Filtered to ${filteredData.length} records for $year-$month');
      } else {
        filteredData = wagesData.where((record) {
          final recordYear = int.tryParse(record['YEAR']?.toString() ?? '0');
          return recordYear == year;
        }).toList();
        print('📊 Filtered to ${filteredData.length} records for $year');
      }

      if (filteredData.isEmpty) {
        print('⚠️ No data for selected period');
        return null;
      }

      // Process attendance from wages data
      final attendanceSummary = _processAttendanceFromWages(filteredData);

      // Process wage summary
      final wageSummary = _processWageSummaryFromWages(filteredData);

      // Process job-wise summary
      final jobWiseSummaries = _processJobWiseSummaryFromWages(filteredData);

      // Calculate YTD
      final ytdSummary = _calculateYTDSummary(attendanceSummary, wageSummary);

      return EmployeeCompleteReport(
        employeeId: empId,
        employeeCode: empCode,
        employeeName: empName,
        year: year,
        month: month,
        attendanceSummary: attendanceSummary,
        wageSummary: wageSummary,
        jobWiseSummaries: jobWiseSummaries,
        ytdSummary: ytdSummary,
      );
    } catch (e) {
      print('❌ Error getting employee report: $e');
      return null;
    }
  }

  /// Fetch employee wages from API
  static Future<List<Map<String, dynamic>>?> _fetchEmployeeWages(
    String empId,
  ) async {
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      final response = await dio.get(
        'https://ifayacapi.theworkpc.com/api/REPORTS/empwages',
      );

      if (response.statusCode == 200 && response.data != null) {
        List<dynamic> records = [];

        if (response.data['recordsets'] != null &&
            response.data['recordsets'].isNotEmpty) {
          records = response.data['recordsets'][0] ?? [];
        } else if (response.data['recordset'] != null) {
          records = response.data['recordset'];
        }

        // Filter by employee ID
        final employeeRecords = records.where((record) {
          final recordEmpId = record['empid']?.toString();
          return recordEmpId == empId;
        }).toList();

        print('📊 Found ${employeeRecords.length} records for employee $empId');
        return employeeRecords.cast<Map<String, dynamic>>();
      }
      return null;
    } catch (e) {
      print('❌ Error fetching wages: $e');
      return null;
    }
  }

  /// Process attendance from wages data
  static AttendanceSummary _processAttendanceFromWages(
    List<Map<String, dynamic>> wagesData,
  ) {
    // Get unique dates
    final Set<String> uniqueDates = {};
    double totalWorkHours = 0;

    for (var record in wagesData) {
      final dateKey = '${record['YEAR']}-${record['MONTH']}-${record['day']}';
      uniqueDates.add(dateKey);

      final totalHours = _parseDouble(record['TOTHOURS']?.toString() ?? '0');
      totalWorkHours += totalHours;
    }

    final totalDays = uniqueDates.length;

    return AttendanceSummary(
      totalDays: totalDays,
      presentDays: totalDays, // All days with wages are working days
      absentDays: 0,
      leaveDays: 0,
      sickLeaveDays: 0,
      casualLeaveDays: 0,
      holidayDays: 0,
      weekOffDays: 0,
      totalWorkHours: totalWorkHours,
      averageWorkHours: totalDays > 0 ? totalWorkHours / totalDays : 0,
    );
  }

  /// Process wage summary from wages data
  static WageSummary _processWageSummaryFromWages(
    List<Map<String, dynamic>> wagesData,
  ) {
    double totalNOR = 0;
    double totalNOTT = 0;
    double totalHOTT = 0;
    double totalSOTT = 0;
    Map<String, Map<String, double>> wageByDate = {};

    for (var record in wagesData) {
      final nor = _parseDouble(record['NOR']?.toString() ?? '0');
      final nott = _parseDouble(record['NOTT']?.toString() ?? '0');
      final hott = _parseDouble(record['HOTT']?.toString() ?? '0');
      final sott = _parseDouble(record['SOTT']?.toString() ?? '0');

      totalNOR += nor;
      totalNOTT += nott;
      totalHOTT += hott;
      totalSOTT += sott;

      final dateKey = '${record['YEAR']}-${record['MONTH']}-${record['day']}';
      if (!wageByDate.containsKey(dateKey)) {
        wageByDate[dateKey] = {
          'nor': 0,
          'nott': 0,
          'hott': 0,
          'sott': 0,
          'total': 0,
        };
      }

      wageByDate[dateKey]!['nor'] = (wageByDate[dateKey]!['nor'] ?? 0) + nor;
      wageByDate[dateKey]!['nott'] = (wageByDate[dateKey]!['nott'] ?? 0) + nott;
      wageByDate[dateKey]!['hott'] = (wageByDate[dateKey]!['hott'] ?? 0) + hott;
      wageByDate[dateKey]!['sott'] = (wageByDate[dateKey]!['sott'] ?? 0) + sott;
      wageByDate[dateKey]!['total'] =
          (wageByDate[dateKey]!['total'] ?? 0) + nor + nott + hott + sott;
    }

    return WageSummary(
      totalNOR: totalNOR,
      totalNOTT: totalNOTT,
      totalHOTT: totalHOTT,
      totalSOTT: totalSOTT,
      totalAllocatedHours: totalNOR + totalNOTT + totalHOTT + totalSOTT,
      wageByDate: wageByDate,
    );
  }

  /// Process job-wise summary from wages data
  static List<JobWiseSummary> _processJobWiseSummaryFromWages(
    List<Map<String, dynamic>> wagesData,
  ) {
    Map<String, JobWiseSummary> jobMap = {};

    for (var record in wagesData) {
      final jobNo = record['JOB_NO']?.toString() ?? '';
      final soNo = record['SO_NO']?.toString() ?? '';
      final nor = _parseDouble(record['NOR']?.toString() ?? '0');
      final nott = _parseDouble(record['NOTT']?.toString() ?? '0');
      final hott = _parseDouble(record['HOTT']?.toString() ?? '0');
      final sott = _parseDouble(record['SOTT']?.toString() ?? '0');
      final totalHours = nor + nott + hott + sott;

      if (jobNo.isEmpty) continue;

      final jobKey = '$jobNo|$soNo';

      if (!jobMap.containsKey(jobKey)) {
        jobMap[jobKey] = JobWiseSummary(
          projectId: jobNo,
          sono: soNo,
          totalWorkHours: 0,
          totalAllocatedHours: 0,
          totalNOR: 0,
          totalNOTT: 0,
          totalHOTT: 0,
          totalSOTT: 0,
          daysWorked: 0,
        );
      }

      final job = jobMap[jobKey]!;
      job.totalWorkHours += totalHours;
      job.totalAllocatedHours += totalHours;
      job.totalNOR += nor;
      job.totalNOTT += nott;
      job.totalHOTT += hott;
      job.totalSOTT += sott;
      job.daysWorked++;
    }

    return jobMap.values.toList();
  }

  /// Calculate Year-to-Date summary
  static YTDSummary _calculateYTDSummary(
    AttendanceSummary attendance,
    WageSummary wage,
  ) {
    return YTDSummary(
      totalWorkDays: attendance.totalDays.toDouble(),
      totalWorkHours: attendance.totalWorkHours,
      totalAllocatedHours: wage.totalAllocatedHours,
      totalNOR: wage.totalNOR,
      totalNOTT: wage.totalNOTT,
      totalHOTT: wage.totalHOTT,
      totalSOTT: wage.totalSOTT,
      totalLeaveDays: 0,
      totalAbsentDays: 0,
      utilizationRate: attendance.totalWorkHours > 0
          ? (wage.totalAllocatedHours / attendance.totalWorkHours) * 100
          : 0,
    );
  }

  static double _parseDouble(String value) {
    if (value.isEmpty || value.toLowerCase() == 'null') return 0.0;
    final parsed = double.tryParse(value);
    return parsed ?? 0.0;
  }
}

// Data Models (same as before)
class EmployeeCompleteReport {
  final String employeeId;
  final String employeeCode;
  final String employeeName;
  final int year;
  final int? month;
  final AttendanceSummary attendanceSummary;
  final WageSummary wageSummary;
  final List<JobWiseSummary> jobWiseSummaries;
  final YTDSummary ytdSummary;

  EmployeeCompleteReport({
    required this.employeeId,
    required this.employeeCode,
    required this.employeeName,
    required this.year,
    this.month,
    required this.attendanceSummary,
    required this.wageSummary,
    required this.jobWiseSummaries,
    required this.ytdSummary,
  });
}

class AttendanceSummary {
  final int totalDays;
  final int presentDays;
  final int absentDays;
  final int leaveDays;
  final int sickLeaveDays;
  final int casualLeaveDays;
  final int holidayDays;
  final int weekOffDays;
  final double totalWorkHours;
  final double averageWorkHours;

  AttendanceSummary({
    required this.totalDays,
    required this.presentDays,
    required this.absentDays,
    required this.leaveDays,
    required this.sickLeaveDays,
    required this.casualLeaveDays,
    required this.holidayDays,
    required this.weekOffDays,
    required this.totalWorkHours,
    required this.averageWorkHours,
  });

  int get totalLeaveDays => leaveDays + sickLeaveDays + casualLeaveDays;
  int get effectiveWorkDays =>
      totalDays - holidayDays - weekOffDays - totalLeaveDays;
}

class WageSummary {
  final double totalNOR;
  final double totalNOTT;
  final double totalHOTT;
  final double totalSOTT;
  final double totalAllocatedHours;
  final Map<String, Map<String, double>> wageByDate;

  WageSummary({
    required this.totalNOR,
    required this.totalNOTT,
    required this.totalHOTT,
    required this.totalSOTT,
    required this.totalAllocatedHours,
    required this.wageByDate,
  });
}

class JobWiseSummary {
  final String projectId;
  final String sono;
  double totalWorkHours;
  double totalAllocatedHours;
  double totalNOR;
  double totalNOTT;
  double totalHOTT;
  double totalSOTT;
  int daysWorked;

  JobWiseSummary({
    required this.projectId,
    required this.sono,
    required this.totalWorkHours,
    required this.totalAllocatedHours,
    required this.totalNOR,
    required this.totalNOTT,
    required this.totalHOTT,
    required this.totalSOTT,
    required this.daysWorked,
  });

  double get utilizationRate =>
      totalWorkHours > 0 ? (totalAllocatedHours / totalWorkHours) * 100 : 0;
}

class YTDSummary {
  final double totalWorkDays;
  final double totalWorkHours;
  final double totalAllocatedHours;
  final double totalNOR;
  final double totalNOTT;
  final double totalHOTT;
  final double totalSOTT;
  final double totalLeaveDays;
  final double totalAbsentDays;
  final double utilizationRate;

  YTDSummary({
    required this.totalWorkDays,
    required this.totalWorkHours,
    required this.totalAllocatedHours,
    required this.totalNOR,
    required this.totalNOTT,
    required this.totalHOTT,
    required this.totalSOTT,
    required this.totalLeaveDays,
    required this.totalAbsentDays,
    required this.utilizationRate,
  });
}
