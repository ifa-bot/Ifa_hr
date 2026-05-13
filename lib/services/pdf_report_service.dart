import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';

class PdfReportService {
  static Future<void> generateWagesReport({
    required String employeeName,
    required String employeeCode,
    required String employeeNo,
    required String designation,
    required List<Map<String, dynamic>> wagesData,
    required String fromDate,
    required String toDate,
  }) async {
    final pdf = pw.Document();

    // Group data by year and month
    Map<String, List<Map<String, dynamic>>> groupedData = {};
    for (var item in wagesData) {
      String key = '${item['YEAR']}-${item['MONTH']}';
      if (!groupedData.containsKey(key)) {
        groupedData[key] = [];
      }
      groupedData[key]!.add(item);
    }

    // Sort keys in descending order
    var sortedKeys = groupedData.keys.toList()..sort((a, b) => b.compareTo(a));

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape, // Use landscape for more width
        margin: pw.EdgeInsets.all(15), // Reduced margins
        build: (context) => [
          _buildHeader(
            employeeName,
            employeeCode,
            employeeNo,
            designation,
            fromDate,
            toDate,
          ),
          pw.SizedBox(height: 15),
          ...sortedKeys.map(
            (key) => _buildMonthSection(key, groupedData[key]!),
          ),
          pw.SizedBox(height: 15),
          _buildFooter(),
        ],
      ),
    );

    // Save to file for Windows
    final bytes = await pdf.save();
    final downloadsPath = Platform.isWindows
        ? '${Platform.environment['USERPROFILE']}\\Downloads'
        : Directory.current.path;

    final fileName =
        'Wages_Report_${employeeCode}_${DateTime.now().toIso8601String().replaceAll(':', '-')}.pdf';
    final filePath = '$downloadsPath\\$fileName';

    final file = File(filePath);
    await file.writeAsBytes(bytes);

    // Open with default PDF viewer
    await Process.run('explorer', [filePath]);
  }

  static pw.Widget _buildHeader(
    String employeeName,
    String employeeCode,
    String employeeNo,
    String designation,
    String fromDate,
    String toDate,
  ) {
    return pw.Container(
      padding: pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.blueGrey50,
        borderRadius: pw.BorderRadius.circular(8),
      ),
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
                    'Wages Allocation Report',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blueGrey900,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Generated: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())}',
                    style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
                  ),
                ],
              ),
              pw.Container(
                padding: pw.EdgeInsets.all(6),
                decoration: pw.BoxDecoration(
                  color: PdfColors.blueGrey800,
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Text(
                  'YATEEM AC',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 10),
          pw.Divider(),
          pw.SizedBox(height: 8),
          pw.Row(
            children: [
              _buildInfoCard('Employee Name', employeeName),
              _buildInfoCard('Employee Code', employeeCode),
              _buildInfoCard('Employee No', employeeNo),
              _buildInfoCard('Designation', designation),
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Row(children: [_buildInfoCard('Period', '$fromDate to $toDate')]),
        ],
      ),
    );
  }

  static pw.Widget _buildInfoCard(String label, String value) {
    return pw.Expanded(
      child: pw.Container(
        margin: pw.EdgeInsets.all(3),
        padding: pw.EdgeInsets.all(6),
        decoration: pw.BoxDecoration(
          color: PdfColors.white,
          borderRadius: pw.BorderRadius.circular(5),
          border: pw.Border.all(color: PdfColors.grey300),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              label,
              style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
            ),
            pw.SizedBox(height: 3),
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blueGrey800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _buildMonthSection(
    String yearMonth,
    List<Map<String, dynamic>> monthData,
  ) {
    final parts = yearMonth.split('-');
    final year = parts[0];
    final month = parts[1];
    final monthName = _getMonthName(int.parse(month));

    double totalNOR = 0;
    double totalNOTT = 0;
    double totalHOTT = 0;
    double totalSOTT = 0;
    double totalNORAMT = 0;
    double totalNOTAMT = 0;
    double totalHOTAMT = 0;
    double totalSOTAMT = 0;

    for (var item in monthData) {
      totalNOR += (item['NOR'] ?? 0).toDouble();
      totalNOTT += (item['NOTT'] ?? 0).toDouble();
      totalHOTT += (item['HOTT'] ?? 0).toDouble();
      totalSOTT += (item['SOTT'] ?? 0).toDouble();
      totalNORAMT += (item['NORAMT'] ?? 0).toDouble();
      totalNOTAMT += (item['NOTAMT'] ?? 0).toDouble();
      totalHOTAMT += (item['HOTAMT'] ?? 0).toDouble();
      totalSOTAMT += (item['SOTAMT'] ?? 0).toDouble();
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          padding: pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(
            color: PdfColors.blueGrey700,
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                '$monthName $year',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
              ),
              pw.Text(
                'Total Hours: ${(totalNOR + totalNOTT + totalHOTT + totalSOTT).toStringAsFixed(1)}',
                style: pw.TextStyle(fontSize: 10, color: PdfColors.white),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 8),
        _buildDataTable(monthData),
        pw.SizedBox(height: 15),
      ],
    );
  }

  static pw.Widget _buildDataTable(List<Map<String, dynamic>> data) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      columnWidths: {
        0: const pw.FlexColumnWidth(0.7), // Day
        1: const pw.FlexColumnWidth(1.8), // Job No
        2: const pw.FlexColumnWidth(1.8), // SO No
        3: const pw.FlexColumnWidth(0.6), // NOR
        4: const pw.FlexColumnWidth(0.6), // NOTT
        5: const pw.FlexColumnWidth(0.6), // HOTT
        6: const pw.FlexColumnWidth(0.6), // SOTT
        7: const pw.FlexColumnWidth(0.9), // NOR Amt
        8: const pw.FlexColumnWidth(0.9), // NOTT Amt
        9: const pw.FlexColumnWidth(0.9), // HOTT Amt
        10: const pw.FlexColumnWidth(0.9), // SOTT Amt
        11: const pw.FlexColumnWidth(0.7), // Total Hrs
      },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.blueGrey100),
          children: [
            _buildHeaderCell('Day', fontSize: 7),
            _buildHeaderCell('Job No', fontSize: 7),
            _buildHeaderCell('SO No', fontSize: 7),
            _buildHeaderCell('NOR', fontSize: 7),
            _buildHeaderCell('NOTT', fontSize: 7),
            _buildHeaderCell('HOTT', fontSize: 7),
            _buildHeaderCell('SOTT', fontSize: 7),
            _buildHeaderCell('NOR Amt', fontSize: 7),
            _buildHeaderCell('NOTT Amt', fontSize: 7),
            _buildHeaderCell('HOTT Amt', fontSize: 7),
            _buildHeaderCell('SOTT Amt', fontSize: 7),
            _buildHeaderCell('Total', fontSize: 7),
          ],
        ),
        ...data.map(
          (item) => pw.TableRow(
            children: [
              _buildDataCell(item['day']?.toString() ?? '', fontSize: 6.5),
              _buildDataCell(
                _truncateText(item['JOB_NO']?.toString() ?? '', 25),
                fontSize: 6.5,
              ),
              _buildDataCell(
                _truncateText(item['SO_NO']?.toString() ?? '', 25),
                fontSize: 6.5,
              ),
              _buildDataCell(
                _formatNumber(item['NOR']),
                fontSize: 6.5,
                align: pw.TextAlign.right,
              ),
              _buildDataCell(
                _formatNumber(item['NOTT']),
                fontSize: 6.5,
                align: pw.TextAlign.right,
              ),
              _buildDataCell(
                _formatNumber(item['HOTT']),
                fontSize: 6.5,
                align: pw.TextAlign.right,
              ),
              _buildDataCell(
                _formatNumber(item['SOTT']),
                fontSize: 6.5,
                align: pw.TextAlign.right,
              ),
              _buildDataCell(
                _formatAmount(item['NORAMT']),
                fontSize: 6.5,
                align: pw.TextAlign.right,
              ),
              _buildDataCell(
                _formatAmount(item['NOTAMT']),
                fontSize: 6.5,
                align: pw.TextAlign.right,
              ),
              _buildDataCell(
                _formatAmount(item['HOTAMT']),
                fontSize: 6.5,
                align: pw.TextAlign.right,
              ),
              _buildDataCell(
                _formatAmount(item['SOTAMT']),
                fontSize: 6.5,
                align: pw.TextAlign.right,
              ),
              _buildDataCell(
                _formatNumber(item['TOTHOURS']),
                fontSize: 6.5,
                align: pw.TextAlign.right,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Container(
      padding: pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        color: PdfColors.blueGrey50,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            'This is a system-generated report. For any discrepancies, please contact HR department.',
            style: pw.TextStyle(fontSize: 7, color: PdfColors.grey600),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'YATEEM AIR CONDITIONING WLL',
            style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  static String _truncateText(String text, int maxLength) {
    if (text.isEmpty) return '';
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength - 3)}...';
  }

  static String _formatNumber(dynamic value) {
    if (value == null) return '0';
    double num = value.toDouble();
    if (num == num.roundToDouble()) {
      return num.toInt().toString();
    }
    return num.toStringAsFixed(1);
  }

  static String _formatAmount(dynamic value) {
    if (value == null) return '0.00';
    double num = value.toDouble();
    return num.toStringAsFixed(2);
  }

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

  static pw.Widget _buildHeaderCell(String text, {double fontSize = 8}) {
    return pw.Container(
      padding: pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: fontSize, fontWeight: pw.FontWeight.bold),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static pw.Widget _buildDataCell(
    String text, {
    pw.TextAlign align = pw.TextAlign.left,
    double fontSize = 7,
  }) {
    return pw.Container(
      padding: pw.EdgeInsets.all(4),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: fontSize),
        textAlign: align,
      ),
    );
  }
}
