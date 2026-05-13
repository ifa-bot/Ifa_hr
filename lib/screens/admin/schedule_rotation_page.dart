// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

final Color primaryDark = const Color(0xFF251973);
final Color secondaryDark = const Color(0xFF241C59);
final Color accentGold = const Color(0xFFBFA584);
final Color neutralBlack = const Color(0xFF0D0D0D);

final Color backgroundColor = Colors.white;
final Color surfaceColor = const Color(0xFFF5F4FA);
final Color lightSurface = const Color(0xFFFAF9FF);
final Color borderColor = const Color(0xFFE8E6F0);
final Color textSecondary = const Color(0xFF5D5B7A);

LinearGradient getPrimaryGradient() {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark.withOpacity(0.95), secondaryDark.withOpacity(0.9)],
  );
}

LinearGradient getSecondaryGradient() {
  return LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [secondaryDark.withOpacity(0.9), accentGold.withOpacity(0.8)],
  );
}

LinearGradient getCardGradient() {
  return LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backgroundColor, lightSurface.withOpacity(0.3)],
  );
}

LinearGradient getButtonGradient() {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, secondaryDark],
  );
}

LinearGradient getGoldGradient() {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentGold, const Color(0xFFD4BFA0)],
  );
}

BoxDecoration elevatedCardDecoration() {
  return BoxDecoration(
    gradient: getCardGradient(),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: borderColor.withOpacity(0.5)),
    boxShadow: [
      BoxShadow(
        color: neutralBlack.withOpacity(0.1),
        blurRadius: 25,
        offset: const Offset(0, 8),
      ),
      BoxShadow(
        color: lightSurface.withOpacity(0.2),
        blurRadius: 15,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

BoxDecoration gradientCardDecoration() {
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [primaryDark.withOpacity(0.1), lightSurface.withOpacity(0.2)],
    ),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: primaryDark.withOpacity(0.2)),
  );
}

BoxDecoration primaryButtonDecoration() {
  return BoxDecoration(
    gradient: getButtonGradient(),
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: primaryDark.withOpacity(0.4),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

BoxDecoration outlineButtonDecoration() {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: primaryDark.withOpacity(0.5)),
    color: Colors.transparent,
  );
}

BoxDecoration goldButtonDecoration() {
  return BoxDecoration(
    gradient: getGoldGradient(),
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: accentGold.withOpacity(0.3),
        blurRadius: 8,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

TextStyle headingStyle(BuildContext context, {double size = 24}) {
  return GoogleFonts.poppins(
    color: neutralBlack,
    fontSize: scaleFont(context, size),
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );
}

TextStyle subheadingStyle(BuildContext context, {double size = 16}) {
  return GoogleFonts.poppins(
    color: neutralBlack.withOpacity(0.8),
    fontSize: scaleFont(context, size),
    fontWeight: FontWeight.w600,
  );
}

TextStyle bodyStyle(BuildContext context, {double size = 12, Color? color}) {
  return GoogleFonts.inter(
    color: color ?? neutralBlack.withOpacity(0.7),
    fontSize: scaleFont(context, size),
    fontWeight: FontWeight.w400,
  );
}

TextStyle buttonStyle(
  BuildContext context, {
  double size = 11.5,
  Color? color,
}) {
  return GoogleFonts.poppins(
    color: color ?? Colors.white,
    fontSize: scaleFont(context, size),
    fontWeight: FontWeight.w600,
  );
}

TextStyle goldTextStyle(BuildContext context, {double size = 11.5}) {
  return GoogleFonts.poppins(
    color: accentGold,
    fontSize: scaleFont(context, size),
    fontWeight: FontWeight.w600,
  );
}

final dio = Dio(
  BaseOptions(
    baseUrl: "https://ifayacapi.theworkpc.com/api",
    connectTimeout: const Duration(seconds: 60),
    receiveTimeout: const Duration(seconds: 90),
    sendTimeout: const Duration(seconds: 60),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    validateStatus: (status) => status! < 500,
  ),
);

double scaleFont(BuildContext context, double baseSize) {
  final screenWidth = MediaQuery.of(context).size.width;
  final scale = (screenWidth / 375.0).clamp(0.75, 1.25);
  return (baseSize * scale).clamp(8.0, 28.0);
}

BoxDecoration backgroundDecoration() {
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [backgroundColor, lightSurface.withOpacity(0.1)],
    ),
  );
}

class GradientHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const GradientHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: getPrimaryGradient(),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: scaleFont(context, 24),
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: scaleFont(context, 14),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GradientCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final bool withGoldBorder;

  const GradientCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.withGoldBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.symmetric(vertical: 8),
      decoration: elevatedCardDecoration().copyWith(
        border: withGoldBorder
            ? Border.all(color: accentGold.withOpacity(0.3), width: 1.5)
            : null,
      ),
      padding: padding ?? const EdgeInsets.all(20),
      child: child,
    );
  }
}

class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isFullWidth;
  final bool goldVariant;

  const GradientButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.isFullWidth = true,
    this.goldVariant = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = Container(
      decoration:
          (goldVariant ? goldButtonDecoration() : primaryButtonDecoration())
              .copyWith(
                gradient: onPressed != null
                    ? (goldVariant ? getGoldGradient() : getButtonGradient())
                    : LinearGradient(
                        colors: [
                          primaryDark.withOpacity(0.5),
                          secondaryDark.withOpacity(0.5),
                        ],
                      ),
              ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    color: goldVariant ? neutralBlack : Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                ],
                Text(
                  text,
                  style:
                      (goldVariant
                              ? goldTextStyle(context)
                              : buttonStyle(context))
                          .copyWith(
                            color: onPressed != null
                                ? (goldVariant ? neutralBlack : Colors.white)
                                : (goldVariant ? neutralBlack : Colors.white)
                                      .withOpacity(0.7),
                          ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return isFullWidth
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }
}

class OutlineButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool goldOutline;

  const OutlineButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.goldOutline = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: outlineButtonDecoration().copyWith(
        border: Border.all(
          color: onPressed != null
              ? (goldOutline ? accentGold : primaryDark).withOpacity(0.5)
              : (goldOutline ? accentGold : primaryDark).withOpacity(0.2),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    color: onPressed != null
                        ? (goldOutline ? accentGold : primaryDark)
                        : (goldOutline ? accentGold : primaryDark).withOpacity(
                            0.3,
                          ),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                ],
                Text(
                  text,
                  style:
                      bodyStyle(
                        context,
                        size: 14,
                        color: goldOutline ? accentGold : primaryDark,
                      ).copyWith(
                        fontWeight: FontWeight.w600,
                        color: onPressed != null
                            ? (goldOutline ? accentGold : primaryDark)
                            : (goldOutline ? accentGold : primaryDark)
                                  .withOpacity(0.3),
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GradientDropdown<T> extends StatelessWidget {
  final String label;
  final String? hint;
  final T? value;
  final List<DropdownMenuItem<T>>? items;
  final void Function(T?)? onChanged;
  final bool isLoading;
  final IconData? icon;
  final bool enabled;
  final bool goldVariant;

  const GradientDropdown({
    super.key,
    required this.label,
    this.hint,
    this.value,
    this.items,
    this.onChanged,
    this.isLoading = false,
    this.icon,
    this.enabled = true,
    this.goldVariant = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: subheadingStyle(
              context,
              size: 14,
            ).copyWith(color: neutralBlack.withOpacity(enabled ? 0.8 : 0.4)),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [backgroundColor, lightSurface.withOpacity(0.1)],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: enabled
                  ? (goldVariant ? accentGold : primaryDark).withOpacity(0.3)
                  : (goldVariant ? accentGold : primaryDark).withOpacity(0.1),
            ),
            boxShadow: [
              BoxShadow(
                color: neutralBlack.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    color: enabled
                        ? (goldVariant ? accentGold : primaryDark)
                        : (goldVariant ? accentGold : primaryDark).withOpacity(
                            0.3,
                          ),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<T>(
                      value: value,
                      isExpanded: true,
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: enabled
                            ? (goldVariant ? accentGold : primaryDark)
                            : (goldVariant ? accentGold : primaryDark)
                                  .withOpacity(0.3),
                        size: 24,
                      ),
                      style: bodyStyle(context, size: 14, color: neutralBlack)
                          .copyWith(
                            color: enabled
                                ? neutralBlack
                                : neutralBlack.withOpacity(0.4),
                          ),
                      dropdownColor: backgroundColor,
                      menuMaxHeight: 300,
                      hint: hint != null
                          ? Text(
                              hint!,
                              style: bodyStyle(
                                context,
                              ).copyWith(color: neutralBlack.withOpacity(0.4)),
                            )
                          : null,
                      items: isLoading
                          ? [
                              DropdownMenuItem(
                                value: null,
                                child: Text(
                                  "Loading...",
                                  style: bodyStyle(context).copyWith(
                                    color: neutralBlack.withOpacity(0.4),
                                  ),
                                ),
                              ),
                            ]
                          : items,
                      onChanged: enabled ? onChanged : null,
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
}

class PDFGenerator {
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

  static Future<File> generateRotationReport(
    Map<String, dynamic> employee,
    List<Map<String, dynamic>> rotationData,
    Map<String, String> shiftNames,
    Map<String, String> premisesNames,
    int month,
    int year,
  ) async {
    final pdf = pw.Document();

    final empName =
        employee['empname'] ?? employee['EMPNAME'] ?? 'Unknown Employee';
    final empNo = employee['empno'] ?? employee['EMPNO'] ?? 'N/A';
    final empId =
        employee['empid'] ?? employee['EMPID'] ?? employee['empcd'] ?? 'N/A';

    final monthName = _getMonthName(month);

    final font = await PdfGoogleFonts.nunitoRegular();
    final boldFont = await PdfGoogleFonts.nunitoBold();

    final logoImage = await _getLogoImage();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        header: (context) => pw.Column(
          children: [
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (logoImage != null)
                  pw.Container(
                    width: 80,
                    height: 80,
                    child: pw.Image(logoImage),
                  )
                else
                  pw.Container(
                    width: 80,
                    height: 80,
                    color: PdfColors.grey300,
                    child: pw.Center(
                      child: pw.Text('Logo', style: pw.TextStyle(fontSize: 10)),
                    ),
                  ),
                pw.SizedBox(width: 20),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Shaikh Isa Avenue',
                        style: pw.TextStyle(font: boldFont, fontSize: 11),
                        textAlign: pw.TextAlign.right,
                      ),
                      pw.Text(
                        'Building 260, Road 330, Block 309, Manama',
                        style: pw.TextStyle(font: font, fontSize: 10),
                        textAlign: pw.TextAlign.right,
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Reception: +973 17253177',
                        style: pw.TextStyle(font: font, fontSize: 9),
                        textAlign: pw.TextAlign.right,
                      ),
                      pw.Text(
                        'Customer Service: +973 80001044 | +973 17254123',
                        style: pw.TextStyle(font: font, fontSize: 9),
                        textAlign: pw.TextAlign.right,
                      ),
                      pw.Text(
                        'yatmain@yateemac.net',
                        style: pw.TextStyle(
                          font: font,
                          fontSize: 9,
                          color: PdfColors.blue700,
                        ),
                        textAlign: pw.TextAlign.right,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Divider(),
            pw.SizedBox(height: 20),

            pw.Center(
              child: pw.Column(
                children: [
                  pw.Text(
                    'Employee Rotation Report',
                    style: pw.TextStyle(font: boldFont, fontSize: 24),
                  ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    '$monthName $year',
                    style: pw.TextStyle(font: font, fontSize: 16),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
          ],
        ),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 20),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Generated on: ${DateFormat('dd MMM yyyy HH:mm').format(DateTime.now())}',
                style: pw.TextStyle(
                  font: font,
                  fontSize: 8,
                  color: PdfColors.grey600,
                ),
              ),
              pw.Text(
                'Page ${context.pageNumber} of ${context.pagesCount}',
                style: pw.TextStyle(font: font, fontSize: 10),
              ),
            ],
          ),
        ),
        build: (context) => [
          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 20),
            padding: const pw.EdgeInsets.all(15),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Row(
              children: [
                pw.Container(
                  width: 60,
                  height: 60,
                  decoration: pw.BoxDecoration(
                    color: PdfColors.blue700,
                    shape: pw.BoxShape.circle,
                  ),
                  child: pw.Center(
                    child: pw.Text(
                      empName.isNotEmpty ? empName[0].toUpperCase() : '?',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 24,
                        font: boldFont,
                      ),
                    ),
                  ),
                ),
                pw.SizedBox(width: 16),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        empName,
                        style: pw.TextStyle(font: boldFont, fontSize: 18),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'ID: $empId | Emp No: $empNo',
                        style: pw.TextStyle(font: font, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 20),
            child: pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(10),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.blue50,
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(8),
                      ),
                    ),
                    child: pw.Column(
                      children: [
                        pw.Text(
                          'Total Days',
                          style: pw.TextStyle(font: font, fontSize: 12),
                        ),
                        pw.Text(
                          '${rotationData.length}',
                          style: pw.TextStyle(font: boldFont, fontSize: 20),
                        ),
                      ],
                    ),
                  ),
                ),
                pw.SizedBox(width: 10),
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(10),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.green50,
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(8),
                      ),
                    ),
                    child: pw.Column(
                      children: [
                        pw.Text(
                          'Unique Shifts',
                          style: pw.TextStyle(font: font, fontSize: 12),
                        ),
                        pw.Text(
                          '${rotationData.map((e) => e['SHIFT_ID']).toSet().length}',
                          style: pw.TextStyle(font: boldFont, fontSize: 20),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 20),
            child: pw.TableHelper.fromTextArray(
              headers: [
                'Date',
                'Premises',
                'Shift',
                'Worked As',
                'SONO',
                'Job Name',
              ],
              data: rotationData.map((record) {
                final date = record['PUNCHDATE']?.toString() ?? '';
                String formattedDate = date;
                try {
                  if (date.contains('T')) {
                    final dateTime = DateTime.parse(date);
                    formattedDate = DateFormat('dd MMM yyyy').format(dateTime);
                  }
                } catch (e) {}

                final shiftId = record['SHIFT_ID']?.toString() ?? '';
                final premisesId = record['PREMISESID']?.toString() ?? '';
                final jobName = record['JOBNAME']?.toString() ?? '';
                final workedAs = record['WORKEDAS']?.toString() ?? '';
                final sono = record['SONO']?.toString() ?? '';

                return [
                  formattedDate,
                  premisesNames[premisesId] ?? premisesId,
                  shiftNames[shiftId] ?? 'Shift $shiftId',
                  workedAs.isEmpty ? '-' : workedAs,
                  sono.isEmpty ? '-' : sono,
                  jobName.isEmpty ? '-' : jobName,
                ];
              }).toList(),
              border: pw.TableBorder.all(color: PdfColors.grey300),
              headerStyle: pw.TextStyle(font: boldFont, fontSize: 9),
              cellStyle: pw.TextStyle(font: font, fontSize: 8),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.blue100,
              ),
              cellHeight: 25,
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerLeft,
                3: pw.Alignment.centerLeft,
                4: pw.Alignment.centerLeft,
                5: pw.Alignment.centerLeft,
              },
            ),
          ),
        ],
      ),
    );

    final directory = await getTemporaryDirectory();
    final fileName = 'Rotation_Report_${_getMonthName(month)}_$year.pdf';
    final filePath = '${directory.path}/$fileName';
    final file = File(filePath);

    await file.writeAsBytes(await pdf.save());

    return file;
  }

  static Future<pw.ImageProvider?> _getLogoImage() async {
    try {
      final byteData = await rootBundle.load('assets/CompLogo.png');
      final buffer = byteData.buffer.asUint8List();
      return pw.MemoryImage(buffer);
    } catch (e) {
      print('Error loading logo: $e');
      return null;
    }
  }
}

class ApiService {
  static Dio get _dio => dio;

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
            final employee = records[0] as Map<String, dynamic>;
            print('✅ Employee found via empno: ${employee['empname']}');
            print('📋 Employee ID (empid): ${employee['empid']}');
            return employee;
          }
        }

        if (data['recordset'] != null &&
            data['recordset'] is List &&
            data['recordset'].isNotEmpty) {
          final records = data['recordset'] as List;
          if (records.isNotEmpty) {
            final employee = records[0] as Map<String, dynamic>;
            print(
              '✅ Employee found via empno (recordset): ${employee['empname']}',
            );
            print('📋 Employee ID (empid): ${employee['empid']}');
            return employee;
          }
        }
      }
    } on DioException catch (e) {
      print('❌ Error searching employee by empno: $e');
      if (e.response != null) {
        print('Response data: ${e.response?.data}');
      }
    } catch (e) {
      print('❌ Unexpected error: $e');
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
            final employee = records[0] as Map<String, dynamic>;
            print('✅ Employee found via code: ${employee['empname']}');
            print('📋 Employee ID (empid): ${employee['empid']}');
            return employee;
          }
        }

        if (data['recordset'] != null &&
            data['recordset'] is List &&
            data['recordset'].isNotEmpty) {
          final records = data['recordset'] as List;
          if (records.isNotEmpty) {
            final employee = records[0] as Map<String, dynamic>;
            print(
              '✅ Employee found via code (recordset): ${employee['empname']}',
            );
            print('📋 Employee ID (empid): ${employee['empid']}');
            return employee;
          }
        }
      }
    } on DioException catch (e) {
      print('❌ Error searching employee by code: $e');
      if (e.response != null) {
        print('Response data: ${e.response?.data}');
      }
    } catch (e) {
      print('❌ Unexpected error: $e');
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
      final response = await _dio.get(
        '/reports/empRotationReport/$empid/$year/$month',
      );

      if (response.statusCode == 200) {
        if (response.data is String) {
          if (response.data.toString().contains('Oops') ||
              response.data.toString().contains('Required data not found')) {
            print('ℹ️ No rotation data found for this employee/period');
            return [];
          }
        }

        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;

          if (data['recordset'] != null && data['recordset'] is List) {
            final records = data['recordset'] as List;
            print('✅ Found ${records.length} rotation records');
            return records.cast<Map<String, dynamic>>();
          }

          if (data['recordsets'] != null &&
              data['recordsets'] is List &&
              data['recordsets'].isNotEmpty) {
            final records = data['recordsets'][0] as List;
            print('✅ Found ${records.length} rotation records');
            return records.cast<Map<String, dynamic>>();
          }
        } else if (response.data is List) {
          print(
            '✅ Found ${response.data.length} rotation records (direct array)',
          );
          return (response.data as List).cast<Map<String, dynamic>>();
        }

        print('⚠️ Unexpected response format: ${response.data.runtimeType}');
        return [];
      } else {
        print('❌ Error response: ${response.statusCode}');
        return [];
      }
    } on DioException catch (e) {
      print('❌ DioError fetching employee rotation: $e');
      if (e.response != null) {
        print('Response data: ${e.response?.data}');
        print('Response status: ${e.response?.statusCode}');
      }
      return [];
    } catch (e) {
      print('❌ Error fetching employee rotation: $e');
      return [];
    }
  }

  static String? convertImageBufferToBase64(dynamic imageData) {
    if (imageData == null) return null;
    try {
      if (imageData is Map && imageData['data'] is List) {
        final buffer = imageData['data'] as List;
        final bytes = Uint8List.fromList(buffer.cast<int>());
        return base64Encode(bytes);
      }
    } catch (e) {
      print('Error converting image: $e');
    }
    return null;
  }

  static Future<String> getShiftName(String shiftId) async {
    try {
      final response = await _dio.get('/emp/shift/Master');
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
      final response = await _dio.get('/emp/premises');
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
}

class EmployeeRotationResultScreen extends StatefulWidget {
  final Map<String, dynamic> employee;
  final int month;
  final int year;
  final Uint8List? employeeImage; // Add this parameter

  const EmployeeRotationResultScreen({
    super.key,
    required this.employee,
    required this.month,
    required this.year,
    this.employeeImage, // Make it optional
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
  Map<String, String> shiftNames = {};
  Map<String, String> premisesNames = {};

  CancelToken? _cancelToken;

  // Add color constants (you can move these to a separate file)
  final Color primaryDark = const Color(0xFF251973);
  final Color secondaryDark = const Color(0xFF241C59);
  final Color accentGold = const Color(0xFFBFA584);
  final Color backgroundColor = Colors.white;
  final Color lightSurface = const Color(0xFFFAF9FF);
  final Color borderColor = const Color(0xFFE8E6F0);
  final Color neutralBlack = const Color(0xFF0D0D0D);

  @override
  void initState() {
    super.initState();
    _loadRotationData();
  }

  @override
  void dispose() {
    _cancelToken?.cancel('Widget disposed');
    super.dispose();
  }

  // Add this method to build the image widget
  Widget _buildEmployeeImage(double size, {bool isCircle = true}) {
    if (widget.employeeImage != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: isCircle ? null : BorderRadius.circular(12),
          border: Border.all(color: accentGold, width: 2),
          boxShadow: [
            BoxShadow(
              color: primaryDark.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: isCircle
              ? BorderRadius.circular(size / 2)
              : BorderRadius.circular(12),
          child: Image.memory(
            widget.employeeImage!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              print('❌ Image memory error: $error');
              return _buildFallbackImage(size, isCircle);
            },
          ),
        ),
      );
    }
    return _buildFallbackImage(size, isCircle);
  }

  Widget _buildFallbackImage(double size, bool isCircle) {
    final empName =
        widget.employee['empname']?.toString() ??
        widget.employee['EMPNAME']?.toString() ??
        '?';

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryDark, secondaryDark],
        ),
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(12),
        border: Border.all(color: accentGold, width: 2),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          empName.isNotEmpty ? empName[0].toUpperCase() : '?',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: size * 0.4,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Future<void> _loadRotationData() async {
    setState(() => isLoading = true);

    String empId = '';

    if (widget.employee.containsKey('empid')) {
      empId = widget.employee['empid'].toString();
    } else if (widget.employee.containsKey('EMPID')) {
      empId = widget.employee['EMPID'].toString();
    } else if (widget.employee.containsKey('empcd')) {
      empId = widget.employee['empcd'].toString();
    } else if (widget.employee.containsKey('empno')) {
      empId = widget.employee['empno'].toString();
    }

    if (empId.isEmpty) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not determine employee ID',
              style: GoogleFonts.inter(),
            ),
            backgroundColor: accentGold,
          ),
        );
      }
      return;
    }

    try {
      final data = await ApiService.fetchEmployeeRotation(
        empId,
        widget.year,
        widget.month,
      );

      setState(() {
        rotationData = data;
      });

      if (data.isNotEmpty) {
        for (var record in data) {
          final shiftId = record['SHIFT_ID']?.toString();
          final premisesId = record['PREMISESID']?.toString();

          if (shiftId != null && !shiftNames.containsKey(shiftId)) {
            ApiService.getShiftName(shiftId).then((name) {
              if (mounted) {
                setState(() {
                  shiftNames[shiftId] = name;
                });
              }
            });
          }

          if (premisesId != null && !premisesNames.containsKey(premisesId)) {
            ApiService.getPremisesName(premisesId).then((name) {
              if (mounted) {
                setState(() {
                  premisesNames[premisesId] = name;
                });
              }
            });
          }
        }
      }
    } catch (e) {
      print('❌ Error loading rotation data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error loading rotation data',
              style: GoogleFonts.inter(),
            ),
            backgroundColor: accentGold,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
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

  Future<File?> _generatePdf() async {
    try {
      print('📄 Generating PDF locally using rotation data');

      if (rotationData.isEmpty) {
        throw Exception('No rotation data available to generate PDF');
      }

      final pdfFile = await PDFGenerator.generateRotationReport(
        widget.employee,
        rotationData,
        shiftNames,
        premisesNames,
        widget.month,
        widget.year,
      );

      print('✅ PDF generated locally at: ${pdfFile.path}');
      print('📁 File size: ${await pdfFile.length()} bytes');

      return pdfFile;
    } catch (e) {
      print('❌ Error generating PDF: $e');
      rethrow;
    }
  }

  Future<void> _viewReport() async {
    setState(() {
      isViewing = true;
    });

    try {
      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: primaryDark),
                const SizedBox(height: 16),
                Text(
                  'Generating PDF...',
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  'Please wait',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          );
        },
      );

      final pdfFile = await _generatePdf();

      if (mounted) {
        Navigator.pop(context);
      }

      if (pdfFile != null && mounted) {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PDFViewerScreen(
              filePath: pdfFile.path,
              employeeName: widget.employee['empname'] ?? 'Employee',
              month: _getMonthName(widget.month),
              year: widget.year,
            ),
          ),
        );

        if (result == 'error' && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error displaying PDF', style: GoogleFonts.inter()),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        try {
          Navigator.pop(context);
        } catch (_) {}

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString(), style: GoogleFonts.inter()),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isViewing = false;
        });
      }
    }
  }

  Future<void> _shareReport() async {
    setState(() {
      isSharing = true;
    });

    try {
      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: primaryDark),
                const SizedBox(height: 16),
                Text(
                  'Generating PDF...',
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  'This may take a moment',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          );
        },
      );

      final pdfFile = await _generatePdf();

      if (mounted) {
        Navigator.pop(context);
      }

      if (pdfFile != null && mounted) {
        final xFile = XFile(
          pdfFile.path,
          mimeType: 'application/pdf',
          name: pdfFile.path.split('/').last,
        );

        await Share.shareXFiles(
          [xFile],
          text:
              'Employee Rotation Report - ${widget.employee['empname'] ?? 'Employee'} for ${_getMonthName(widget.month)} ${widget.year}',
        );

        print('✅ Share dialog opened');
      }
    } catch (e) {
      if (mounted) {
        try {
          Navigator.pop(context);
        } catch (_) {}

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString(), style: GoogleFonts.inter()),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isSharing = false;
        });
      }
    }
  }

  // Add gradient methods (you can move these to a separate file)
  LinearGradient getPrimaryGradient() {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [primaryDark, secondaryDark],
    );
  }

  LinearGradient getSecondaryGradient() {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [secondaryDark, primaryDark],
    );
  }

  BoxDecoration backgroundDecoration() {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white, const Color(0xFFF8F7FF)],
      ),
    );
  }

  TextStyle subheadingStyle(BuildContext context, {double size = 16}) {
    return GoogleFonts.poppins(
      fontSize: size,
      fontWeight: FontWeight.w600,
      color: neutralBlack,
    );
  }

  TextStyle bodyStyle(BuildContext context, {double size = 14}) {
    return GoogleFonts.inter(
      fontSize: size,
      color: neutralBlack.withOpacity(0.7),
    );
  }

  @override
  Widget build(BuildContext context) {
    final empName =
        widget.employee['empname']?.toString() ??
        widget.employee['EMPNAME']?.toString() ??
        'Unknown Employee';
    final empNo =
        widget.employee['empno']?.toString() ??
        widget.employee['EMPNO']?.toString() ??
        'N/A';

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.rotate_left, size: 28, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              'Rotation Report',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: IconButton(
              onPressed: (rotationData.isEmpty || isSharing || isViewing)
                  ? null
                  : _shareReport,
              icon: isSharing
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.share, color: Colors.white),
              tooltip: 'Share Report',
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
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
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: getPrimaryGradient(),
            boxShadow: [
              BoxShadow(
                color: primaryDark.withOpacity(0.3),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
        ),
      ),
      body: Container(
        decoration: backgroundDecoration(),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // Employee Card with Image
              Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, lightSurface.withOpacity(0.5)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: primaryDark.withOpacity(0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: primaryDark.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          // Employee Image
                          _buildEmployeeImage(70, isCircle: true),
                          const SizedBox(width: 16),

                          // Employee Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  empName,
                                  style: subheadingStyle(context, size: 18),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'ID: $empNo',
                                  style: bodyStyle(context, size: 14).copyWith(
                                    color: primaryDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_getMonthName(widget.month)} ${widget.year}',
                                  style: bodyStyle(context, size: 13).copyWith(
                                    color: neutralBlack.withOpacity(0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed:
                                  (rotationData.isEmpty ||
                                      isViewing ||
                                      isSharing)
                                  ? null
                                  : _viewReport,
                              icon: Icon(
                                Icons.visibility,
                                size: 18,
                                color: isViewing ? Colors.grey : Colors.white,
                              ),
                              label: Text(
                                isViewing ? 'Loading...' : 'View Report',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryDark,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed:
                                  (rotationData.isEmpty ||
                                      isSharing ||
                                      isViewing)
                                  ? null
                                  : _shareReport,
                              icon: Icon(
                                Icons.share,
                                size: 18,
                                color: isSharing ? Colors.grey : Colors.white,
                              ),
                              label: Text(
                                isSharing ? 'Sharing...' : 'Share Report',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: secondaryDark,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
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

              // Rotation Data List
              Expanded(
                child: isLoading
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: primaryDark),
                            const SizedBox(height: 16),
                            Text(
                              'Loading rotation data...',
                              style: bodyStyle(context, size: 14),
                            ),
                          ],
                        ),
                      )
                    : rotationData.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 80,
                              color: borderColor,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No rotation data found',
                              style: subheadingStyle(context, size: 18),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No schedule available for ${_getMonthName(widget.month)} ${widget.year}',
                              style: bodyStyle(context, size: 14),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: rotationData.length,
                        itemBuilder: (context, index) {
                          final record = rotationData[index];
                          final date =
                              record['PUNCHDATE']?.toString() ?? 'Unknown Date';
                          final shiftId = record['SHIFT_ID']?.toString() ?? '';
                          final premisesId =
                              record['PREMISESID']?.toString() ?? '';
                          final jobName = record['JOBNAME']?.toString() ?? '';
                          final workedAs = record['WORKEDAS']?.toString() ?? '';
                          final sono = record['SONO']?.toString() ?? '';

                          final shiftName =
                              shiftNames[shiftId] ?? 'Shift $shiftId';
                          final premisesName =
                              premisesNames[premisesId] ?? premisesId;

                          String formattedDate = date;
                          try {
                            if (date.contains('T')) {
                              final dateTime = DateTime.parse(date);
                              formattedDate = DateFormat(
                                'dd MMM yyyy',
                              ).format(dateTime);
                            }
                          } catch (e) {
                            print('Error formatting date: $e');
                          }

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  backgroundColor,
                                  lightSurface.withOpacity(0.3),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: primaryDark.withOpacity(0.2),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          gradient: getPrimaryGradient(),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          formattedDate,
                                          style: GoogleFonts.poppins(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),

                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _buildInfoChip(
                                        Icons.location_on,
                                        premisesName,
                                        primaryDark,
                                      ),
                                      _buildInfoChip(
                                        Icons.schedule,
                                        shiftName,
                                        secondaryDark,
                                      ),
                                      if (workedAs.isNotEmpty)
                                        _buildInfoChip(
                                          Icons.work,
                                          workedAs,
                                          accentGold,
                                        ),

                                      if (sono.isNotEmpty)
                                        _buildInfoChip(
                                          Icons.receipt,
                                          'SO: $sono',
                                          const Color(0xFF9C27B0),
                                        ),
                                    ],
                                  ),

                                  if (jobName.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: primaryDark.withOpacity(0.05),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.business_center,
                                            size: 16,
                                            color: primaryDark,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              jobName,
                                              style:
                                                  bodyStyle(
                                                    context,
                                                    size: 12,
                                                  ).copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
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
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class PDFViewerScreen extends StatefulWidget {
  final String filePath;
  final String employeeName;
  final String month;
  final int year;

  const PDFViewerScreen({
    super.key,
    required this.filePath,
    required this.employeeName,
    required this.month,
    required this.year,
  });

  @override
  State<PDFViewerScreen> createState() => _PDFViewerScreenState();
}

class _PDFViewerScreenState extends State<PDFViewerScreen> {
  bool _isReady = false;
  int _totalPages = 0;
  int _currentPage = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _validateFile();
  }

  Future<void> _validateFile() async {
    final file = File(widget.filePath);
    if (!await file.exists()) {
      setState(() {
        _errorMessage = 'PDF file not found';
      });
      return;
    }

    final fileSize = await file.length();
    if (fileSize == 0) {
      setState(() {
        _errorMessage = 'PDF file is empty';
      });
      return;
    }

    print('✅ PDF file exists, size: $fileSize bytes');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.employeeName} - ${widget.month} ${widget.year}',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: primaryDark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_isReady)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Center(
                child: Text(
                  'Page ${_currentPage + 1} of $_totalPages',
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
                ),
              ),
            ),
        ],
      ),
      body: _errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    _errorMessage!,
                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.red),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, 'error'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryDark,
                    ),
                    child: Text(
                      'Go Back',
                      style: GoogleFonts.poppins(color: Colors.white),
                    ),
                  ),
                ],
              ),
            )
          : Stack(
              children: [
                PDFView(
                  filePath: widget.filePath,
                  enableSwipe: true,
                  swipeHorizontal: true,
                  autoSpacing: true,
                  pageFling: true,
                  onRender: (pages) {
                    setState(() {
                      _totalPages = pages!;
                      _isReady = true;
                    });
                    print('✅ PDF rendered with $_totalPages pages');
                  },
                  onError: (error) {
                    print('❌ PDF Error: $error');
                    setState(() {
                      _errorMessage = 'Error loading PDF: $error';
                    });
                  },
                  onPageError: (page, error) {
                    print('❌ Page $page error: $error');
                  },
                  onViewCreated: (PDFViewController controller) {
                    print('✅ PDF View Created');
                  },
                  onPageChanged: (int? page, int? total) {
                    setState(() {
                      _currentPage = page ?? 0;
                      _totalPages = total ?? 0;
                    });
                  },
                ),
                if (!_isReady)
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: primaryDark),
                        const SizedBox(height: 16),
                        Text(
                          'Loading PDF...',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class ScheduleRotation extends StatefulWidget {
  final String employeeId;

  const ScheduleRotation({super.key, required this.employeeId});

  @override
  State<ScheduleRotation> createState() => _ScheduleRotationState();
}

class _ScheduleRotationState extends State<ScheduleRotation> {
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;
  Map<String, dynamic>? searchedEmployee;
  bool isSearching = false;
  final TextEditingController _empSearchController = TextEditingController();

  // Image loading variables
  Uint8List? _employeeImage;
  bool _isLoadingImage = false;

  bool get isMobile => MediaQuery.of(context).size.width < 600;
  bool get isTablet =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1200;
  bool get isDesktop => MediaQuery.of(context).size.width >= 1200;

  @override
  void initState() {
    super.initState();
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

    if (!mounted) return;

    setState(() {
      _isLoadingImage = true;
      _employeeImage = null;
    });

    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 3),
          receiveTimeout: const Duration(seconds: 3),
        ),
      );

      final imageUrl =
          'https://ifayacapi.theworkpc.com/api/reports/searchEmployee/$empno';

      final response = await dio.get(imageUrl);

      if (!mounted) return;

      if (response.statusCode == 200) {
        if (response.data['recordsets'] != null &&
            response.data['recordsets'].isNotEmpty &&
            response.data['recordsets'][0].isNotEmpty) {
          final employeeData = response.data['recordsets'][0][0];

          if (employeeData['ImageStream'] != null) {
            final imageStream = employeeData['ImageStream'];

            if (imageStream['data'] != null && imageStream['data'] is List) {
              final List<int> imageData = List<int>.from(imageStream['data']);

              if (mounted) {
                setState(() {
                  _employeeImage = Uint8List.fromList(imageData);
                  _isLoadingImage = false;
                });
              }
              return;
            }
          }
        }

        if (mounted) {
          setState(() {
            _isLoadingImage = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoadingImage = false;
          });
        }
      }
    } on DioException {
      if (mounted) {
        setState(() {
          _isLoadingImage = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingImage = false;
        });
      }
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
      print('🔍 Searching for employee with code: $code');

      Map<String, dynamic>? employee;
      String? empno;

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
        setState(() {
          searchedEmployee = employee;
        });

        // Get empno from the employee data
        empno =
            employee['empno']?.toString() ??
            employee['EMPNO']?.toString() ??
            employee['Empno']?.toString();

        // Load the employee image using empno
        if (empno != null && empno.isNotEmpty) {
          _loadEmployeeImage(empno);
        }

        String empName =
            employee['empname']?.toString() ??
            employee['EMPNAME']?.toString() ??
            'Employee';

        _showSuccess('Employee $empName loaded successfully');

        print('📋 Employee details:');
        print('  Name: $empName');
        print('  Emp No: ${employee['empno']}');
        print('  Emp CD: ${employee['empcd']}');
        print('  Designation: ${employee['designation_name']}');
      } else {
        _showError('No employee found with code: $code');
      }
    } catch (e) {
      print('❌ Error searching employee: $e');
      _showError('Error searching employee: $e');
    } finally {
      setState(() {
        isSearching = false;
      });
    }
  }

  Widget _buildImageWidget(double size, {required bool isCircle}) {
    if (_isLoadingImage) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isCircle ? size / 2 : 15),
          border: Border.all(color: accentGold, width: 2),
        ),
        child: Center(
          child: SizedBox(
            width: size * 0.5,
            height: size * 0.5,
            child: CircularProgressIndicator(
              color: primaryDark,
              strokeWidth: 2,
            ),
          ),
        ),
      );
    }

    if (_employeeImage != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isCircle ? size / 2 : 15),
          border: Border.all(color: accentGold, width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isCircle ? size / 2 : 15),
          child: Image.memory(
            _employeeImage!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildFallbackText(size);
            },
          ),
        ),
      );
    }

    return _buildFallbackContainer(size, isCircle);
  }

  Widget _buildFallbackText(double size) {
    final empName =
        searchedEmployee?['empname']?.toString() ??
        searchedEmployee?['EMPNAME']?.toString() ??
        'E';
    return Center(
      child: Text(
        empName.isNotEmpty ? empName[0].toUpperCase() : 'E',
        style: GoogleFonts.poppins(
          color: primaryDark,
          fontSize: size * 0.4,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildFallbackContainer(double size, bool isCircle) {
    final empName =
        searchedEmployee?['empname']?.toString() ??
        searchedEmployee?['EMPNAME']?.toString() ??
        'E';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isCircle ? size / 2 : 15),
        border: Border.all(color: accentGold, width: 2),
      ),
      child: Center(
        child: Text(
          empName.isNotEmpty ? empName[0].toUpperCase() : 'E',
          style: GoogleFonts.poppins(
            color: primaryDark,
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
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: primaryDark.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryDark.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          _buildImageWidget(50, isCircle: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  empName,
                  style: GoogleFonts.poppins(
                    color: primaryDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Emp No: $empNo | Emp CD: $empCd',
                  style: GoogleFonts.inter(color: textSecondary, fontSize: 11),
                ),
                if (designation.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    designation,
                    style: GoogleFonts.inter(
                      color: textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
                if (division.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    division,
                    style: GoogleFonts.inter(
                      color: textSecondary,
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.close, color: primaryDark),
            onPressed: () {
              setState(() {
                searchedEmployee = null;
                _empSearchController.clear();
                _employeeImage = null;
                _isLoadingImage = false;
              });
            },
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
            Icon(Icons.search, color: primaryDark, size: 18),
            const SizedBox(width: 8),
            Text(
              'Search Employee',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: isMobile ? 14 : 16,
                color: neutralBlack,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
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
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                  style: GoogleFonts.inter(
                    color: neutralBlack,
                    fontSize: isMobile ? 14 : 16,
                  ),
                  onFieldSubmitted: (value) {
                    _searchEmployeeByCode(value);
                  },
                ),
              ),
              if (isSearching)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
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
                    gradient: LinearGradient(
                      colors: [primaryDark, secondaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.search, color: Colors.white),
                    onPressed: () {
                      _searchEmployeeByCode(_empSearchController.text);
                    },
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
            Icon(Icons.calendar_today, color: primaryDark, size: 18),
            const SizedBox(width: 8),
            Text(
              'Select Period',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: isMobile ? 14 : 16,
                color: neutralBlack,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.calendar_month, color: primaryDark, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: selectedMonth,
                      isExpanded: true,
                      icon: Icon(Icons.arrow_drop_down, color: accentGold),
                      style: GoogleFonts.inter(
                        color: neutralBlack,
                        fontSize: isMobile ? 14 : 16,
                        fontWeight: FontWeight.w600,
                      ),
                      items: List.generate(12, (i) {
                        return DropdownMenuItem(
                          value: i + 1,
                          child: Text(months[i]),
                        );
                      }),
                      onChanged: (value) {
                        setState(() => selectedMonth = value ?? selectedMonth);
                      },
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
                      icon: Icon(Icons.arrow_drop_down, color: accentGold),
                      style: GoogleFonts.inter(
                        color: neutralBlack,
                        fontSize: isMobile ? 14 : 16,
                        fontWeight: FontWeight.w600,
                      ),
                      items: List.generate(5, (i) {
                        final year = DateTime.now().year - 2 + i;
                        return DropdownMenuItem(
                          value: year,
                          child: Text(year.toString()),
                        );
                      }),
                      onChanged: (value) {
                        setState(() => selectedYear = value ?? selectedYear);
                      },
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
        content: Text(message, style: GoogleFonts.inter()),
        backgroundColor: accentGold,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter()),
        backgroundColor: primaryDark,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.rotate_left, size: 28, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              'Rotation Report',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: isMobile ? 17 : 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(5.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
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
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryDark, secondaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: primaryDark.withOpacity(0.3),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
        ),
      ),
      body: Container(
        decoration: backgroundDecoration(),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            child: Column(
              children: [
                _buildEmployeeSearchField(),

                const SizedBox(height: 20),

                _buildMonthYearSelection(),

                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primaryDark.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primaryDark.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: primaryDark, size: 24),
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

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _resetToDefault,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: primaryDark.withOpacity(0.5)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.refresh, color: primaryDark, size: 20),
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
                              ? LinearGradient(
                                  colors: [primaryDark, secondaryDark],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : LinearGradient(
                                  colors: [textSecondary, textSecondary],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            if (searchedEmployee != null)
                              BoxShadow(
                                color: primaryDark.withOpacity(0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: searchedEmployee != null
                              ? () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          EmployeeRotationResultScreen(
                                            employee: searchedEmployee!,
                                            month: selectedMonth,
                                            year: selectedYear,
                                            employeeImage: _employeeImage,
                                          ),
                                    ),
                                  );
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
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

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
