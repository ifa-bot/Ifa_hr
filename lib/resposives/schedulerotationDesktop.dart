// lib/responsives/schedule_rotation_responsive.dart
// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yateem_app/api/auth_api.dart';

// Color Palette
const Color primaryDark = Color(0xFF1E2A5A); // Deep Navy
const Color primaryLight = Color(0xFF3A4A7A); // Lighter Navy
const Color accentGold = Color(0xFFD4AF37); // Rich Gold
const Color accentGoldLight = Color(0xFFE5C87C); // Light Gold
const Color neutralBlack = Color(0xFF1E1E2C); // Soft Black
const Color backgroundColor = Color(0xFFF8F9FC); // Light Gray-Blue
const Color surfaceColor = Colors.white;
const Color borderColor = Color(0xFFE9ECF5);
const Color textPrimary = Color(0xFF2C3E50);
const Color textSecondary = Color(0xFF7F8C8D);
const Color successColor = Color(0xFF27AE60);
const Color warningColor = Color(0xFFF39C12);
const Color dangerColor = Color(0xFFE74C3C);
Map<String, bool> _loadingProjects = {};
Map<String, List<dynamic>> _jobCache = {};
// API Service
final dio = Dio(
  BaseOptions(
    baseUrl: 'https://ifayacapi.theworkpc.com/api',
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
  ),
);

// Gradient Helpers
LinearGradient getPrimaryGradient() {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primaryLight],
  );
}

LinearGradient getSecondaryGradient() {
  return LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primaryLight, primaryDark],
  );
}

LinearGradient getCardGradient() {
  return LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [surfaceColor, surfaceColor.withOpacity(0.5)],
  );
}

LinearGradient getGoldGradient() {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentGold, accentGoldLight],
  );
}

BoxDecoration elevatedCardDecoration() {
  return BoxDecoration(
    color: surfaceColor,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: borderColor),
    boxShadow: [
      BoxShadow(
        color: primaryDark.withOpacity(0.1),
        blurRadius: 20,
        offset: const Offset(0, 10),
      ),
    ],
  );
}

// Typography Helpers
TextStyle headingStyle(BuildContext context, {double size = 24}) {
  return GoogleFonts.poppins(
    color: textPrimary,
    fontSize: size,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );
}

TextStyle subheadingStyle(BuildContext context, {double size = 16}) {
  return GoogleFonts.poppins(
    color: textPrimary.withOpacity(0.8),
    fontSize: size,
    fontWeight: FontWeight.w600,
  );
}

TextStyle bodyStyle(BuildContext context, {double size = 14, Color? color}) {
  return GoogleFonts.inter(
    color: color ?? textPrimary.withOpacity(0.7),
    fontSize: size,
    fontWeight: FontWeight.w400,
  );
}

TextStyle buttonStyle(BuildContext context, {double size = 14}) {
  return GoogleFonts.poppins(
    color: Colors.white,
    fontSize: size,
    fontWeight: FontWeight.w600,
  );
}

// API Service Class
class ApiService {
  static Future<Map<String, dynamic>?> searchEmployeeByEmpno(
    String empno,
  ) async {
    try {
      print('🔍 Searching employee by empno: $empno');
      final response = await dio.get('/reports/searchEmp/$empno');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['recordsets'] != null &&
            data['recordsets'] is List &&
            data['recordsets'].isNotEmpty) {
          final records = data['recordsets'][0] as List;
          if (records.isNotEmpty) {
            return records[0] as Map<String, dynamic>;
          }
        }

        if (data['recordset'] != null &&
            data['recordset'] is List &&
            data['recordset'].isNotEmpty) {
          final records = data['recordset'] as List;
          if (records.isNotEmpty) {
            return records[0] as Map<String, dynamic>;
          }
        }
      }
    } on DioException catch (e) {
      print('❌ Error searching employee by empno: $e');
    }
    return null;
  }

  static Future<Map<String, dynamic>?> searchEmployeeByCode(String code) async {
    try {
      print('🔍 Searching employee by code: $code');
      final response = await dio.get('/reports/searchEmployee/$code');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['recordsets'] != null &&
            data['recordsets'] is List &&
            data['recordsets'].isNotEmpty) {
          final records = data['recordsets'][0] as List;
          if (records.isNotEmpty) {
            return records[0] as Map<String, dynamic>;
          }
        }

        if (data['recordset'] != null &&
            data['recordset'] is List &&
            data['recordset'].isNotEmpty) {
          final records = data['recordset'] as List;
          if (records.isNotEmpty) {
            return records[0] as Map<String, dynamic>;
          }
        }
      }
    } on DioException catch (e) {
      print('❌ Error searching employee by code: $e');
    }
    return null;
  }

  static Future<List<Map<String, dynamic>>> fetchEmployeeRotation(
    String empid,
    int year,
    int month,
  ) async {
    try {
      print('📊 Fetching employee rotation for empid: $empid, $year-$month');
      final response = await dio.get(
        '/reports/empRotationReport/$empid/$year/$month',
      );

      if (response.statusCode == 200) {
        if (response.data is String) {
          if (response.data.toString().contains('Oops') ||
              response.data.toString().contains('Required data not found')) {
            return [];
          }
        }

        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;

          if (data['recordset'] != null && data['recordset'] is List) {
            return (data['recordset'] as List).cast<Map<String, dynamic>>();
          }

          if (data['recordsets'] != null &&
              data['recordsets'] is List &&
              data['recordsets'].isNotEmpty) {
            return (data['recordsets'][0] as List).cast<Map<String, dynamic>>();
          }
        } else if (response.data is List) {
          return (response.data as List).cast<Map<String, dynamic>>();
        }
      }
    } on DioException catch (e) {
      print('❌ DioError fetching employee rotation: $e');
    } catch (e) {
      print('❌ Error fetching employee rotation: $e');
    }
    return [];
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

  // NEW: Insert single schedule
  static Future<bool> insertSchedule(Map<String, dynamic> scheduleData) async {
    try {
      print('📝 Inserting schedule: $scheduleData');
      final response = await dio.post(
        '/reports/insertRotation',
        data: scheduleData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Schedule inserted successfully');
        return true;
      } else {
        print('❌ Failed to insert schedule: ${response.data}');
        return false;
      }
    } on DioException catch (e) {
      print('❌ DioError inserting schedule: $e');
      return false;
    } catch (e) {
      print('❌ Error inserting schedule: $e');
      return false;
    }
  }

  // NEW: Insert schedule for all employees (bulk insert)
  static Future<Map<String, dynamic>> insertScheduleForAll(
    int year,
    int month,
    Map<String, dynamic> scheduleTemplate,
  ) async {
    try {
      print('📝 Inserting schedule for all employees');
      final response = await dio.post(
        '/reports/insertAllRotation',
        data: {'year': year, 'month': month, 'schedule': scheduleTemplate},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Bulk schedule inserted successfully');
        return {'success': true, 'data': response.data};
      } else {
        return {'success': false, 'message': response.data.toString()};
      }
    } on DioException catch (e) {
      print('❌ DioError inserting bulk schedule: $e');
      return {'success': false, 'message': e.message};
    } catch (e) {
      print('❌ Error inserting bulk schedule: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  // NEW: Get available shifts for dropdown
  static Future<List<Map<String, dynamic>>> getAvailableShifts() async {
    try {
      final response = await dio.get('/emp/shift/Master');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['recordsets'] is List && data['recordsets'].isNotEmpty) {
          final records = data['recordsets'][0] as List;
          return records.cast<Map<String, dynamic>>();
        }
      }
    } catch (e) {
      print('Error fetching shifts: $e');
    }
    return [];
  }

  // NEW: Get available premises for dropdown
  static Future<List<Map<String, dynamic>>> getAvailablePremises() async {
    try {
      final response = await dio.get('/emp/premises');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['recordsets'] is List && data['recordsets'].isNotEmpty) {
          final records = data['recordsets'][0] as List;
          return records.cast<Map<String, dynamic>>();
        }
      }
    } catch (e) {
      print('Error fetching premises: $e');
    }
    return [];
  }
}

// PDF Generator Class

class PDFGenerator {
  // Define the exact colors from the Yateem Report
  static const PdfColor yateemBlue = PdfColor.fromInt(0xFF00387F);
  static const PdfColor yateemBg = PdfColor.fromInt(0xFFF8FAFC);
  static const PdfColor yateemBorder = PdfColor.fromInt(0xFFE2E8F0);
  static const PdfColor yateemTextMain = PdfColor.fromInt(0xFF1E293B);
  static const PdfColor yateemTextSub = PdfColor.fromInt(0xFF64748B);

  static String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  static Future<Uint8List> generateRotationReportBytes(
    Map<String, dynamic> employee,
    List<Map<String, dynamic>> rotationData,
    Map<String, String> shiftNames,
    Map<String, String> premisesNames,
    int month,
    int year,
    Uint8List? employeeImage,
  ) async {
    final pdf = pw.Document();

    // 1. SORT DATA ASCENDING BY DATE
    final sortedData = List<Map<String, dynamic>>.from(rotationData);
    sortedData.sort((a, b) {
      DateTime dateA =
          DateTime.tryParse(a['PUNCHDATE']?.toString() ?? '') ?? DateTime(0);
      DateTime dateB =
          DateTime.tryParse(b['PUNCHDATE']?.toString() ?? '') ?? DateTime(0);
      return dateA.compareTo(dateB);
    });

    // 2. Data Preparation
    final empName = employee['empname'] ?? employee['EMPNAME'] ?? 'Unknown';
    final empCd = employee['empcd'] ?? employee['EMPID'] ?? 'N/A';
    final empNo = employee['empno'] ?? 'N/A';
    final empIdDisplay = 'ID: #$empCd | No: $empNo';
    final monthName = _getMonthName(month);

    final font = await PdfGoogleFonts.interRegular();
    final boldFont = await PdfGoogleFonts.interBold();
    final logoImage = await _getLogoImage();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) =>
            _buildHeader(logoImage, monthName, year, boldFont, font),
        footer: (context) => _buildFooter(font, context),
        build: (context) => [
          _buildEmployeeInfoBar(
            empName,
            empIdDisplay,
            boldFont,
            font,
            employeeImage,
          ),
          pw.SizedBox(height: 20),
          _buildRotationTable(
            sortedData,
            shiftNames,
            premisesNames,
            boldFont,
            font,
          ),
          pw.SizedBox(height: 40),
          _buildSignatureSection(boldFont, font),
        ],
      ),
    );

    return await pdf.save();
  }

  static pw.Widget _buildHeader(logoImage, monthName, year, boldFont, font) {
    return pw.Column(
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // LEFT SIDE: Logo and Titles
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                if (logoImage != null)
                  pw.Container(
                    width: 30,
                    height: 30,
                    child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                  ),
                pw.SizedBox(width: 12),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Yateem Air Conditioning Company WLL',
                      style: pw.TextStyle(
                        font: boldFont,
                        fontSize: 13,
                        color: yateemBlue,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Row(
                      children: [
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1.5,
                          ),
                          decoration: pw.BoxDecoration(
                            color: yateemBlue,
                            borderRadius: pw.BorderRadius.circular(2),
                          ),
                          child: pw.Text(
                            'ROTATION REPORT',
                            style: pw.TextStyle(
                              color: PdfColors.white,
                              fontSize: 7,
                              font: boldFont,
                            ),
                          ),
                        ),
                        pw.SizedBox(width: 6),
                        pw.Text(
                          '${monthName.toUpperCase()} $year',
                          style: pw.TextStyle(
                            font: font,
                            fontSize: 8,
                            color: yateemTextSub,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),

            // RIGHT SIDE: Address and Contact Details
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Shaikh Isa Avenue Building 260, Manama',
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 7,
                    color: yateemTextMain,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Row(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.Text(
                      '+973 80001044 | +973 17254123',
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 7,
                        color: yateemTextMain,
                      ),
                    ),
                  ],
                ),
                pw.Text(
                  'yatmain@yateemac.net',
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 7,
                    color: yateemBlue,
                    decoration: pw.TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 15),
        pw.Divider(color: yateemBorder, thickness: 0.5),
        pw.SizedBox(height: 15),
      ],
    );
  }

  static pw.Widget _buildEmployeeInfoBar(
    String name,
    String idInfo,
    pw.Font boldFont,
    pw.Font font,
    Uint8List? employeeImage,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: yateemBorder),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Employee Image Section - Reduced size to 40x40
          pw.Container(
            padding: const pw.EdgeInsets.all(2), // thickness of border
            decoration: pw.BoxDecoration(
              shape: pw.BoxShape.circle,
              border: pw.Border.all(
                color: PdfColor.fromInt(0XFFEDC531),
                width: 1,
              ),
            ),
            child: pw.ClipOval(
              child: employeeImage != null
                  ? pw.Image(
                      pw.MemoryImage(employeeImage),
                      width: 40,
                      height: 40,
                      fit: pw.BoxFit.cover,
                    )
                  : pw.Container(
                      width: 40,
                      height: 40,
                      color: PdfColors.grey300,
                      child: pw.Center(
                        child: pw.Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'E',
                          style: pw.TextStyle(
                            font: boldFont,
                            fontSize: 16,
                            color: PdfColors.grey600,
                          ),
                        ),
                      ),
                    ),
            ),
          ),

          pw.SizedBox(width: 12), // Reduced from 16 to 12
          // Employee Name and ID
          pw.Expanded(
            flex: 2,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  name,
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 12, // Reduced from 14 to 12
                    color: yateemTextMain,
                  ),
                ),
                pw.SizedBox(height: 2), // Reduced from 4 to 2
                pw.Text(
                  idInfo,
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 8, // Reduced from 9 to 8
                    color: yateemTextSub,
                  ),
                ),
              ],
            ),
          ),

          // Division Info
          pw.Expanded(
            flex: 2,
            child: _infoBlock(
              'DIVISION',
              'PROJECT EXECUTION',
              'Main Business Unit',
              boldFont,
              font,
            ),
          ),

          // Department Info
          pw.Expanded(
            flex: 2,
            child: _infoBlock(
              'DEPARTMENT',
              'Plumbing & Civil',
              'Specialized Services',
              boldFont,
              font,
            ),
          ),

          // Designation Info
          pw.Expanded(
            flex: 2,
            child: _infoBlock(
              'DESIGNATION',
              'Assistant Manager',
              'Designation',
              boldFont,
              font,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _infoBlock(
    String label,
    String val,
    String sub,
    boldFont,
    font,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            color: yateemBlue,
            fontSize: 6.5,
            font: boldFont,
          ), // Reduced from 7 to 6.5
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          val,
          style: pw.TextStyle(
            fontSize: 9, // Reduced from 10 to 9
            font: boldFont,
            color: yateemTextMain,
          ),
        ),
        pw.Text(
          sub,
          style: pw.TextStyle(
            fontSize: 7,
            color: yateemTextSub,
            font: font,
          ), // Reduced from 8 to 7
        ),
      ],
    );
  }

  static pw.Widget _buildRotationTable(
    List<Map<String, dynamic>> data,
    Map<String, String> shifts,
    Map<String, String> premises,
    pw.Font boldFont,
    pw.Font font,
  ) {
    return pw.TableHelper.fromTextArray(
      headers: [
        'DATE',
        'PREMISES',
        'SHIFT',
        'ROLE',
        'SO NUMBER',
        'JOB DESCRIPTION',
      ],
      data: data.map((record) {
        // 1. Format Date
        String formattedDate = record['PUNCHDATE']?.toString() ?? '';
        try {
          if (formattedDate.contains('T')) {
            final dateTime = DateTime.parse(formattedDate);
            formattedDate = DateFormat('dd MMM yyyy').format(dateTime);
          }
        } catch (_) {}

        // 2. Extract and Sanitize SO Number (SONO)
        final rawSono = record['SONO']?.toString().trim();
        final sonoDisplay = (rawSono == null || rawSono.isEmpty)
            ? "-"
            : rawSono;

        // 3. Extract and Sanitize Job Name (Job Description)
        final rawJob = record['JOBNAME']?.toString().trim();
        final jobDisplay = (rawJob == null || rawJob.isEmpty) ? "-" : rawJob;

        return [
          formattedDate,
          premises[record['PREMISESID']?.toString()] ??
              record['PREMISESID'] ??
              '-',
          shifts[record['SHIFT_ID']?.toString()] ?? 'GENERAL',
          record['WORKEDAS'] ?? 'Supervisor',
          sonoDisplay,
          jobDisplay,
        ];
      }).toList(),
      border: pw.TableBorder(
        horizontalInside: pw.BorderSide(color: yateemBorder, width: 0.5),
        bottom: pw.BorderSide(color: yateemBorder, width: 0.5),
      ),
      headerStyle: pw.TextStyle(
        font: boldFont,
        fontSize: 8,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(color: yateemBlue),
      cellStyle: pw.TextStyle(font: font, fontSize: 8, color: yateemTextMain),
      cellHeight: 32,
      headerHeight: 28,
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.centerLeft,
        3: pw.Alignment.centerLeft,
        4: pw.Alignment.centerLeft,
        5: pw.Alignment.centerLeft,
      },
      columnWidths: {
        0: const pw.FixedColumnWidth(60),
        1: const pw.FixedColumnWidth(110),
        2: const pw.FixedColumnWidth(80),
        3: const pw.FixedColumnWidth(110),
        4: const pw.FixedColumnWidth(80),
        5: const pw.FlexColumnWidth(2),
      },
    );
  }

  static pw.Widget _buildSignatureSection(boldFont, font) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Container(
          width: 180,
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(
            color: yateemBg,
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'DOCUMENT INTEGRITY',
                style: pw.TextStyle(
                  font: boldFont,
                  fontSize: 7,
                  color: yateemBlue,
                ),
              ),
              pw.Text(
                'System-generated audit log. Digitally timestamped and encrypted via Nexus HR Core.',
                style: pw.TextStyle(
                  font: font,
                  fontSize: 6,
                  color: yateemTextSub,
                ),
              ),
            ],
          ),
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              '______________________',
              style: pw.TextStyle(fontSize: 10),
            ),
            pw.Text(
              'HEAD OF OPERATIONS',
              style: pw.TextStyle(
                font: boldFont,
                fontSize: 8,
                color: yateemBlue,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildFooter(font, context) {
    return pw.Column(
      children: [
        pw.Divider(color: yateemBorder),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Yateem Air Conditioning - HQ Manama',
              style: pw.TextStyle(
                font: font,
                fontSize: 7,
                color: yateemTextSub,
              ),
            ),
            pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: pw.TextStyle(
                font: font,
                fontSize: 7,
                color: yateemTextSub,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static Future<pw.ImageProvider?> _getLogoImage() async {
    try {
      final byteData = await rootBundle.load('assets/YateemLogo.png');
      return pw.MemoryImage(byteData.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }
}

// Cross-Platform PDF Viewer
class PDFViewerScreen extends StatefulWidget {
  final Uint8List pdfBytes;
  final String employeeName;
  final String month;
  final int year;

  const PDFViewerScreen({
    super.key,
    required this.pdfBytes,
    required this.employeeName,
    required this.month,
    required this.year,
  });

  @override
  State<PDFViewerScreen> createState() => _PDFViewerScreenState();
}

class _PDFViewerScreenState extends State<PDFViewerScreen> {
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: getPrimaryGradient()),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accentGold.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.picture_as_pdf,
                color: accentGold,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.employeeName,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: isMobile ? 14 : 16,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${widget.month} ${widget.year}',
                    style: GoogleFonts.inter(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            onPressed: () async {
              try {
                final tempDir = await getTemporaryDirectory();
                final file = File('${tempDir.path}/temp_report.pdf');
                await file.writeAsBytes(widget.pdfBytes);

                final xFile = XFile(file.path, mimeType: 'application/pdf');
                await Share.shareXFiles([
                  xFile,
                ], text: 'Employee Rotation Report - ${widget.employeeName}');
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error sharing: $e'),
                    backgroundColor: dangerColor,
                  ),
                );
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Image.asset(
                'assets/CompLogo.png',
                height: 40,
                width: 40,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [backgroundColor, backgroundColor.withOpacity(0.95)],
          ),
        ),
        child: PdfPreview(
          build: (format) => widget.pdfBytes,
          allowPrinting: true,
          allowSharing: true,
          canChangePageFormat: false,
          canChangeOrientation: false,
          initialPageFormat: PdfPageFormat.a4,
          pdfFileName: 'Rotation_Report_${widget.month}_${widget.year}.pdf',
          actions: [
            // Custom actions can be added here
          ],
          onError: (context, error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: dangerColor),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading PDF',
                    style: headingStyle(context, size: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error.toString(),
                    style: bodyStyle(context),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryDark,
                    ),
                    child: Text('Go Back', style: buttonStyle(context)),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// NEW: Schedule Form Dialog

// Schedule Form Dialog - Simple version for adding single schedule
class ScheduleFormDialog extends StatefulWidget {
  final Map<String, dynamic>? employee;
  final int year;
  final int month;
  final Function onScheduleAdded;

  const ScheduleFormDialog({
    super.key,
    this.employee,
    required this.year,
    required this.month,
    required this.onScheduleAdded,
  });

  @override
  State<ScheduleFormDialog> createState() => _ScheduleFormDialogState();
}

class _ScheduleFormDialogState extends State<ScheduleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  DateTime _selectedDate = DateTime.now();
  String? _selectedShiftId;
  String? _selectedPremisesId;
  final TextEditingController _jobNameController = TextEditingController();
  final TextEditingController _workedAsController = TextEditingController();
  final TextEditingController _sonoController = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();

  List<Map<String, dynamic>> _shifts = [];
  List<Map<String, dynamic>> _premises = [];
  bool _isLoading = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadDropdownData();
  }

  @override
  void dispose() {
    _jobNameController.dispose();
    _workedAsController.dispose();
    _sonoController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  Future<void> _loadDropdownData() async {
    setState(() => _isLoading = true);
    final shifts = await ApiService.getAvailableShifts();
    final premises = await ApiService.getAvailablePremises();
    setState(() {
      _shifts = shifts;
      _premises = premises;
      _isLoading = false;
    });
  }

  // Validate form method
  bool _validateForm() {
    if (_selectedShiftId == null) {
      _showError('Please select a shift');
      return false;
    }
    if (_selectedPremisesId == null) {
      _showError('Please select a premises');
      return false;
    }
    return true;
  }

  Future<void> _submitSchedule() async {
    if (!_validateForm()) return;

    setState(() => _isSubmitting = true);

    try {
      final empId =
          widget.employee?['empid']?.toString() ??
          widget.employee?['EMPID']?.toString() ??
          widget.employee?['empcd']?.toString() ??
          '';

      final scheduleData = {
        'empid': empId,
        'punchdate': DateFormat('yyyy-MM-dd').format(_selectedDate),
        'shift_id': _selectedShiftId,
        'premisesid': _selectedPremisesId,
        'jobname': _jobNameController.text,
        'workedas': _workedAsController.text,
        'sono': _sonoController.text,
        'remark': _remarkController.text,
        'year': widget.year,
        'month': widget.month,
      };

      final response = await dio.post(
        '/reports/insertRotation',
        data: scheduleData,
      );

      setState(() => _isSubmitting = false);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          Navigator.pop(context, true);
          widget.onScheduleAdded();
          _showSuccess('Schedule added successfully');
        }
      } else {
        _showError('Failed to add schedule: ${response.data}');
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      _showError('Error: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: dangerColor),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: successColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: primaryDark.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.add_circle_outline, color: primaryDark),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Add Schedule${widget.employee != null ? ' for ${widget.employee!['empname']}' : ''}',
                      style: headingStyle(context, size: 18),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_isLoading && _shifts.isEmpty)
                const Center(child: CircularProgressIndicator())
              else ...[
                _buildDatePicker(),
                const SizedBox(height: 16),
                _buildShiftDropdown(),
                const SizedBox(height: 16),
                _buildPremisesDropdown(),
                const SizedBox(height: 16),
                _buildTextField('Job Name', _jobNameController),
                const SizedBox(height: 16),
                _buildTextField('Worked As', _workedAsController),
                const SizedBox(height: 16),
                _buildTextField('SONO', _sonoController),
                const SizedBox(height: 16),
                _buildTextField('Remark', _remarkController),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text('Cancel', style: bodyStyle(context)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitSchedule,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryDark,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text('Add Schedule', style: buttonStyle(context)),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePicker() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(Icons.calendar_today, color: primaryDark),
        title: Text(
          DateFormat('EEEE, MMMM d, yyyy').format(_selectedDate),
          style: bodyStyle(context),
        ),
        trailing: const Icon(Icons.arrow_drop_down),
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: _selectedDate,
            firstDate: DateTime(widget.year, widget.month, 1),
            lastDate: DateTime(widget.year, widget.month + 1, 0),
          );
          if (picked != null) {
            setState(() => _selectedDate = picked);
          }
        },
      ),
    );
  }

  Widget _buildShiftDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedShiftId,
          hint: Text('Select Shift', style: bodyStyle(context)),
          isExpanded: true,
          items: _shifts.map((shift) {
            return DropdownMenuItem(
              value: shift['SHIFT_ID'].toString(),
              child: Text(
                shift['SHIFT_DESC']?.toString() ?? 'Shift ${shift['SHIFT_ID']}',
                style: bodyStyle(context),
              ),
            );
          }).toList(),
          onChanged: (value) => setState(() => _selectedShiftId = value),
        ),
      ),
    );
  }

  Widget _buildPremisesDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedPremisesId,
          hint: Text('Select Premises', style: bodyStyle(context)),
          isExpanded: true,
          items: _premises.map((premises) {
            return DropdownMenuItem(
              value: premises['PREMISESID'].toString(),
              child: Text(
                premises['PREMISESNAME']?.toString() ??
                    'Premises ${premises['PREMISESID']}',
                style: bodyStyle(context),
              ),
            );
          }).toList(),
          onChanged: (value) => setState(() => _selectedPremisesId = value),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      style: bodyStyle(context),
    );
  }
}

// NEW: Bulk Schedule Dialog

// Simplified BulkScheduleDialog - Only asks for confirmation since backend only needs month & year
class BulkScheduleDialog extends StatefulWidget {
  final int year;
  final int month;
  final Function onScheduleAdded;

  const BulkScheduleDialog({
    super.key,
    required this.year,
    required this.month,
    required this.onScheduleAdded,
  });

  @override
  State<BulkScheduleDialog> createState() => _BulkScheduleDialogState();
}

class _BulkScheduleDialogState extends State<BulkScheduleDialog> {
  bool _isSubmitting = false;

  // Update the _submitBulkSchedule method in BulkScheduleDialog
  Future<void> _submitBulkSchedule() async {
    setState(() => _isSubmitting = true);

    try {
      print('📝 Creating bulk schedule for ${widget.month}/${widget.year}');

      final response = await AuthApi.insertRotationForAllEmployees(
        month: widget.month,
        year: widget.year,
      );

      setState(() => _isSubmitting = false);

      if (response['success'] == true) {
        if (mounted) {
          Navigator.pop(context, true);
          widget.onScheduleAdded();
          int rowsAffected = response['rowsAffected'] ?? 0;

          if (rowsAffected > 0) {
            _showSuccess(
              '✅ Successfully created schedules for $rowsAffected employees for ${_getMonthName(widget.month)} ${widget.year}',
            );
          } else {
            _showWarning(
              '⚠️ No new schedules were created for ${_getMonthName(widget.month)} ${widget.year}.\n\nThis could mean:\n• Schedules already exist for this month\n• No active employees found\n• Employees are missing required data',
            );
          }
        }
      } else {
        String errorMsg = response['error'] ?? 'Unknown error';
        _showError('Failed to create bulk schedules: $errorMsg');
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      _showError('Error: $e');
    }
  }

  // Add this method for warning messages
  void _showWarning(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: warningColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: dangerColor),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: successColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: warningColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.people, color: warningColor, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Create Bulk Schedules',
                    style: headingStyle(context, size: 18),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primaryDark.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: primaryDark.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_month, color: primaryDark, size: 24),
                      const SizedBox(width: 12),
                      Text(
                        'Month: ${_getMonthName(widget.month)} ${widget.year}',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: warningColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: warningColor.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: warningColor, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'This will create rotation schedules for ALL active employees for the selected month using their assigned premises, shifts, and projects.',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: warningColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: primaryDark),
                    ),
                    child: Text('Cancel', style: bodyStyle(context)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitBulkSchedule,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: warningColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.people, color: Colors.white, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                'Create for All',
                                style: buttonStyle(context),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}

class EmployeeRotationResultScreen extends StatefulWidget {
  final Map<String, dynamic> employee;
  final int month;
  final int year;
  final Uint8List? employeeImage;

  const EmployeeRotationResultScreen({
    super.key,
    required this.employee,
    required this.month,
    required this.year,
    this.employeeImage,
  });

  @override
  State<EmployeeRotationResultScreen> createState() =>
      _EmployeeRotationResultScreenState();
}

class _EmployeeRotationResultScreenState
    extends State<EmployeeRotationResultScreen> {
  List<Map<String, dynamic>> rotationData = [];
  bool isLoading = true;
  bool isSharing = false;
  bool isViewing = false;
  bool isAddingSchedule = false;
  Map<String, String> shiftNames = {};
  Map<String, String> premisesNames = {};

  late bool _isMobile;
  late double _horizontalPadding;

  // Store the empno for API calls
  String _empNo = '';

  @override
  void initState() {
    super.initState();
    _extractEmpNo();
    _loadRotationData();
  }

  // Extract empno from employee data
  void _extractEmpNo() {
    // Try to get empno from various possible locations
    _empNo =
        widget.employee['empno']?.toString() ??
        widget.employee['EMPNO']?.toString() ??
        '';

    // If not found, try to get from nested recordsets
    if (_empNo.isEmpty && widget.employee['recordsets'] != null) {
      try {
        final recordsets = widget.employee['recordsets'] as List;
        if (recordsets.isNotEmpty && recordsets[0] is List) {
          final firstRecord = (recordsets[0] as List)[0];
          if (firstRecord is Map) {
            _empNo =
                firstRecord['empno']?.toString() ??
                firstRecord['EMPNO']?.toString() ??
                '';
          }
        }
      } catch (e) {
        print('Error extracting empno from recordsets: $e');
      }
    }

    // Last fallback - try to use empcd if empno not found
    if (_empNo.isEmpty) {
      _empNo =
          widget.employee['empcd']?.toString() ??
          widget.employee['EMPCD']?.toString() ??
          '';
      print('⚠️ empno not found, using empcd as fallback: $_empNo');
    } else {
      print('✅ Using empno for API calls: $_empNo');
    }
  }

  Future<void> _loadRotationData() async {
    if (!mounted) return;
    setState(() => isLoading = true);

    if (_empNo.isEmpty) {
      print('❌ No empno found for employee');
      if (mounted) setState(() => isLoading = false);
      return;
    }

    try {
      print(
        '📊 Fetching employee rotation for empno: $_empNo, ${widget.year}-${widget.month}',
      );

      // Use empno to fetch rotation data
      final data = await ApiService.fetchEmployeeRotation(
        _empNo, // Now using empno instead of empid
        widget.year,
        widget.month,
      );

      if (mounted) setState(() => rotationData = data);

      if (data.isNotEmpty) {
        for (var record in data) {
          final shiftId = record['SHIFT_ID']?.toString();
          final premisesId = record['PREMISESID']?.toString();

          if (shiftId != null && !shiftNames.containsKey(shiftId)) {
            ApiService.getShiftName(shiftId).then((name) {
              if (mounted) setState(() => shiftNames[shiftId] = name);
            });
          }

          if (premisesId != null && !premisesNames.containsKey(premisesId)) {
            ApiService.getPremisesName(premisesId).then((name) {
              if (mounted) setState(() => premisesNames[premisesId] = name);
            });
          }
        }
      }
    } catch (e) {
      debugPrint('❌ Error loading rotation data: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  // In _EmployeeRotationResultScreenState
  Future<Uint8List?> _generatePdfBytes() async {
    try {
      if (rotationData.isEmpty) throw Exception('No rotation data available');
      return await PDFGenerator.generateRotationReportBytes(
        widget.employee,
        rotationData,
        shiftNames,
        premisesNames,
        widget.month,
        widget.year,
        widget.employeeImage, // Pass the employee image
      );
    } catch (e) {
      debugPrint('❌ Error generating PDF: $e');
      return null;
    }
  }

  Future<void> _viewReport() async {
    if (isViewing) return;
    setState(() => isViewing = true);
    _showProgressDialog('Preparing Document', 'Generating PDF viewer...');

    try {
      final pdfBytes = await _generatePdfBytes();
      if (mounted) Navigator.pop(context);

      if (pdfBytes != null && mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PDFViewerScreen(
              pdfBytes: pdfBytes,
              employeeName: widget.employee['empname'] ?? 'Employee',
              month: _getMonthName(widget.month),
              year: widget.year,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showErrorSnackBar(e.toString());
    } finally {
      if (mounted) setState(() => isViewing = false);
    }
  }

  Future<void> _shareReport() async {
    if (isSharing) return;
    setState(() => isSharing = true);
    _showProgressDialog('Sharing Report', 'Encoding PDF file...');

    try {
      final pdfBytes = await _generatePdfBytes();
      if (mounted) Navigator.pop(context);

      if (pdfBytes != null && mounted) {
        final tempDir = await getTemporaryDirectory();
        final file = File(
          '${tempDir.path}/rotation_report_${DateTime.now().millisecondsSinceEpoch}.pdf',
        );
        await file.writeAsBytes(pdfBytes);

        final xFile = XFile(file.path, mimeType: 'application/pdf');
        await Share.shareXFiles(
          [xFile],
          text:
              'Rotation Report - ${widget.employee['empname'] ?? 'Employee'} (${_getMonthName(widget.month)} ${widget.year})',
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showErrorSnackBar(e.toString());
    } finally {
      if (mounted) setState(() => isSharing = false);
    }
  }

  Future<void> _addSchedule() async {
    if (isAddingSchedule) return;
    setState(() => isAddingSchedule = true);

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ShiftRotationFormDialog(
        employee: widget.employee,
        year: widget.year,
        month: widget.month,
        onScheduleAdded: () {
          _loadRotationData();
        },
      ),
    );

    setState(() => isAddingSchedule = false);
  }

  Future<void> _addScheduleForAll() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => BulkScheduleDialog(
        year: widget.year,
        month: widget.month,
        onScheduleAdded: () {
          _loadRotationData();
        },
      ),
    );
  }

  void _showProgressDialog(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text(
              title,
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
            Text(
              message,
              style: GoogleFonts.inter(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  // Helper to check if data exists
  bool get _hasRotationData => rotationData.isNotEmpty && !isLoading;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    _isMobile = screenWidth < 600;
    _horizontalPadding = _isMobile ? 16.0 : 32.0;

    final empName =
        widget.employee['empname']?.toString() ?? 'Unknown Employee';
    final empNoDisplay = widget.employee['empno']?.toString() ?? 'N/A';

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: getPrimaryGradient()),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Rotation Report',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        actions: [
          // Only show Add button when NO data exists
          if (!_hasRotationData)
            _buildHeaderAction(
              Icons.add_circle_outline,
              'Add',
              _addSchedule,
              isAddingSchedule,
            ),

          if (!_isMobile) ...[
            // View button - always visible when data exists
            if (_hasRotationData)
              _buildHeaderAction(
                Icons.visibility,
                'View',
                _viewReport,
                isViewing,
              ),

            // Share button - always visible when data exists
            if (_hasRotationData)
              _buildHeaderAction(Icons.share, 'Share', _shareReport, isSharing),

            // Only show Add All button when NO data exists
            if (!_hasRotationData)
              _buildHeaderAction(
                Icons.people,
                'Add All',
                _addScheduleForAll,
                false,
              ),
          ],
          _buildCompanyLogo(),
        ],
      ),
      body: Column(
        children: [
          _buildEmployeeHeader(empName, empNoDisplay),

          // Mobile action buttons - only show Add buttons when NO data exists
          if (_isMobile && !_hasRotationData)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildMobileActionButton(
                      Icons.add,
                      'Add Schedule',
                      _addSchedule,
                      isAddingSchedule,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMobileActionButton(
                      Icons.people,
                      'Add for All',
                      _addScheduleForAll,
                      false,
                    ),
                  ),
                ],
              ),
            ),

          // Mobile view/share buttons - only show when data exists
          if (_isMobile && _hasRotationData)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildMobileActionButton(
                      Icons.visibility,
                      'View Report',
                      _viewReport,
                      isViewing,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMobileActionButton(
                      Icons.share,
                      'Share',
                      _shareReport,
                      isSharing,
                    ),
                  ),
                ],
              ),
            ),

          Expanded(
            child: isLoading
                ? _buildLoadingState()
                : rotationData.isEmpty
                ? _buildEmptyState()
                : _buildRotationTimeline(),
          ),
        ],
      ),
      // Floating action button for mobile - only show when NO data exists
      floatingActionButton: _isMobile && !_hasRotationData
          ? FloatingActionButton.extended(
              onPressed: _addSchedule,
              label: Text('Add Schedule', style: buttonStyle(context)),
              icon: const Icon(Icons.add, color: Colors.white),
              backgroundColor: primaryDark,
            )
          : null,
    );
  }

  Widget _buildMobileActionButton(
    IconData icon,
    String label,
    VoidCallback action,
    bool loading,
  ) {
    return Container(
      decoration: BoxDecoration(
        gradient: getPrimaryGradient(),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ElevatedButton.icon(
        onPressed: loading ? null : action,
        icon: loading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(icon, color: Colors.white, size: 18),
        label: Text(label, style: buttonStyle(context, size: 12)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildEmployeeHeader(String name, String id) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: getPrimaryGradient(),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              _buildEmployeeImage(70),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Emp No: $id',
                      style: GoogleFonts.inter(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${_getMonthName(widget.month)} ${widget.year}',
                      style: GoogleFonts.inter(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Mobile circle actions - only show Add buttons when NO data exists
              if (_isMobile && !_hasRotationData)
                Column(
                  children: [
                    _buildCircleAction(
                      Icons.add,
                      _addSchedule,
                      isAddingSchedule,
                    ),
                    const SizedBox(height: 8),
                    _buildCircleAction(Icons.people, _addScheduleForAll, false),
                  ],
                ),
              // Mobile circle actions - show View/Share when data exists
              if (_isMobile && _hasRotationData)
                Column(
                  children: [
                    _buildCircleAction(
                      Icons.visibility,
                      _viewReport,
                      isViewing,
                    ),
                    const SizedBox(height: 8),
                    _buildCircleAction(Icons.share, _shareReport, isSharing),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRotationTimeline() {
    return AnimationLimiter(
      child: ListView.builder(
        padding: EdgeInsets.symmetric(
          horizontal: _horizontalPadding,
          vertical: 20,
        ),
        itemCount: rotationData.length,
        itemBuilder: (context, index) {
          final record = rotationData[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 400),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(child: _buildTimelineItem(record)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimelineItem(Map<String, dynamic> record) {
    DateTime? date;
    try {
      date = DateTime.parse(record['PUNCHDATE'].toString());
    } catch (_) {}

    return IntrinsicHeight(
      child: Row(
        children: [
          // Left Date Axis
          SizedBox(
            width: 50,
            child: Column(
              children: [
                Text(
                  date != null ? DateFormat('dd').format(date) : '??',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: primaryDark,
                  ),
                ),
                Text(
                  date != null
                      ? DateFormat('MMM').format(date).toUpperCase()
                      : '---',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Expanded(
                  child: VerticalDivider(
                    color: borderColor,
                    thickness: 2,
                    indent: 5,
                    endIndent: 5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 15),
          // Right Content Card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          premisesNames[record['PREMISESID']?.toString()] ??
                              record['PREMISESID'] ??
                              'Location',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      _buildBadge(
                        shiftNames[record['SHIFT_ID']?.toString()] ??
                            'Shift ${record['SHIFT_ID']}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.business_center_outlined,
                        size: 14,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          record['JOBNAME'] ?? 'General Duty',
                          style: GoogleFonts.inter(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (record['SONO'] != null)
                        Text(
                          '#${record['SONO']}',
                          style: GoogleFonts.robotoMono(
                            fontSize: 11,
                            color: accentGold,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                  if (record['WORKEDAS'] != null &&
                      record['WORKEDAS'].toString().isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Divider(),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline,
                          size: 14,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            "Role: ${record['WORKEDAS']}",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  // Edit Button
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _editSchedule(record),
                      icon: Icon(Icons.edit, size: 16, color: primaryDark),
                      label: Text(
                        'Edit',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: primaryDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeImage(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: accentGold, width: 2),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: widget.employeeImage != null
            ? Image.memory(widget.employeeImage!, fit: BoxFit.cover)
            : Container(
                color: Colors.white24,
                child: Center(
                  child: Text(
                    widget.employee['empname']?[0]?.toUpperCase() ?? '?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: size * 0.4,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: primaryLight.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          color: primaryLight,
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
      ),
    );
  }

  Widget _buildHeaderAction(
    IconData icon,
    String label,
    VoidCallback action,
    bool loading,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Center(
        child: TextButton.icon(
          onPressed: loading ? null : action,
          style: TextButton.styleFrom(
            backgroundColor: Colors.white10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: loading
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Icon(icon, color: Colors.white, size: 18),
          label: Text(label, style: const TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  Widget _buildCircleAction(IconData icon, VoidCallback action, bool loading) {
    return GestureDetector(
      onTap: loading ? null : action,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: Colors.white24,
          shape: BoxShape.circle,
        ),
        child: loading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }

  Widget _buildCompanyLogo() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Image.asset('assets/CompLogo.png', width: 38, height: 38),
      ),
    );
  }

  Widget _buildLoadingState() =>
      const Center(child: CircularProgressIndicator());

  Widget _buildEmptyState() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.calendar_today_outlined, size: 64, color: Colors.grey[300]),
        const SizedBox(height: 16),
        Text(
          "No Rotation Data Found",
          style: GoogleFonts.poppins(
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        // Show Add button in empty state
        ElevatedButton.icon(
          onPressed: _addSchedule,
          icon: const Icon(Icons.add),
          label: Text('Add Schedule', style: buttonStyle(context)),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryDark,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Show Add for All button in empty state
        OutlinedButton.icon(
          onPressed: _addScheduleForAll,
          icon: const Icon(Icons.people),
          label: Text(
            'Add for All Employees',
            style: TextStyle(color: primaryDark),
          ),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: primaryDark),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> _editSchedule(Map<String, dynamic> record) async {
    // Parse the date from the record
    DateTime? recordDate;
    try {
      recordDate = DateTime.parse(record['PUNCHDATE'].toString());
    } catch (_) {}

    if (recordDate == null) {
      _showErrorSnackBar('Invalid date format');
      return;
    }

    // Prepare existing record data for the dialog
    final existingRecord = {
      'ROTAID': record['ROTAID']?.toString(),
      'SHIFT_ID': record['SHIFT_ID']?.toString(),
      'PREMISESID': record['PREMISESID']?.toString(),
      'JOBNAME': record['JOBNAME']?.toString(),
      'WORKEDAS': record['WORKEDAS']?.toString(),
      'SONO': record['SONO']?.toString(),
      'PROJECTID': record['PROJECTID']?.toString(),
      'REMARK': record['REMARK']?.toString(),
      'PUNCHDATE': record['PUNCHDATE']?.toString(),
    };

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ShiftRotationFormDialog(
        employee: widget.employee,
        year: recordDate!.year,
        month: recordDate.month,
        onScheduleAdded: () {
          _loadRotationData(); // Refresh after update
        },
        existingRecord: existingRecord,
        isUpdateMode: true,
      ),
    );
  }
}

// Main Schedule Rotation Responsive Screen (Modified with Admin Actions)
class ScheduleRotationResponsive extends StatefulWidget {
  final String employeeId;

  const ScheduleRotationResponsive({super.key, required this.employeeId});

  @override
  State<ScheduleRotationResponsive> createState() =>
      _ScheduleRotationResponsiveState();
}

class _ScheduleRotationResponsiveState
    extends State<ScheduleRotationResponsive> {
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;
  Map<String, dynamic>? searchedEmployee;
  bool isSearching = false;
  final TextEditingController _empSearchController = TextEditingController();

  Uint8List? _employeeImage;
  bool _isLoadingImage = false;

  // Responsive variables
  late bool _isMobile;
  late bool _isTablet;
  late bool _isDesktop;
  late double _horizontalPadding;
  late double _verticalPadding;
  late double _contentWidth;

  @override
  void initState() {
    super.initState();
  }

  void _updateResponsiveValues() {
    final screenWidth = MediaQuery.of(context).size.width;

    setState(() {
      _isMobile = screenWidth < 600;
      _isTablet = screenWidth >= 600 && screenWidth < 1200;
      _isDesktop = screenWidth >= 1200;

      if (_isMobile) {
        _horizontalPadding = 16.0;
        _verticalPadding = 16.0;
        _contentWidth = screenWidth * 0.95;
      } else if (_isTablet) {
        _horizontalPadding = 24.0;
        _verticalPadding = 20.0;
        _contentWidth = screenWidth * 0.9;
      } else {
        _horizontalPadding = 32.0;
        _verticalPadding = 24.0;
        _contentWidth = screenWidth * 0.85;
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateResponsiveValues();
  }

  void _resetToDefault() {
    setState(() {
      selectedMonth = DateTime.now().month;
      selectedYear = DateTime.now().year;
      searchedEmployee = null;
      _empSearchController.clear();
      _employeeImage = null;
      _isLoadingImage = false;
    });
  }

  Future<void> _loadEmployeeImage(String empno) async {
    if (empno.isEmpty) return;

    setState(() {
      _isLoadingImage = true;
      _employeeImage = null;
    });

    try {
      final response = await dio.get('/reports/searchEmployee/$empno');

      if (response.statusCode == 200) {
        if (response.data['recordsets'] != null &&
            response.data['recordsets'].isNotEmpty &&
            response.data['recordsets'][0].isNotEmpty) {
          final employeeData = response.data['recordsets'][0][0];

          if (employeeData['ImageStream'] != null &&
              employeeData['ImageStream']['data'] != null) {
            final List<int> imageData = List<int>.from(
              employeeData['ImageStream']['data'],
            );
            setState(() {
              _employeeImage = Uint8List.fromList(imageData);
              _isLoadingImage = false;
            });
            return;
          }
        }
      }
      setState(() {
        _isLoadingImage = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingImage = false;
      });
    }
  }

  Future<void> _searchEmployeeByCode(String code) async {
    if (code.isEmpty) {
      _showError('Please enter an employee code');
      return;
    }

    setState(() {
      isSearching = true;
      searchedEmployee = null;
      _employeeImage = null;
      _isLoadingImage = false;
    });

    try {
      Map<String, dynamic>? employee;

      try {
        employee = await ApiService.searchEmployeeByCode(code);
      } catch (e) {
        print('⚠️ searchEmployeeByCode failed: $e');
      }

      if (employee == null) {
        try {
          employee = await ApiService.searchEmployeeByEmpno(code);
        } catch (e) {
          print('⚠️ searchEmployeeByEmpno failed: $e');
        }
      }

      if (employee != null) {
        setState(() => searchedEmployee = employee);

        final empno =
            employee['empno']?.toString() ??
            employee['EMPNO']?.toString() ??
            employee['Empno']?.toString();

        if (empno != null && empno.isNotEmpty) {
          _loadEmployeeImage(empno);
        }

        _showSuccess('Employee ${employee['empname']} loaded successfully');
      } else {
        _showError('No employee found with code: $code');
      }
    } catch (e) {
      print('❌ Error searching employee: $e');
      _showError('Error searching employee: $e');
    } finally {
      setState(() => isSearching = false);
    }
  }

  // NEW: Add schedule for all from main screen
  Future<void> _addScheduleForAll() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => BulkScheduleDialog(
        year: selectedYear,
        month: selectedMonth,
        onScheduleAdded: () {
          _showSuccess('Schedule added for all employees');
        },
      ),
    );
  }

  Widget _buildImageWidget(double size, {required bool isCircle}) {
    if (_isLoadingImage) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: isCircle ? null : BorderRadius.circular(15),
          ),
        ),
      );
    }

    if (_employeeImage != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: isCircle ? null : BorderRadius.circular(15),
          border: Border.all(color: accentGold, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: accentGold.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: isCircle
              ? BorderRadius.circular(size / 2)
              : BorderRadius.circular(13),
          child: Image.memory(_employeeImage!, fit: BoxFit.cover),
        ),
      );
    }

    return _buildFallbackImage(size, isCircle);
  }

  Widget _buildFallbackImage(double size, bool isCircle) {
    final empName = searchedEmployee?['empname']?.toString() ?? 'E';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: getPrimaryGradient(),
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(15),
        border: Border.all(color: accentGold, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: accentGold.withOpacity(0.3),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Text(
          empName.isNotEmpty ? empName[0].toUpperCase() : 'E',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: size * 0.4,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchedEmployeeInfo() {
    if (searchedEmployee == null) return const SizedBox();

    final empName = searchedEmployee!['empname']?.toString() ?? 'Unknown';
    final empNo = searchedEmployee!['empno']?.toString() ?? 'N/A';
    final empCd = searchedEmployee!['empcd']?.toString() ?? 'N/A';
    final designation = searchedEmployee!['designation_name']?.toString() ?? '';
    final division = searchedEmployee!['division_name']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: EdgeInsets.all(_isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: primaryDark.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primaryDark.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          _buildImageWidget(_isDesktop ? 70 : 50, isCircle: true),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  empName,
                  style: subheadingStyle(context, size: _isMobile ? 14 : 16),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: accentGold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'No: $empNo',
                        style: GoogleFonts.inter(
                          color: accentGold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: primaryDark.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'CD: $empCd',
                        style: GoogleFonts.inter(
                          color: primaryDark,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                if (designation.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(designation, style: bodyStyle(context, size: 11)),
                ],
                if (division.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    division,
                    style: bodyStyle(
                      context,
                      size: 10,
                    ).copyWith(fontStyle: FontStyle.italic),
                  ),
                ],
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: dangerColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              icon: Icon(Icons.close, color: dangerColor, size: 20),
              onPressed: () {
                setState(() {
                  searchedEmployee = null;
                  _empSearchController.clear();
                  _employeeImage = null;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeSearchField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryDark.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.search, color: primaryDark, size: 20),
            ),
            const SizedBox(width: 12),
            Text(
              'Search Employee',
              style: subheadingStyle(context, size: _isMobile ? 14 : 16),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(16),
            color: surfaceColor,
            boxShadow: [
              BoxShadow(
                color: primaryDark.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _empSearchController,
                  decoration: InputDecoration(
                    hintText: 'Enter Employee Code (e.g., 618 or 172)',
                    hintStyle: GoogleFonts.inter(color: textSecondary),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                  style: GoogleFonts.inter(
                    color: textPrimary,
                    fontSize: _isMobile ? 14 : 16,
                  ),
                  onFieldSubmitted: _searchEmployeeByCode,
                ),
              ),
              if (isSearching)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: primaryDark,
                    ),
                  ),
                )
              else
                Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: getPrimaryGradient(),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.search,
                      color: Colors.white,
                      size: 22,
                    ),
                    onPressed: () =>
                        _searchEmployeeByCode(_empSearchController.text),
                  ),
                ),
            ],
          ),
        ),
        if (searchedEmployee != null) _buildSearchedEmployeeInfo(),
      ],
    );
  }

  Widget _buildMonthYearSelection() {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryDark.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.calendar_today, color: primaryDark, size: 20),
            ),
            const SizedBox(width: 12),
            Text(
              'Select Period',
              style: subheadingStyle(context, size: _isMobile ? 14 : 16),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(16),
            color: surfaceColor,
            boxShadow: [
              BoxShadow(
                color: primaryDark.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.calendar_month, color: primaryDark, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: selectedMonth,
                      isExpanded: true,
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: accentGold,
                        size: 28,
                      ),
                      style: GoogleFonts.inter(
                        color: textPrimary,
                        fontSize: _isMobile ? 14 : 16,
                        fontWeight: FontWeight.w600,
                      ),
                      items: List.generate(12, (i) {
                        return DropdownMenuItem(
                          value: i + 1,
                          child: Text(months[i]),
                        );
                      }),
                      onChanged: (value) => setState(
                        () => selectedMonth = value ?? selectedMonth,
                      ),
                    ),
                  ),
                ),
                Container(
                  height: 30,
                  width: 1,
                  color: borderColor,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: selectedYear,
                      isExpanded: true,
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: accentGold,
                        size: 28,
                      ),
                      style: GoogleFonts.inter(
                        color: textPrimary,
                        fontSize: _isMobile ? 14 : 16,
                        fontWeight: FontWeight.w600,
                      ),
                      items: List.generate(5, (i) {
                        final year = DateTime.now().year - 2 + i;
                        return DropdownMenuItem(
                          value: year,
                          child: Text(year.toString()),
                        );
                      }),
                      onChanged: (value) =>
                          setState(() => selectedYear = value ?? selectedYear),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: GoogleFonts.inter())),
          ],
        ),
        backgroundColor: dangerColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: GoogleFonts.inter())),
          ],
        ),
        backgroundColor: successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _updateResponsiveValues();

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: getPrimaryGradient()),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentGold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.rotate_left,
                  color: accentGold,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Rotation Report',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (!_isMobile)
                    Text(
                      'View employee rotation schedules',
                      style: GoogleFonts.inter(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          // NEW: Admin action - Add schedule for all
          if (_isDesktop)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(
                child: TextButton.icon(
                  onPressed: _addScheduleForAll,
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white10,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.people, color: Colors.white, size: 18),
                  label: const Text(
                    'Add All',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Hero(
              tag: 'companyLogo',
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(08),
                ),
                height: 80,
                width: 60,
                child: Image.asset(
                  'assets/YateemLogo.png',
                  height: 50,
                  width: 50,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.white,
                    child: Icon(Icons.business, color: primaryDark),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [backgroundColor, backgroundColor.withOpacity(0.95)],
          ),
        ),
        child: Center(
          child: Container(
            width: _contentWidth,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: _horizontalPadding,
                vertical: _verticalPadding,
              ),
              child: AnimationLimiter(
                child: Column(
                  children: AnimationConfiguration.toStaggeredList(
                    duration: const Duration(milliseconds: 500),
                    childAnimationBuilder: (widget) => SlideAnimation(
                      verticalOffset: 50.0,
                      child: FadeInAnimation(child: widget),
                    ),
                    children: [
                      // Main Form Card
                      Container(
                        decoration: elevatedCardDecoration(),
                        child: Padding(
                          padding: EdgeInsets.all(_isMobile ? 20 : 30),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Header
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: primaryDark.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.search,
                                      color: primaryDark,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Find Employee Schedule',
                                          style: headingStyle(
                                            context,
                                            size: _isMobile ? 18 : 20,
                                          ),
                                        ),
                                        Text(
                                          'Search by employee code to view rotation',
                                          style: bodyStyle(context, size: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),

                              // Search Field
                              _buildEmployeeSearchField(),
                              const SizedBox(height: 20),

                              // Month/Year Selection
                              _buildMonthYearSelection(),
                              const SizedBox(height: 24),

                              // Info Box
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: primaryDark.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: primaryDark.withOpacity(0.2),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: primaryDark,
                                      size: 24,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Text(
                                        "Search for an employee by ID, then select month and year to view their rotation schedule",
                                        style: GoogleFonts.inter(
                                          color: primaryDark,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),

                              // Action Buttons
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: _resetToDefault,
                                      style: OutlinedButton.styleFrom(
                                        side: BorderSide(
                                          color: primaryDark.withOpacity(0.5),
                                          width: 1.5,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.refresh,
                                            color: primaryDark,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Reset',
                                            style: GoogleFonts.inter(
                                              color: primaryDark,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: searchedEmployee != null
                                            ? getPrimaryGradient()
                                            : null,
                                        color: searchedEmployee == null
                                            ? Colors.grey.shade300
                                            : null,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: searchedEmployee != null
                                            ? [
                                                BoxShadow(
                                                  color: primaryDark
                                                      .withOpacity(0.4),
                                                  blurRadius: 12,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ]
                                            : [],
                                      ),
                                      child: ElevatedButton(
                                        onPressed: searchedEmployee != null
                                            ? () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        EmployeeRotationResultScreen(
                                                          employee:
                                                              searchedEmployee!,
                                                          month: selectedMonth,
                                                          year: selectedYear,
                                                          employeeImage:
                                                              _employeeImage,
                                                        ),
                                                  ),
                                                );
                                              }
                                            : null,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          shadowColor: Colors.transparent,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.visibility,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'View Schedule',
                                              style: GoogleFonts.inter(
                                                color: Colors.white,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      // NEW: Floating action button for mobile to add schedule for all
      floatingActionButton: _isMobile
          ? FloatingActionButton(
              onPressed: _addScheduleForAll,
              backgroundColor: warningColor,
              child: const Icon(Icons.people, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.inter(fontSize: 12, color: textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSearchChip(String code, String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: primaryDark.withOpacity(0.05),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: primaryDark.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            code,
            style: GoogleFonts.poppins(
              color: primaryDark,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '•',
            style: GoogleFonts.poppins(color: primaryDark, fontSize: 12),
          ),
          const SizedBox(width: 4),
          Text(
            name,
            style: GoogleFonts.inter(color: textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// Complete corrected ShiftRotationFormDialog - Following the pattern from shift_rotation_responsive.dart

// Complete ShiftRotationFormDialog with Insert and Update functionality
class ShiftRotationFormDialog extends StatefulWidget {
  final Map<String, dynamic> employee;
  final int year;
  final int month;
  final VoidCallback onScheduleAdded;
  final Map<String, dynamic>? existingRecord;
  final bool isUpdateMode;

  const ShiftRotationFormDialog({
    super.key,
    required this.employee,
    required this.year,
    required this.month,
    required this.onScheduleAdded,
    this.existingRecord,
    this.isUpdateMode = false,
  });

  @override
  State<ShiftRotationFormDialog> createState() =>
      _ShiftRotationFormDialogState();
}

class _ShiftRotationFormDialogState extends State<ShiftRotationFormDialog>
    with SingleTickerProviderStateMixin {
  // Color Palette
  final Color primaryDark = const Color(0xFF1E2A5A);
  final Color primaryLight = const Color(0xFF3A4A7A);
  final Color accentGold = const Color(0xFFD4AF37);
  final Color borderColor = const Color(0xFFE2E8F0);
  final Color textPrimary = const Color(0xFF1E293B);
  final Color textSecondary = const Color(0xFF64748B);
  final Color dangerColor = const Color(0xFFEF4444);
  final Color successColor = const Color(0xFF10B981);
  final Color warningColor = const Color(0xFFF59E0B);

  // Form fields
  String? selectedShiftId;
  String? selectedPremisesId;
  final TextEditingController _remarkController = TextEditingController();
  final TextEditingController _jobNameController = TextEditingController();
  final TextEditingController _sonoController = TextEditingController();

  // Date range
  DateTime? _startDate;
  DateTime? _endDate;

  // Project and SONO
  String? selectedProjectId;
  String? selectedProjectName;
  String? selectedSONO;
  String? selectedJobName;
  String? selectedWorkedAsDesignationId;

  // Data lists
  List<dynamic> _shifts = [];
  List<dynamic> _premises = [];
  List<dynamic> _designations = [];
  List<dynamic> _projects = [];
  List<dynamic> _jobs = [];

  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _isSearchingProjects = false;
  bool _isLoadingJobs = false;
  Timer? _debounceTimer;

  // Search controllers
  final TextEditingController _projectSearchController =
      TextEditingController();

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();

    // If in update mode, use the existing record's date (single day)
    if (widget.isUpdateMode && widget.existingRecord != null) {
      try {
        final recordDate = DateTime.parse(
          widget.existingRecord!['PUNCHDATE']?.toString() ?? '',
        );
        _startDate = recordDate;
        _endDate = recordDate;

        // Pre-fill existing values
        selectedShiftId = widget.existingRecord!['SHIFT_ID']?.toString();
        selectedPremisesId = widget.existingRecord!['PREMISESID']?.toString();
        selectedProjectId = widget.existingRecord!['PROJECTID']?.toString();
        selectedSONO = widget.existingRecord!['SONO']?.toString();
        selectedJobName = widget.existingRecord!['JOBNAME']?.toString();
        _jobNameController.text =
            widget.existingRecord!['JOBNAME']?.toString() ?? '';
        _sonoController.text = widget.existingRecord!['SONO']?.toString() ?? '';
        _remarkController.text =
            widget.existingRecord!['REMARK']?.toString() ?? '';

        // Set project search text
        if (selectedProjectId != null && selectedProjectId!.isNotEmpty) {
          _projectSearchController.text = selectedProjectId!;
        }

        // Set worked as
        final workedAs = widget.existingRecord!['WORKEDAS']?.toString();
        if (workedAs != null && workedAs.isNotEmpty) {
          selectedWorkedAsDesignationId = workedAs;
        }
      } catch (e) {
        print('Error parsing existing record: $e');
        _startDate = DateTime(widget.year, widget.month, 1);
        _endDate = DateTime(widget.year, widget.month + 1, 0);
      }
    } else {
      // Set default date range to the selected month
      _startDate = DateTime(widget.year, widget.month, 1);
      _endDate = DateTime(widget.year, widget.month + 1, 0);
    }

    _loadInitialData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _debounceTimer?.cancel();
    _remarkController.dispose();
    _jobNameController.dispose();
    _sonoController.dispose();
    _projectSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    await Future.wait([_loadShifts(), _loadPremises(), _loadDesignations()]);
    setState(() => _isLoading = false);

    // After loading data, validate that selected values exist in the lists
    if (widget.isUpdateMode && widget.existingRecord != null) {
      // Check if selectedShiftId exists in shifts list
      if (selectedShiftId != null) {
        bool shiftExists = _shifts.any((shift) {
          final shiftMap = shift as Map<String, dynamic>;
          return shiftMap['SHIFT_ID']?.toString() == selectedShiftId;
        });
        if (!shiftExists) {
          print('⚠️ Selected shift $selectedShiftId not found in shifts list');
          selectedShiftId = null;
        }
      }

      // Check if selectedPremisesId exists in premises list
      if (selectedPremisesId != null) {
        bool premisesExists = _premises.any((premises) {
          final premisesMap = premises as Map<String, dynamic>;
          return premisesMap['PREMISESID']?.toString() == selectedPremisesId;
        });
        if (!premisesExists) {
          print(
            '⚠️ Selected premises $selectedPremisesId not found in premises list',
          );
          selectedPremisesId = null;
        }
      }

      // If we have a project ID, load jobs
      if (selectedProjectId != null && selectedProjectId!.isNotEmpty) {
        await _loadJobsForProject(selectedProjectId!);
      }
    }
  }

  Future<void> _loadShifts() async {
    try {
      final data = await AuthApi.getShifts();
      if (data['recordsets'] != null && data['recordsets'].isNotEmpty) {
        setState(() {
          _shifts = data['recordsets'][0] as List;
        });
      }
    } catch (e) {
      print('❌ Error loading shifts: $e');
    }
  }

  Future<void> _loadPremises() async {
    try {
      final data = await AuthApi.getAllPremises();
      if (data['recordsets'] != null && data['recordsets'].isNotEmpty) {
        setState(() {
          _premises = data['recordsets'][0] as List;
        });
      }
    } catch (e) {
      print('❌ Error loading premises: $e');
    }
  }

  Future<void> _loadDesignations() async {
    try {
      final data = await AuthApi.getDesignations();
      if (data['recordsets'] != null && data['recordsets'].isNotEmpty) {
        setState(() {
          _designations = data['recordsets'][0] as List;
        });

        // If in update mode, find designation ID by name
        if (widget.isUpdateMode && selectedWorkedAsDesignationId != null) {
          for (var designation in _designations) {
            if (designation is Map<String, dynamic>) {
              if (designation['NAME']?.toString() ==
                  selectedWorkedAsDesignationId) {
                setState(() {
                  selectedWorkedAsDesignationId = designation['DESIGNATION_ID']
                      ?.toString();
                });
                break;
              }
            }
          }
        }
      }
    } catch (e) {
      print('❌ Error loading designations: $e');
    }
  }

  Future<void> _searchProjects(String searchTerm) async {
    _debounceTimer?.cancel();

    if (searchTerm.isEmpty) {
      setState(() {
        _projects = [];
        _isSearchingProjects = false;
      });
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      setState(() => _isSearchingProjects = true);

      try {
        final data = await AuthApi.searchProjects(searchTerm);

        if (data['recordsets'] != null &&
            data['recordsets'].isNotEmpty &&
            data['recordsets'][0] is List) {
          final List<dynamic> results = data['recordsets'][0];
          final Map<String, Map<String, dynamic>> projectMap = {};

          for (var item in results) {
            final projectId = item['projectid']?.toString() ?? '';
            if (projectId.isNotEmpty && !projectMap.containsKey(projectId)) {
              projectMap[projectId] = {
                'projectid': projectId,
                'jobname': item['jobname']?.toString() ?? '',
                'sono': item['sono']?.toString() ?? '',
              };
            }
          }

          final List<dynamic> projectList = projectMap.values.toList();

          setState(() {
            _projects = projectList;
            _isSearchingProjects = false;
          });
        } else {
          setState(() {
            _projects = [];
            _isSearchingProjects = false;
          });
        }
      } catch (e) {
        print('❌ Error searching projects: $e');
        setState(() {
          _projects = [];
          _isSearchingProjects = false;
        });
      }
    });
  }

  Future<List<dynamic>> _loadJobsForProject(String projectId) async {
    // Return cached jobs if available
    if (_jobCache.containsKey(projectId)) {
      print(
        '📦 Using cached jobs for project: $projectId (${_jobCache[projectId]?.length} jobs)',
      );
      return _jobCache[projectId]!;
    }

    // Prevent multiple simultaneous loads for the same project
    if (_loadingProjects[projectId] == true) {
      print('⏳ Already loading jobs for project: $projectId, waiting...');
      await Future.delayed(const Duration(milliseconds: 100));
      return _loadJobsForProject(projectId);
    }

    _loadingProjects[projectId] = true;

    try {
      print('🔄 Loading jobs for project: $projectId');
      final jobs = await AuthApi.getJobsByProject(projectId);

      // Cache the jobs
      _jobCache[projectId] = jobs;
      print('✅ Cached ${jobs.length} jobs for project: $projectId');

      return jobs;
    } catch (e) {
      print('❌ Error loading jobs for $projectId: $e');
      return [];
    } finally {
      _loadingProjects[projectId] = false;
    }
  }

  Future<void> _submitSchedule() async {
    if (!_validateForm()) return;

    setState(() => _isSubmitting = true);

    try {
      // Extract empno from employee data
      String empNo =
          widget.employee['empno']?.toString() ??
          widget.employee['EMPNO']?.toString() ??
          '';

      if (empNo.isEmpty && widget.employee['recordsets'] != null) {
        try {
          final recordsets = widget.employee['recordsets'] as List;
          if (recordsets.isNotEmpty && recordsets[0] is List) {
            final firstRecord = (recordsets[0] as List)[0];
            if (firstRecord is Map) {
              empNo =
                  firstRecord['empno']?.toString() ??
                  firstRecord['EMPNO']?.toString() ??
                  '';
            }
          }
        } catch (e) {
          print('Error extracting empno from recordsets: $e');
        }
      }

      if (empNo.isEmpty) {
        _showError('Employee Number not found. Please search again.');
        setState(() => _isSubmitting = false);
        return;
      }

      print('✅ Using Employee Number (empno): $empNo');

      // Generate dates
      List<DateTime> dates = [];
      DateTime current = _startDate!;
      while (current.isBefore(_endDate!.add(const Duration(days: 1)))) {
        dates.add(current);
        current = current.add(const Duration(days: 1));
      }

      int successCount = 0;
      int failCount = 0;

      for (var date in dates) {
        final formattedDate =
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

        Map<String, dynamic> result;

        if (widget.isUpdateMode) {
          // UPDATE: Use the update API
          result = await AuthApi.updateSingleRotation(
            rotaId: widget.existingRecord?['ROTAID']?.toString() ?? '',
            empNo: empNo,
            punchDate: formattedDate,
            shiftId: selectedShiftId!,
            premisesId: selectedPremisesId ?? '9999',
            jobName: selectedJobName ?? selectedSONO ?? '',
            workedAs: _getDesignationName(selectedWorkedAsDesignationId),
            sono: selectedSONO ?? '',
            projectId: selectedProjectId ?? '',
            remark: _remarkController.text.trim(),
          );
        } else {
          // INSERT: First check if exists
          final bool exists = await AuthApi.checkIfEmployeeRotationExists(
            empNo: empNo,
            startDate: _startDate!,
            endDate: _endDate!,
          );

          if (exists) {
            setState(() => _isSubmitting = false);
            _showWarning('Schedule already exists. Use Edit to modify.');
            return;
          }

          result = await AuthApi.insertSingleRotation(
            empNo: empNo,
            punchDate: formattedDate,
            shiftId: selectedShiftId!,
            premisesId: selectedPremisesId ?? '9999',
            jobName: selectedJobName ?? selectedSONO ?? '',
            workedAs: _getDesignationName(selectedWorkedAsDesignationId),
            sono: selectedSONO ?? '',
            projectId: selectedProjectId ?? '',
            remark: _remarkController.text.trim(),
            year: widget.year,
            month: widget.month,
          );
        }

        if (result['success'] == true) {
          successCount++;
        } else {
          failCount++;
          print('Failed for date $formattedDate: ${result['error']}');
        }
      }

      if (successCount > 0) {
        widget.onScheduleAdded();
        if (mounted) {
          Navigator.pop(context, true);
          String action = widget.isUpdateMode ? 'Updated' : 'Added';
          if (failCount == 0) {
            _showSuccess('$action $successCount schedule(s) successfully');
          } else {
            _showWarning(
              '$action $successCount schedule(s), but $failCount failed',
            );
          }
        }
      } else {
        _showError(
          'Failed to ${widget.isUpdateMode ? 'update' : 'add'} schedules',
        );
      }
    } catch (e) {
      print('❌ Error submitting schedule: $e');
      _showError('Error: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  bool _validateForm() {
    if (selectedShiftId == null) {
      _showError('Please select a shift');
      return false;
    }
    if (selectedProjectId == null) {
      _showError('Please select a project');
      return false;
    }
    if (selectedSONO == null && _sonoController.text.isEmpty) {
      _showError('Please select SONO/Job');
      return false;
    }
    if (_startDate == null) {
      _showError('Please select start date');
      return false;
    }
    if (_endDate == null) {
      _showError('Please select end date');
      return false;
    }
    return true;
  }

  String _getDesignationName(String? designationId) {
    if (designationId == null || designationId.isEmpty) return '';
    for (var designation in _designations) {
      if (designation is Map<String, dynamic>) {
        if (designation['DESIGNATION_ID']?.toString() == designationId) {
          return designation['NAME']?.toString() ?? '';
        }
      }
    }
    return '';
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: dangerColor),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: successColor),
    );
  }

  void _showWarning(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: warningColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final empName = widget.employee['empname']?.toString() ?? 'Employee';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Container(
        width: isMobile ? MediaQuery.of(context).size.width - 40 : 700,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [primaryDark, primaryLight],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: accentGold.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      widget.isUpdateMode
                          ? Icons.edit
                          : Icons.add_circle_outline,
                      color: accentGold,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.isUpdateMode
                              ? 'Edit Shift Rotation'
                              : 'Add Shift Rotation',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          widget.isUpdateMode
                              ? 'Update schedule for: $empName'
                              : 'For: $empName',
                          style: GoogleFonts.inter(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Form Body
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    if (_isLoading && _shifts.isEmpty)
                      const Center(child: CircularProgressIndicator())
                    else ...[
                      _buildDateRangePicker(isMobile),
                      const SizedBox(height: 20),
                      _buildShiftDropdown(isMobile),
                      const SizedBox(height: 20),
                      _buildProjectSearch(isMobile),
                      const SizedBox(height: 20),
                      _buildSONODropdown(isMobile),
                      const SizedBox(height: 20),
                      _buildPremisesDropdown(isMobile),
                      const SizedBox(height: 20),
                      _buildWorkedAsDropdown(isMobile),
                      const SizedBox(height: 20),
                      _buildRemarkField(isMobile),
                    ],
                  ],
                ),
              ),
            ),
            // Footer Buttons
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: borderColor.withOpacity(0.5)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: primaryDark),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.inter(
                          color: primaryDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primaryDark, primaryLight],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitSchedule,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    widget.isUpdateMode
                                        ? Icons.update
                                        : Icons.save,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    widget.isUpdateMode
                                        ? 'Update Schedule'
                                        : 'Save Schedule',
                                    style: GoogleFonts.inter(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangePicker(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.isUpdateMode ? 'Date *' : 'Date Range *',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        widget.isUpdateMode
            ? _buildDateCard('Date', _startDate, () => _selectDate(true))
            : Row(
                children: [
                  Expanded(
                    child: _buildDateCard(
                      'Start Date',
                      _startDate,
                      () => _selectDate(true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDateCard(
                      'End Date',
                      _endDate,
                      _startDate != null ? () => _selectDate(false) : null,
                      enabled: _startDate != null,
                    ),
                  ),
                ],
              ),
      ],
    );
  }

  Widget _buildDateCard(
    String label,
    DateTime? date,
    VoidCallback? onTap, {
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 12, color: textSecondary),
        ),
        const SizedBox(height: 4),
        InkWell(
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(
                color: enabled ? borderColor : Colors.grey.shade200,
              ),
              borderRadius: BorderRadius.circular(12),
              color: enabled ? Colors.white : Colors.grey.shade50,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: enabled ? primaryDark : textSecondary,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    date != null
                        ? '${date.day}/${date.month}/${date.year}'
                        : 'Select',
                    style: GoogleFonts.inter(
                      color: enabled && date != null
                          ? textPrimary
                          : textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  color: enabled ? accentGold : textSecondary,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate(bool isStartDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStartDate
          ? (_startDate ?? DateTime.now())
          : (_endDate ?? _startDate!),
      firstDate: DateTime(widget.year, widget.month, 1),
      lastDate: DateTime(widget.year, widget.month + 1, 0),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(_startDate!))
            _endDate = null;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Widget _buildShiftDropdown(bool isMobile) {
    // Ensure selectedShiftId exists in the items list
    String? validShiftId = selectedShiftId;
    if (validShiftId != null && _shifts.isNotEmpty) {
      bool exists = _shifts.any((shift) {
        final shiftMap = shift as Map<String, dynamic>;
        return shiftMap['SHIFT_ID']?.toString() == validShiftId;
      });
      if (!exists) {
        validShiftId = null;
        // Schedule a microtask to update the state
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => selectedShiftId = null);
        });
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shift *',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: validShiftId,
              hint: Text(
                _shifts.isEmpty ? 'Loading shifts...' : 'Select Shift',
                style: GoogleFonts.inter(color: textSecondary),
              ),
              isExpanded: true,
              items: [
                // Add a null option
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('Select Shift'),
                ),
                ..._shifts.map((shift) {
                  final shiftMap = shift as Map<String, dynamic>;
                  return DropdownMenuItem<String>(
                    value: shiftMap['SHIFT_ID'].toString(),
                    child: Text(
                      shiftMap['SHIFT_DESC']?.toString() ??
                          'Shift ${shiftMap['SHIFT_ID']}',
                      style: GoogleFonts.inter(color: textPrimary),
                    ),
                  );
                }).toList(),
              ],
              onChanged: (value) => setState(() => selectedShiftId = value),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPremisesDropdown(bool isMobile) {
    // Ensure selectedPremisesId exists in the items list
    String? validPremisesId = selectedPremisesId;
    if (validPremisesId != null && _premises.isNotEmpty) {
      bool exists = _premises.any((premises) {
        final premisesMap = premises as Map<String, dynamic>;
        return premisesMap['PREMISESID']?.toString() == validPremisesId;
      });
      if (!exists) {
        validPremisesId = null;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => selectedPremisesId = null);
        });
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Premises',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: validPremisesId,
              hint: Text(
                _premises.isEmpty ? 'Loading premises...' : 'Select Premises',
                style: GoogleFonts.inter(color: textSecondary),
              ),
              isExpanded: true,
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('Select Premises'),
                ),
                ..._premises.map((premises) {
                  final premisesMap = premises as Map<String, dynamic>;
                  return DropdownMenuItem<String>(
                    value: premisesMap['PREMISESID'].toString(),
                    child: Text(
                      premisesMap['PREMISESNAME']?.toString() ??
                          'Premises ${premisesMap['PREMISESID']}',
                      style: GoogleFonts.inter(color: textPrimary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
              ],
              onChanged: (value) => setState(() => selectedPremisesId = value),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProjectSearch(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Project *',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),
          child: Column(
            children: [
              TextFormField(
                controller: _projectSearchController,
                decoration: InputDecoration(
                  hintText: 'Search project code...',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(16),
                  prefixIcon: Icon(Icons.search, color: primaryDark),
                  suffixIcon: _isSearchingProjects
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : (_projectSearchController.text.isNotEmpty)
                      ? IconButton(
                          icon: Icon(Icons.close, color: textSecondary),
                          onPressed: () {
                            _projectSearchController.clear();
                            setState(() {
                              _projects = [];
                              selectedProjectId = null;
                              selectedSONO = null;
                              selectedJobName = null;
                              _jobs = [];
                            });
                          },
                        )
                      : null,
                ),
                onChanged: _searchProjects,
              ),
              if (_projects.isNotEmpty)
                Container(
                  constraints: BoxConstraints(maxHeight: isMobile ? 200 : 250),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: borderColor.withOpacity(0.5)),
                    ),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _projects.length,
                    itemBuilder: (context, index) {
                      final project = _projects[index] as Map<String, dynamic>;
                      final projectId = project['projectid'] ?? '';
                      return InkWell(
                        onTap: () {
                          setState(() {
                            selectedProjectId = projectId;
                            selectedProjectName = projectId;
                            _projectSearchController.text = projectId;
                            _projects = [];
                          });
                          _loadJobsForProject(projectId);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: index < _projects.length - 1
                                ? Border(
                                    bottom: BorderSide(
                                      color: borderColor.withOpacity(0.3),
                                    ),
                                  )
                                : null,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [primaryDark, primaryLight],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    projectId.substring(
                                      0,
                                      min(2, projectId.length),
                                    ),
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  projectId,
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w600,
                                    color: textPrimary,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios,
                                color: primaryDark,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
        if (selectedProjectId != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: successColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: successColor, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Selected: $selectedProjectId',
                    style: GoogleFonts.inter(
                      color: successColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSONODropdown(bool isMobile) {
    // Ensure selectedSONO exists in the jobs list
    String? validSONO = selectedSONO;
    if (validSONO != null && _jobs.isNotEmpty) {
      bool exists = _jobs.any((job) {
        final jobMap = job as Map<String, dynamic>;
        return jobMap['sono']?.toString() == validSONO;
      });
      if (!exists) {
        validSONO = null;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => selectedSONO = null);
        });
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'SONO / Job *',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: textPrimary,
              ),
            ),
            if (_isLoadingJobs) ...[
              const SizedBox(width: 8),
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: selectedProjectId == null
                  ? Colors.grey.shade300
                  : borderColor,
            ),
            borderRadius: BorderRadius.circular(16),
            color: selectedProjectId == null
                ? Colors.grey.shade50
                : Colors.white,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Icon(
                  Icons.assignment_rounded,
                  color: selectedProjectId == null
                      ? textSecondary
                      : primaryDark,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _isLoadingJobs
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: primaryDark,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Loading jobs...',
                                style: GoogleFonts.inter(
                                  color: textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        )
                      : DropdownButton<String>(
                          value: validSONO,
                          isExpanded: true,
                          underline: const SizedBox(),
                          style: GoogleFonts.inter(
                            color: textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          dropdownColor: Colors.white,
                          icon: Icon(
                            Icons.arrow_drop_down_rounded,
                            color: selectedProjectId == null
                                ? textSecondary
                                : accentGold,
                            size: 24,
                          ),
                          hint: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              selectedProjectId == null
                                  ? 'Select a project first'
                                  : _jobs.isEmpty
                                  ? 'No jobs available'
                                  : 'Select SONO',
                              style: GoogleFonts.inter(
                                color: selectedProjectId == null
                                    ? textSecondary
                                    : (_jobs.isEmpty
                                          ? dangerColor
                                          : textSecondary),
                                fontSize: 13,
                              ),
                            ),
                          ),
                          items: [
                            if (selectedProjectId != null && _jobs.isNotEmpty)
                              const DropdownMenuItem<String>(
                                value: null,
                                child: Text('Select SONO'),
                              ),
                            ..._jobs.map((job) {
                              final jobMap = job as Map<String, dynamic>;
                              final sono = jobMap['sono']?.toString() ?? '';
                              final jobName =
                                  jobMap['jobname']?.toString() ?? sono;
                              return DropdownMenuItem<String>(
                                value: sono,
                                child: Container(
                                  constraints: BoxConstraints(
                                    maxWidth: isMobile ? 200 : 300,
                                  ),
                                  child: Text(
                                    jobName,
                                    style: GoogleFonts.inter(
                                      color: textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              );
                            }).toList(),
                          ],
                          onChanged: selectedProjectId == null || _jobs.isEmpty
                              ? null
                              : (value) {
                                  setState(() {
                                    selectedSONO = value;
                                    final selectedJob = _jobs.firstWhere((job) {
                                      final jobMap =
                                          job as Map<String, dynamic>;
                                      return jobMap['sono']?.toString() ==
                                          value;
                                    }, orElse: () => {});
                                    if (selectedJob is Map<String, dynamic>) {
                                      selectedJobName = selectedJob['jobname']
                                          ?.toString();
                                    }
                                    _sonoController.text = value ?? '';
                                  });
                                },
                        ),
                ),
              ],
            ),
          ),
        ),
        if (selectedSONO != null && selectedJobName != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: successColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: successColor, size: 16),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      selectedJobName!,
                      style: GoogleFonts.inter(
                        color: successColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildWorkedAsDropdown(bool isMobile) {
    // Ensure selectedWorkedAsDesignationId exists in the items list
    String? validDesignationId = selectedWorkedAsDesignationId;
    if (validDesignationId != null && _designations.isNotEmpty) {
      bool exists = _designations.any((designation) {
        final designationMap = designation as Map<String, dynamic>;
        return designationMap['DESIGNATION_ID']?.toString() ==
            validDesignationId;
      });
      if (!exists) {
        validDesignationId = null;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => selectedWorkedAsDesignationId = null);
        });
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Worked As',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: validDesignationId,
              hint: Text(
                _designations.isEmpty
                    ? 'Loading designations...'
                    : 'Select Designation',
                style: GoogleFonts.inter(color: textSecondary),
              ),
              isExpanded: true,
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('Select Designation'),
                ),
                ..._designations.map((designation) {
                  final designationMap = designation as Map<String, dynamic>;
                  return DropdownMenuItem<String>(
                    value: designationMap['DESIGNATION_ID'].toString(),
                    child: Text(
                      designationMap['NAME']?.toString() ?? 'Unknown',
                      style: GoogleFonts.inter(color: textPrimary),
                    ),
                  );
                }).toList(),
              ],
              onChanged: (value) =>
                  setState(() => selectedWorkedAsDesignationId = value),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRemarkField(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Remark',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),
          child: TextFormField(
            controller: _remarkController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Enter remark (optional)',
              hintStyle: GoogleFonts.inter(color: textSecondary, fontSize: 13),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
              prefixIcon: Padding(
                padding: const EdgeInsets.all(12),
                child: Icon(Icons.comment, color: primaryDark, size: 20),
              ),
            ),
            style: GoogleFonts.inter(color: textPrimary, fontSize: 14),
          ),
        ),
      ],
    );
  }
}
