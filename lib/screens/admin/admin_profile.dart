import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminProfilePage extends StatefulWidget {
  final String employeeId;
  final Map<String, dynamic> employeeData;

  const AdminProfilePage({
    super.key,
    required this.employeeId,
    required this.employeeData,
  });

  @override
  State<AdminProfilePage> createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  final Color primaryDark = const Color(0xFF251973);
  final Color secondaryDark = const Color(0xFF241C59);
  final Color accentGold = const Color(0xFFBFA584);
  final Color neutralBlack = const Color(0xFF0D0D0D);

  final Color backgroundColor = Colors.white;
  final Color surfaceColor = const Color(0xFFF5F4FA);
  final Color lightSurface = const Color(0xFFFAF9FF);
  final Color borderColor = const Color(0xFFE8E6F0);
  final Color textSecondary = const Color(0xFF5D5B7A);

  late Future<Map<String, dynamic>> _profileDataFuture;
  late Future<List<dynamic>> _attendanceDataFuture;

  final TextEditingController _norController = TextEditingController();
  final TextEditingController _nottController = TextEditingController();
  final TextEditingController _hottController = TextEditingController();
  final TextEditingController _sottController = TextEditingController();
  final TextEditingController _jobNoController = TextEditingController();
  final TextEditingController _soNoController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  String? _selectedDate;
  List<Map<String, dynamic>> _attendanceRecords = [];
  late BuildContext _context;
  bool _showAttendanceForm = false;

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://157.175.251.210:5000',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  @override
  void initState() {
    super.initState();
    _profileDataFuture = _getEmployeeProfileData(widget.employeeId);
    _attendanceDataFuture = _getAttendanceData(widget.employeeId);
  }

  @override
  void dispose() {
    _norController.dispose();
    _nottController.dispose();
    _hottController.dispose();
    _sottController.dispose();
    _jobNoController.dispose();
    _soNoController.dispose();
    super.dispose();
  }

  Uint8List? _decodeBinaryImage(Map<String, dynamic>? imgData) {
    if (imgData == null || imgData['data'] == null) {
      return null;
    }

    try {
      final data = imgData['data'];
      if (data is List) {
        final intList = List<int>.from(
          data.map((e) => e is int ? e : int.parse(e.toString())),
        );
        return Uint8List.fromList(intList);
      } else if (data is String) {
        return base64.decode(data);
      }
    } catch (e) {
      print('Error decoding image: $e');
    }
    return null;
  }

  Future<Map<String, dynamic>> _getEmployeeProfileData(String empId) async {
    try {
      final response = await _dio.get('/api/reports/searchEmp/$empId');

      if (response.statusCode == 200) {
        final responseBody = response.data.toString().trim();
        if (responseBody.startsWith('Oops') || responseBody.isEmpty) {
          return {};
        }

        final data = response.data;
        final records = data['recordsets'][0];
        if (records != null && records.isNotEmpty) {
          return records[0];
        }
      }
      return {};
    } on DioException catch (e) {
      print('Error fetching employee profile: ${e.message}');
      return {};
    } catch (e) {
      print('Error fetching employee profile: $e');
      return {};
    }
  }

  Future<List<dynamic>> _getAttendanceData(String empId) async {
    try {
      final now = DateTime.now();
      final month = now.month;
      final year = now.year;

      final response = await _dio.get('/api/attendance/$empId/$month/$year');

      if (response.statusCode == 200) {
        final responseBody = response.data.toString().trim();
        if (responseBody.startsWith('Oops') || responseBody.isEmpty) {
          return [];
        }

        final data = response.data;
        final records = data['recordsets'][0] ?? [];

        final List<Map<String, dynamic>> typedRecords = [];
        for (var record in records) {
          if (record is Map<String, dynamic>) {
            typedRecords.add(record);
          }
        }
        _attendanceRecords = typedRecords;

        if (_attendanceRecords.isNotEmpty && _selectedDate == null) {
          _loadRecordData(_attendanceRecords.first);
        }

        return records;
      }
      return [];
    } on DioException catch (e) {
      print('Error fetching attendance data: ${e.message}');
      return [];
    } catch (e) {
      print('Error fetching attendance data: $e');
      return [];
    }
  }

  void _loadRecordData(Map<String, dynamic> record) {
    setState(() {
      _selectedDate = record['checkindate']?.toString() ?? '';
      _norController.text = record['nor']?.toString() ?? '0';
      _nottController.text = record['nott']?.toString() ?? '0';
      _hottController.text = record['hott']?.toString() ?? '0';
      _sottController.text = record['sott']?.toString() ?? '0';
      _jobNoController.text = record['job_no']?.toString() ?? '';
      _soNoController.text = record['sono']?.toString() ?? '';
    });
  }

  Future<void> _updateAttendance() async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) return;

    if (_selectedDate == null) {
      _showError('Please select a date first');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final requestData = {
        'empno': widget.employeeId,
        'date': _selectedDate,
        'nor': _norController.text,
        'nott': _nottController.text,
        'hott': _hottController.text,
        'sott': _sottController.text,
        'job_no': _jobNoController.text,
        'so_no': _soNoController.text,
      };

      final response = await _dio.post(
        '/api/updateAttendance',
        data: requestData,
      );

      if (response.statusCode == 200) {
        _showSuccess('Attendance updated successfully!');
        setState(() {
          _attendanceDataFuture = _getAttendanceData(widget.employeeId);
          _showAttendanceForm = false;
        });
      } else {
        _showError('Failed to update attendance: ${response.statusCode}');
      }
    } on DioException catch (e) {
      _showError('Error: ${e.message}');
    } catch (e) {
      _showError('Error: $e');
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(_context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter()),
        backgroundColor: accentGold,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(_context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter()),
        backgroundColor: primaryDark,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildProfileHeader(Map<String, dynamic> employeeData) {
    final empName = employeeData['empname']?.toString() ?? 'Admin User';
    final empNo = employeeData['empno']?.toString() ?? widget.employeeId;
    final designation =
        employeeData['designation_name']?.toString() ?? 'Administrator';
    final department =
        employeeData['department_name']?.toString() ?? 'Administration';

    Uint8List? imageBytes;
    if (employeeData['img'] != null) {
      imageBytes = _decodeBinaryImage(employeeData['img']);
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryDark, secondaryDark],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [primaryDark, accentGold]),
                  boxShadow: [
                    BoxShadow(
                      color: primaryDark.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(3),
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  padding: const EdgeInsets.all(2),
                  child: ClipOval(
                    child: imageBytes != null
                        ? Image.memory(
                            imageBytes,
                            fit: BoxFit.cover,
                            width: 70,
                            height: 70,
                          )
                        : Icon(Icons.person, size: 50, color: primaryDark),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      empName,
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'ID: $empNo',
                        style: GoogleFonts.inter(
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.work, size: 16, color: lightSurface),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            designation,
                            style: GoogleFonts.inter(
                              color: lightSurface,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Icon(Icons.business, size: 16, color: lightSurface),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            department,
                            style: GoogleFonts.inter(
                              color: lightSurface,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildQuickStats(employeeData),
        ],
      ),
    );
  }

  Widget _buildQuickStats(Map<String, dynamic> employeeData) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      padding: const EdgeInsets.all(15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            icon: Icons.badge,
            label: 'Designation',
            value: employeeData['designation_name']?.toString() ?? 'Admin',
          ),
          _buildStatItem(
            icon: Icons.business,
            label: 'Department',
            value: employeeData['department_name']?.toString() ?? 'Admin',
          ),
          _buildStatItem(
            icon: Icons.schedule,
            label: 'Shift',
            value: employeeData['shift_id']?.toString() ?? 'General',
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primaryDark.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            color: Colors.white.withOpacity(0.8),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildAttendanceSummaryCard() {
    return FutureBuilder<List<dynamic>>(
      future: _attendanceDataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: neutralBlack.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(child: CircularProgressIndicator(color: primaryDark)),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: neutralBlack.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 40,
                  color: primaryDark.withOpacity(0.5),
                ),
                const SizedBox(height: 10),
                Text(
                  'No attendance records',
                  style: GoogleFonts.inter(color: textSecondary),
                ),
              ],
            ),
          );
        }

        final records = snapshot.data!;
        final days = records.length;
        double totalNor = 0;
        double totalNott = 0;
        double totalHott = 0;
        double totalSott = 0;

        for (var record in records) {
          totalNor += (double.tryParse(record['nor']?.toString() ?? '0') ?? 0);
          totalNott +=
              (double.tryParse(record['nott']?.toString() ?? '0') ?? 0);
          totalHott +=
              (double.tryParse(record['hott']?.toString() ?? '0') ?? 0);
          totalSott +=
              (double.tryParse(record['sott']?.toString() ?? '0') ?? 0);
        }

        return Container(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: neutralBlack.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Monthly Attendance',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: neutralBlack,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryDark, secondaryDark],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$days Days',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 3,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [
                  _buildSummaryItem(
                    icon: Icons.access_time,
                    label: 'Normal Hours',
                    value: totalNor.toStringAsFixed(1),
                    color: primaryDark.withOpacity(0.1),
                    iconColor: primaryDark,
                  ),
                  _buildSummaryItem(
                    icon: Icons.nights_stay,
                    label: 'Night OT',
                    value: totalNott.toStringAsFixed(1),
                    color: accentGold.withOpacity(0.1),
                    iconColor: accentGold,
                  ),
                  _buildSummaryItem(
                    icon: Icons.beach_access,
                    label: 'Holiday OT',
                    value: totalHott.toStringAsFixed(1),
                    color: Colors.green.withOpacity(0.1),
                    iconColor: Colors.green,
                  ),
                  _buildSummaryItem(
                    icon: Icons.weekend,
                    label: 'Sunday OT',
                    value: totalSott.toStringAsFixed(1),
                    color: secondaryDark.withOpacity(0.1),
                    iconColor: secondaryDark,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: neutralBlack,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.inter(fontSize: 12, color: textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceFormCard() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: neutralBlack.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryDark, secondaryDark],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.edit,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Update Attendance',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: neutralBlack,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    _showAttendanceForm = !_showAttendanceForm;
                  });
                },
                icon: Icon(
                  _showAttendanceForm ? Icons.expand_less : Icons.expand_more,
                  color: primaryDark,
                ),
              ),
            ],
          ),
          if (_showAttendanceForm) ...[
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDateSelector(),
                  const SizedBox(height: 25),

                  Text(
                    'Working Hours',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: neutralBlack,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 15),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 1.7,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    children: [
                      _buildInputField(
                        'Normal Hours',
                        _norController,
                        Icons.access_time,
                        primaryDark,
                      ),
                      _buildInputField(
                        'Night OT',
                        _nottController,
                        Icons.nights_stay,
                        accentGold,
                      ),
                      _buildInputField(
                        'Holiday OT',
                        _hottController,
                        Icons.beach_access,
                        Colors.green,
                      ),
                      _buildInputField(
                        'Sunday OT',
                        _sottController,
                        Icons.weekend,
                        secondaryDark,
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  Text(
                    'Job Details',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: neutralBlack,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 15),
                  _buildJobField('Job Number', _jobNoController, Icons.work),
                  const SizedBox(height: 12),
                  _buildJobField(
                    'SO Number',
                    _soNoController,
                    Icons.confirmation_number,
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primaryDark, secondaryDark],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: primaryDark.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _updateAttendance,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: _isSubmitting
                            ? SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.save,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'UPDATE ATTENDANCE',
                                    style: GoogleFonts.inter(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                      letterSpacing: 0.5,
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
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Date',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            color: neutralBlack,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        FutureBuilder<List<dynamic>>(
          future: _attendanceDataFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    CircularProgressIndicator(
                      color: primaryDark,
                      strokeWidth: 2,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Loading dates...',
                      style: GoogleFonts.inter(color: textSecondary),
                    ),
                  ],
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor),
                ),
                child: Center(
                  child: Text(
                    'No attendance records',
                    style: GoogleFonts.inter(color: textSecondary),
                  ),
                ),
              );
            }

            final records = snapshot.data!;
            final dropdownItems = <DropdownMenuItem<String>>[];

            for (var record in records) {
              final dateStr = record['checkindate']?.toString() ?? '';
              final weekday = record['WeekDayName']?.toString() ?? '';

              if (dateStr.isNotEmpty) {
                dropdownItems.add(
                  DropdownMenuItem<String>(
                    value: dateStr,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: borderColor)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: primaryDark.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.calendar_today,
                              size: 16,
                              color: primaryDark,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  weekday,
                                  style: GoogleFonts.inter(
                                    color: neutralBlack,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  dateStr,
                                  style: GoogleFonts.inter(
                                    color: textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }
            }

            if (dropdownItems.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor),
                ),
                child: Center(
                  child: Text(
                    'No valid dates found',
                    style: GoogleFonts.inter(color: textSecondary),
                  ),
                ),
              );
            }

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: borderColor),
                boxShadow: [
                  BoxShadow(
                    color: neutralBlack.withOpacity(0.02),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedDate,
                  isExpanded: true,
                  icon: Icon(Icons.arrow_drop_down, color: primaryDark),
                  hint: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Select a date to update',
                      style: GoogleFonts.inter(color: textSecondary),
                    ),
                  ),
                  items: dropdownItems,
                  onChanged: (value) {
                    if (value != null) {
                      final selectedRecord = records.firstWhere(
                        (record) => record['checkindate']?.toString() == value,
                        orElse: () => {},
                      );
                      if (selectedRecord.isNotEmpty &&
                          selectedRecord is Map<String, dynamic>) {
                        _loadRecordData(selectedRecord);
                      }
                    }
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController controller,
    IconData icon,
    Color iconColor,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: textSecondary,
                    ),
                  ),
                  TextFormField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: '0',
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: neutralBlack,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Enter valid number';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobField(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: primaryDark.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: primaryDark),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: textSecondary,
                    ),
                  ),
                  TextFormField(
                    controller: controller,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter $label',
                      hintStyle: GoogleFonts.inter(color: textSecondary),
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: neutralBlack,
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

  Widget _buildAdditionalInfo(Map<String, dynamic> employeeData) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: neutralBlack.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryDark, secondaryDark],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.info, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 10),
              Text(
                'Additional Information',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: neutralBlack,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildInfoItem(
            icon: Icons.group,
            label: 'User Group',
            value: employeeData['usergroupcode']?.toString() ?? 'Admin',
          ),
          _buildInfoItem(
            icon: Icons.location_on,
            label: 'Geofence Type',
            value: employeeData['geofencetype']?.toString() ?? 'Standard',
          ),
          _buildInfoItem(
            icon: Icons.circle,
            label: 'Status',
            value: 'Active',
            valueColor: Colors.green,
            showDot: true,
          ),
          _buildInfoItem(
            icon: Icons.account_tree,
            label: 'Division',
            value: employeeData['division_name']?.toString() ?? 'Head Office',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    bool showDot = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primaryDark.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: primaryDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(fontSize: 12, color: textSecondary),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (showDot)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: valueColor ?? primaryDark,
                          shape: BoxShape.circle,
                        ),
                      ),
                    Expanded(
                      child: Text(
                        value,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: valueColor ?? neutralBlack,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _context = context;

    return Scaffold(
      backgroundColor: lightSurface,
      appBar: AppBar(
        title: Text(
          'Employee Profile',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: primaryDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              setState(() {
                _profileDataFuture = _getEmployeeProfileData(widget.employeeId);
                _attendanceDataFuture = _getAttendanceData(widget.employeeId);
              });
            },
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _profileDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: primaryDark),
                  const SizedBox(height: 20),
                  Text(
                    'Loading Profile...',
                    style: GoogleFonts.inter(
                      color: neutralBlack,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, color: accentGold, size: 60),
                  const SizedBox(height: 20),
                  Text(
                    'Error loading profile',
                    style: GoogleFonts.inter(
                      color: neutralBlack,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Please try again',
                    style: GoogleFonts.inter(
                      color: textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryDark, secondaryDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: primaryDark.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _profileDataFuture = _getEmployeeProfileData(
                            widget.employeeId,
                          );
                          _attendanceDataFuture = _getAttendanceData(
                            widget.employeeId,
                          );
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 12,
                        ),
                      ),
                      child: Text(
                        'Retry',
                        style: GoogleFonts.inter(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final employeeData = snapshot.data ?? {};

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                _buildProfileHeader(employeeData),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      _buildAttendanceSummaryCard(),
                      const SizedBox(height: 20),
                      _buildAttendanceFormCard(),
                      const SizedBox(height: 20),
                      _buildAdditionalInfo(employeeData),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
