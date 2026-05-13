import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class RotationReportService {
  static const PdfColor primaryColor = PdfColor.fromInt(0xFF1E2A5A);
  static const PdfColor accentColor = PdfColor.fromInt(0xFFD4AF37);
  static const PdfColor borderColor = PdfColor.fromInt(0xFFE2E8F0);
  static const PdfColor textColor = PdfColor.fromInt(0xFF1E293B);
  static const PdfColor textLightColor = PdfColor.fromInt(0xFF64748B);

  static Future<Uint8List> generateReport({
    required Map<String, dynamic> employee,
    required List<Map<String, dynamic>> rotationData,
    required int year,
    required int month,
  }) async {
    final pdf = pw.Document();

    // Get month name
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
    final monthName = months[month - 1];

    // Load fonts
    final regularFont = await _loadFont();
    final boldFont = await _loadBoldFont();

    // Sort data by date
    final sortedData = List<Map<String, dynamic>>.from(rotationData);
    sortedData.sort((a, b) {
      final dateA = _parseDate(a['PUNCHDATE']?.toString() ?? '');
      final dateB = _parseDate(b['PUNCHDATE']?.toString() ?? '');
      return dateA.compareTo(dateB);
    });

    // Add page
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          _buildHeader(monthName, year, boldFont, regularFont),
          pw.SizedBox(height: 20),
          _buildEmployeeInfo(employee, boldFont, regularFont),
          pw.SizedBox(height: 20),
          _buildRotationTable(sortedData, boldFont, regularFont),
          pw.SizedBox(height: 30),
          _buildFooter(boldFont, regularFont),
        ],
      ),
    );

    return await pdf.save();
  }

  static Future<pw.Font> _loadFont() async {
    try {
      return await pw.Font.ttf(
        await rootBundle.load('assets/fonts/Inter-Regular.ttf'),
      );
    } catch (e) {
      return pw.Font.helvetica();
    }
  }

  static Future<pw.Font> _loadBoldFont() async {
    try {
      return await pw.Font.ttf(
        await rootBundle.load('assets/fonts/Inter-Bold.ttf'),
      );
    } catch (e) {
      return pw.Font.helveticaBold();
    }
  }

  static DateTime _parseDate(String dateStr) {
    try {
      if (dateStr.contains('T')) {
        return DateTime.parse(dateStr);
      }
      return DateTime.parse(dateStr);
    } catch (e) {
      return DateTime(2000, 1, 1);
    }
  }

  static pw.Widget _buildHeader(
    String monthName,
    int year,
    pw.Font boldFont,
    pw.Font regularFont,
  ) {
    return pw.Container(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Yateem Air Conditioning Company WLL',
                    style: pw.TextStyle(
                      font: boldFont,
                      fontSize: 16,
                      color: primaryColor,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Employee Rotation Report',
                    style: pw.TextStyle(
                      font: boldFont,
                      fontSize: 14,
                      color: accentColor,
                    ),
                  ),
                ],
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: primaryColor, width: 1),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Text(
                  '$monthName $year',
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 12,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Divider(color: borderColor, thickness: 1),
        ],
      ),
    );
  }

  static pw.Widget _buildEmployeeInfo(
    Map<String, dynamic> employee,
    pw.Font boldFont,
    pw.Font regularFont,
  ) {
    final empName =
        employee['empname']?.toString() ??
        employee['EMPNAME']?.toString() ??
        'N/A';
    final empId =
        employee['empid']?.toString() ?? employee['EMPID']?.toString() ?? 'N/A';
    final division =
        employee['division_name']?.toString() ??
        employee['DIVISION_NAME']?.toString() ??
        'N/A';

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: borderColor),
        borderRadius: pw.BorderRadius.circular(8),
        color: PdfColor.fromInt(0xFFF8FAFC),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(
            flex: 2,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Employee Name',
                  style: pw.TextStyle(
                    font: regularFont,
                    fontSize: 8,
                    color: textLightColor,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  empName,
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 12,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Employee ID',
                  style: pw.TextStyle(
                    font: regularFont,
                    fontSize: 8,
                    color: textLightColor,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  empId,
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 12,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
          pw.Expanded(
            flex: 2,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Division',
                  style: pw.TextStyle(
                    font: regularFont,
                    fontSize: 8,
                    color: textLightColor,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  division,
                  style: pw.TextStyle(
                    font: regularFont,
                    fontSize: 10,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildRotationTable(
    List<Map<String, dynamic>> data,
    pw.Font boldFont,
    pw.Font regularFont,
  ) {
    if (data.isEmpty) {
      return pw.Center(
        child: pw.Text(
          'No rotation data available for the selected period',
          style: pw.TextStyle(
            font: regularFont,
            fontSize: 12,
            color: textLightColor,
          ),
        ),
      );
    }

    final headers = [
      'Date',
      'Premises',
      'Shift',
      'Worked As',
      'SONO',
      'Project ID',
      'Remarks',
    ];

    final rows = data.map((record) {
      // Format date
      String dateStr = '';
      try {
        final punchDate = record['PUNCHDATE']?.toString();
        if (punchDate != null && punchDate.isNotEmpty) {
          final date = DateTime.parse(punchDate);
          dateStr = DateFormat('dd MMM yyyy').format(date);
        }
      } catch (e) {
        dateStr = record['PUNCHDATE']?.toString() ?? '';
      }

      return [
        dateStr,
        record['PREMISESID']?.toString() ?? '-',
        record['SHIFT_ID']?.toString() ?? '-',
        record['WORKEDAS']?.toString() ?? '-',
        record['SONO']?.toString() ?? '-',
        record['PROJECTID']?.toString() ?? '-',
        record['REMARKS']?.toString() ?? '-',
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: rows,
      border: pw.TableBorder.all(color: borderColor, width: 0.5),
      headerStyle: pw.TextStyle(
        font: boldFont,
        fontSize: 9,
        color: PdfColors.white,
      ),
      headerDecoration: pw.BoxDecoration(color: primaryColor),
      cellStyle: pw.TextStyle(font: regularFont, fontSize: 8, color: textColor),
      cellHeight: 25,
      headerHeight: 30,
      cellAlignment: pw.Alignment.centerLeft,
      headerAlignment: pw.Alignment.centerLeft,
      columnWidths: {
        0: const pw.FixedColumnWidth(80), // Date
        1: const pw.FixedColumnWidth(60), // Premises
        2: const pw.FixedColumnWidth(50), // Shift
        3: const pw.FixedColumnWidth(80), // Worked As
        4: const pw.FixedColumnWidth(80), // SONO
        5: const pw.FixedColumnWidth(80), // Project ID
        6: const pw.FlexColumnWidth(2), // Remarks
      },
    );
  }

  static pw.Widget _buildFooter(pw.Font boldFont, pw.Font regularFont) {
    return pw.Column(
      children: [
        pw.Divider(color: borderColor, thickness: 0.5),
        pw.SizedBox(height: 8),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Generated by Yateem System',
              style: pw.TextStyle(
                font: regularFont,
                fontSize: 8,
                color: textLightColor,
              ),
            ),
            pw.Text(
              'Report Date: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
              style: pw.TextStyle(
                font: regularFont,
                fontSize: 8,
                color: textLightColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
