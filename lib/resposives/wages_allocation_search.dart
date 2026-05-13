import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:yateem_app/testFiles/test_wages_page.dart';
import '../api/auth_api.dart';

class WagesInitialPopup extends StatefulWidget {
  final Function(
    Map<String, dynamic> employee,
    String empCd,
    String empName,
    String empNo,
    String designation,
    String department,
    DateTime fromDate,
    DateTime toDate,
    Uint8List? imageBytes,
  )?
  onEmployeeSelected;

  const WagesInitialPopup({super.key, this.onEmployeeSelected});

  @override
  State<WagesInitialPopup> createState() => _WagesInitialPopupState();
}

class _WagesInitialPopupState extends State<WagesInitialPopup> {
  final Color primaryDark = const Color(0xFF1E2A5A);
  final Color primaryLight = const Color(0xFF384777);
  final Color accentGold = const Color(0xFFD4AF37);
  final Color accentGoldLight = const Color(0xFFE5C87C);
  final Color backgroundColor = const Color(0xFFF8F9FC);
  final Color surfaceColor = Colors.white;
  final Color borderColor = const Color(0xFFE9ECF5);
  final Color textPrimary = const Color(0xFF2C3E50);
  final Color textSecondary = const Color(0xFF7F8C8D);
  final Color dangerColor = const Color(0xFFa22c29);
  final Color successColor = const Color(0xFF27AE60);
  final Color warningColor = const Color(0xFFF39C12);

  Uint8List? _employeeImageBytes;
  final TextEditingController _empSearchController = TextEditingController();
  final TextEditingController _empCodeController = TextEditingController();
  final TextEditingController _empNameController = TextEditingController();

  DateTime? _fromDate;
  DateTime? _toDate;
  Map<String, dynamic>? _selectedEmployee;
  bool _isSearching = false;
  String _currentEmpCd = '';
  String _currentEmpName = '';
  String _currentEmpNo = '';
  String _currentDesignation = '';
  String _currentDepartment = '';
  String _searchType = 'name'; // 'name', 'code', or 'number'

  final TextEditingController _empCodeSearchController =
      TextEditingController();
  final TextEditingController _empNumberSearchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _setDefaultDateRange();
  }

  void _setDefaultDateRange() {
    final now = DateTime.now();
    _fromDate = DateTime(now.year, now.month, 1);
    _toDate = _fromDate!.add(const Duration(days: 29));
  }

  Future<void> _searchEmployee() async {
    String query = '';

    switch (_searchType) {
      case 'name':
        query = _empSearchController.text.trim();
        break;
      case 'code':
        query = _empCodeSearchController.text.trim();
        break;
      case 'number':
        query = _empNumberSearchController.text.trim();
        break;
    }

    if (query.isEmpty) {
      _showSnackBar('Please enter search value', warningColor);
      return;
    }

    if (_searchType == 'name' && query.length < 2) {
      _showSnackBar('Please enter at least 2 characters', warningColor);
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      late dynamic response;

      if (_searchType == 'code') {
        response = await AuthApi.searchEmployeeByCode(query);
      } else if (_searchType == 'number') {
        response = await AuthApi.searchEmployeeByNumber(query);
      } else {
        response = await AuthApi.searchEmployeeByName(query);
      }

      List<Map<String, dynamic>> results = [];

      if (response['recordsets'] != null &&
          response['recordsets'] is List &&
          response['recordsets'].isNotEmpty) {
        final records = response['recordsets'][0];
        if (records is List && records.isNotEmpty) {
          results = List<Map<String, dynamic>>.from(records);
        }
      } else if (response['recordset'] != null &&
          response['recordset'] is List) {
        results = List<Map<String, dynamic>>.from(response['recordset']);
      }

      // Deduplicate results immediately
      if (results.isNotEmpty) {
        results = _getUniqueEmployees(results);
      }

      setState(() {
        _isSearching = false;
      });

      if (results.isNotEmpty) {
        _showSearchResultsDialog(results);
      } else {
        _showNoResultsDialog(query);
      }
    } catch (e) {
      print('Error searching employee: $e');
      setState(() {
        _isSearching = false;
      });
      _showErrorDialog('Failed to search employees: $e');
    }
  }

  void _showSearchResultsDialog(List<Map<String, dynamic>> results) {
    // Ensure results are unique (additional safety)
    final uniqueResults = _getUniqueEmployees(results);

    if (uniqueResults.isEmpty) {
      _showNoResultsDialog('');
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.6,
            height: MediaQuery.of(context).size.height * 0.75,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [primaryDark, primaryLight],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.people, color: accentGold, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Select Employee',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: Colors.white, size: 28),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    border: Border(bottom: BorderSide(color: borderColor)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, size: 18, color: textSecondary),
                      const SizedBox(width: 10),
                      Text(
                        '${uniqueResults.length} employee(s) found',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: uniqueResults.length,
                    itemBuilder: (context, index) {
                      final emp = uniqueResults[index];
                      String empName = emp['empname']?.toString() ?? 'Unknown';
                      String empCd = emp['empcd']?.toString() ?? 'N/A';
                      String empNo = emp['empno']?.toString() ?? '';
                      String designation =
                          emp['designation_name']?.toString() ?? '';
                      String department =
                          emp['department_name']?.toString() ?? '';

                      dynamic imageStream = emp['ImageStream'];
                      Uint8List? imageBytes;

                      if (imageStream != null && imageStream['data'] is List) {
                        imageBytes = Uint8List.fromList(
                          List<int>.from(imageStream['data']),
                        );
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: borderColor),
                        ),
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(context);
                            _selectEmployee(emp);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: accentGold,
                                      width: 2.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: accentGold.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: imageBytes != null
                                        ? Image.memory(
                                            imageBytes,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                                  return _buildInitialsAvatar(
                                                    empName,
                                                    size: 70,
                                                  );
                                                },
                                          )
                                        : _buildInitialsAvatar(
                                            empName,
                                            size: 70,
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        empName,
                                        style: GoogleFonts.inter(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 12,
                                        runSpacing: 8,
                                        children: [
                                          _buildInfoChip(
                                            icon: Icons.badge,
                                            label: 'Code: $empCd',
                                          ),
                                          _buildInfoChip(
                                            icon: Icons.numbers,
                                            label: 'No: $empNo',
                                          ),
                                          if (designation.isNotEmpty)
                                            _buildInfoChip(
                                              icon: Icons.work,
                                              label: designation,
                                            ),
                                          if (department.isNotEmpty)
                                            _buildInfoChip(
                                              icon: Icons.business,
                                              label: department,
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: accentGold.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.arrow_forward_ios,
                                    color: accentGold,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInitialsAvatar(String name, {double size = 70}) {
    String initials = '';
    if (name.isNotEmpty) {
      List<String> nameParts = name.split(' ');
      if (nameParts.length >= 2) {
        initials = '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
      } else if (name.isNotEmpty) {
        initials = name[0].toUpperCase();
      } else {
        initials = '?';
      }
    } else {
      initials = '?';
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryDark, primaryLight],
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: GoogleFonts.poppins(
            fontSize: size * 0.35,
            fontWeight: FontWeight.bold,
            color: accentGold,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: accentGold),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showNoResultsDialog(String query) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.search_off, color: warningColor),
              const SizedBox(width: 8),
              Text(
                'No Results Found',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.person_off,
                size: 60,
                color: textSecondary.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'No employees found matching',
                style: GoogleFonts.inter(color: textSecondary),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '"$query"',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    color: primaryDark,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'OK',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  color: primaryDark,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.error, color: dangerColor),
              const SizedBox(width: 8),
              Text(
                'Error',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          content: Text(
            message,
            style: GoogleFonts.inter(color: textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Close',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  color: primaryDark,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _selectEmployee(Map<String, dynamic> employee) {
    String? empCd = employee['empcd']?.toString() ?? '';
    String? empName = employee['empname']?.toString() ?? 'Unknown';
    String? empNo = employee['empno']?.toString() ?? '';
    String? designation = employee['designation_name']?.toString() ?? '';
    String? department = employee['department_name']?.toString() ?? '';

    dynamic imageStream = employee['ImageStream'];
    Uint8List? imageBytes;

    if (imageStream != null && imageStream['data'] is List) {
      imageBytes = Uint8List.fromList(List<int>.from(imageStream['data']));
    }

    setState(() {
      _selectedEmployee = employee;
      _currentEmpCd = empCd;
      _currentEmpName = empName;
      _currentEmpNo = empNo;
      _currentDesignation = designation;
      _currentDepartment = department;
      _employeeImageBytes = imageBytes;
      _empCodeController.text = empCd;
      _empNameController.text = empName;
      _empSearchController.text = empName;
    });

    _showSnackBar(
      'Employee selected: $empName (Code: $empCd, No: $empNo)',
      successColor,
    );
  }

  Widget _buildSearchTypeChip(String label, String type, IconData icon) {
    final isSelected = _searchType == type;

    return GestureDetector(
      onTap: () {
        setState(() {
          _searchType = type;
          // Clear all search controllers
          _empSearchController.clear();
          _empCodeSearchController.clear();
          _empNumberSearchController.clear();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryDark : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: isSelected ? primaryDark : borderColor,
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primaryDark.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDateRangePickerDialog() async {
    DateTime? tempStartDate = _fromDate;
    DateTime? tempEndDate = _toDate;

    final TextEditingController startDateController = TextEditingController(
      text: _fromDate != null
          ? DateFormat('yyyy-MM-dd').format(_fromDate!)
          : '',
    );
    final TextEditingController endDateController = TextEditingController(
      text: _toDate != null ? DateFormat('yyyy-MM-dd').format(_toDate!) : '',
    );

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Icon(Icons.date_range, color: accentGold),
                  const SizedBox(width: 12),
                  Text(
                    'Select Date Range',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: MediaQuery.of(context).size.width * 0.45,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Start Date',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: borderColor),
                                    borderRadius: BorderRadius.circular(12),
                                    color: backgroundColor,
                                  ),
                                  child: TextField(
                                    controller: startDateController,
                                    style: GoogleFonts.inter(fontSize: 14),
                                    decoration: InputDecoration(
                                      hintText: 'YYYY-MM-DD',
                                      hintStyle: GoogleFonts.inter(
                                        color: textSecondary,
                                      ),
                                      prefixIcon: Icon(
                                        Icons.calendar_today,
                                        size: 20,
                                        color: primaryDark,
                                      ),
                                      border: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 14,
                                            horizontal: 12,
                                          ),
                                    ),
                                    onChanged: (value) {
                                      try {
                                        if (value.length == 10) {
                                          final date = DateTime.parse(value);
                                          setStateDialog(() {
                                            tempStartDate = date;
                                            if (tempEndDate != null &&
                                                tempEndDate!.isBefore(
                                                  tempStartDate!,
                                                )) {
                                              tempEndDate = tempStartDate;
                                              endDateController.text =
                                                  DateFormat(
                                                    'yyyy-MM-dd',
                                                  ).format(tempStartDate!);
                                            }
                                          });
                                        }
                                      } catch (e) {
                                        // Invalid date format
                                      }
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              IconButton(
                                icon: Icon(
                                  Icons.calendar_today,
                                  color: primaryDark,
                                  size: 24,
                                ),
                                onPressed: () async {
                                  final DateTime? picked = await showDatePicker(
                                    context: context,
                                    initialDate:
                                        tempStartDate ?? DateTime.now(),
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime(2030),
                                    builder: (context, child) {
                                      return Theme(
                                        data: Theme.of(context).copyWith(
                                          colorScheme: ColorScheme.light(
                                            primary: primaryDark,
                                            onPrimary: Colors.white,
                                            surface: surfaceColor,
                                          ),
                                        ),
                                        child: child!,
                                      );
                                    },
                                  );
                                  if (picked != null) {
                                    setStateDialog(() {
                                      tempStartDate = picked;
                                      startDateController.text = DateFormat(
                                        'yyyy-MM-dd',
                                      ).format(picked);
                                      if (tempEndDate != null &&
                                          tempEndDate!.isBefore(
                                            tempStartDate!,
                                          )) {
                                        tempEndDate = tempStartDate;
                                        endDateController.text = DateFormat(
                                          'yyyy-MM-dd',
                                        ).format(tempStartDate!);
                                      }
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'End Date',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: borderColor),
                                    borderRadius: BorderRadius.circular(12),
                                    color: backgroundColor,
                                  ),
                                  child: TextField(
                                    controller: endDateController,
                                    style: GoogleFonts.inter(fontSize: 14),
                                    decoration: InputDecoration(
                                      hintText: 'YYYY-MM-DD',
                                      hintStyle: GoogleFonts.inter(
                                        color: textSecondary,
                                      ),
                                      prefixIcon: Icon(
                                        Icons.calendar_today,
                                        size: 20,
                                        color: primaryDark,
                                      ),
                                      border: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 14,
                                            horizontal: 12,
                                          ),
                                    ),
                                    onChanged: (value) {
                                      try {
                                        if (value.length == 10) {
                                          final date = DateTime.parse(value);
                                          setStateDialog(() {
                                            tempEndDate = date;
                                          });
                                        }
                                      } catch (e) {
                                        // Invalid date format
                                      }
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              IconButton(
                                icon: Icon(
                                  Icons.calendar_today,
                                  color: primaryDark,
                                  size: 24,
                                ),
                                onPressed: () async {
                                  final DateTime? picked = await showDatePicker(
                                    context: context,
                                    initialDate:
                                        tempEndDate ??
                                        (tempStartDate ?? DateTime.now()),
                                    firstDate: tempStartDate ?? DateTime(2020),
                                    lastDate: DateTime(2030),
                                    builder: (context, child) {
                                      return Theme(
                                        data: Theme.of(context).copyWith(
                                          colorScheme: ColorScheme.light(
                                            primary: primaryDark,
                                            onPrimary: Colors.white,
                                            surface: surfaceColor,
                                          ),
                                        ),
                                        child: child!,
                                      );
                                    },
                                  );
                                  if (picked != null) {
                                    setStateDialog(() {
                                      tempEndDate = picked;
                                      endDateController.text = DateFormat(
                                        'yyyy-MM-dd',
                                      ).format(picked);
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quick Select',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _buildQuickSelectButton('This Month', () {
                                final now = DateTime.now();
                                final firstDay = DateTime(
                                  now.year,
                                  now.month,
                                  1,
                                );
                                final lastDay = DateTime(
                                  now.year,
                                  now.month + 1,
                                  0,
                                );
                                setStateDialog(() {
                                  tempStartDate = firstDay;
                                  tempEndDate = lastDay;
                                  startDateController.text = DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(firstDay);
                                  endDateController.text = DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(lastDay);
                                });
                              }),
                              _buildQuickSelectButton('Last Month', () {
                                final now = DateTime.now();
                                final lastMonth = now.month == 1
                                    ? 12
                                    : now.month - 1;
                                final year = now.month == 1
                                    ? now.year - 1
                                    : now.year;
                                final firstDay = DateTime(year, lastMonth, 1);
                                final lastDay = DateTime(
                                  year,
                                  lastMonth + 1,
                                  0,
                                );
                                setStateDialog(() {
                                  tempStartDate = firstDay;
                                  tempEndDate = lastDay;
                                  startDateController.text = DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(firstDay);
                                  endDateController.text = DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(lastDay);
                                });
                              }),
                              _buildQuickSelectButton('Current Month', () {
                                final now = DateTime.now();
                                final fromDate = DateTime(
                                  now.year,
                                  now.month,
                                  1,
                                );
                                final toDate = DateTime(
                                  now.year,
                                  now.month + 1,
                                  0,
                                );
                                setStateDialog(() {
                                  tempStartDate = fromDate;
                                  tempEndDate = toDate;
                                  startDateController.text = DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(fromDate);
                                  endDateController.text = DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(toDate);
                                });
                              }),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: tempStartDate != null && tempEndDate != null
                      ? () {
                          setState(() {
                            _fromDate = tempStartDate;
                            _toDate = tempEndDate;
                          });
                          Navigator.pop(context);
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryDark,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Apply',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildQuickSelectButton(String label, VoidCallback onPressed) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryDark,
        side: BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500),
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _submitAndNavigate() {
    if (_currentEmpCd.isEmpty || _selectedEmployee == null) {
      _showSnackBar('Please select an employee first', warningColor);
      return;
    }

    if (_fromDate == null || _toDate == null) {
      _showSnackBar('Please select date range', warningColor);
      return;
    }

    Uint8List? imageBytes;
    dynamic imageStream = _selectedEmployee?['ImageStream'];
    if (imageStream != null && imageStream['data'] is List) {
      imageBytes = Uint8List.fromList(List<int>.from(imageStream['data']));
    }

    if (widget.onEmployeeSelected != null) {
      widget.onEmployeeSelected!(
        _selectedEmployee!,
        _currentEmpCd,
        _currentEmpName,
        _currentEmpNo,
        _currentDesignation,
        _currentDepartment,
        _fromDate!,
        _toDate!,
        imageBytes,
      );
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => WagesPage(
            initialEmpCd: _currentEmpCd,
            initialEmpName: _currentEmpName,
            initialEmpNo: _currentEmpNo,
            initialDesignation: _currentDesignation,
            initialDepartment: _currentDepartment,
            initialFromDate: _fromDate,
            initialToDate: _toDate,
            selectedEmployee: _selectedEmployee,
            initialImageBytes: imageBytes,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Row(
          children: [
            Image.asset(
              'assets/YateemLogo.png',
              height: 35,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.business, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Employee Selection',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Please select an employee and date range to continue',
                  style: GoogleFonts.inter(fontSize: 10, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: primaryDark,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with gradient (simplified since logo/name is in AppBar)
            const SizedBox(height: 24),

            // Search Type Selector - In a Row
            Row(
              children: [
                _buildSearchTypeChip('Name', 'name', Icons.person),
                const SizedBox(width: 12),
                _buildSearchTypeChip('Employee Code', 'code', Icons.badge),
                const SizedBox(width: 12),
                _buildSearchTypeChip(
                  'Employee Number',
                  'number',
                  Icons.numbers,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Search Field based on selected type
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _searchType == 'name'
                      ? 'Search Employee Name'
                      : (_searchType == 'code'
                            ? 'Search by Employee Code'
                            : 'Search by Employee Number'),
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchType == 'name'
                            ? _empSearchController
                            : (_searchType == 'code'
                                  ? _empCodeSearchController
                                  : _empNumberSearchController),
                        style: GoogleFonts.inter(fontSize: 14),
                        keyboardType: _searchType != 'name'
                            ? TextInputType.number
                            : TextInputType.text,
                        decoration: InputDecoration(
                          hintText: _searchType == 'name'
                              ? 'Enter employee name...'
                              : (_searchType == 'code'
                                    ? 'Enter employee code (e.g., 146)'
                                    : 'Enter employee number (e.g., 172)'),
                          hintStyle: GoogleFonts.inter(
                            color: textSecondary,
                            fontSize: 13,
                          ),
                          prefixIcon: Icon(Icons.search, color: primaryDark),
                          suffixIcon: _isSearching
                              ? Padding(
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
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: borderColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: borderColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: primaryDark,
                              width: 2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 16,
                          ),
                        ),
                        onSubmitted: (_) => _searchEmployee(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isSearching ? null : _searchEmployee,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryDark,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Search',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Selected Employee Card
            if (_selectedEmployee != null) ...[
              Text(
                'Selected Employee',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [primaryDark, primaryLight],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: primaryDark.withOpacity(0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: accentGold, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: accentGold.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: _employeeImageBytes != null
                              ? Image.memory(
                                  _employeeImageBytes!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return _buildInitialsAvatar(
                                      _currentEmpName,
                                      size: 80,
                                    );
                                  },
                                )
                              : _buildInitialsAvatar(_currentEmpName, size: 80),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentEmpName,
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 10,
                              runSpacing: 6,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accentGold.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: accentGold.withOpacity(0.5),
                                    ),
                                  ),
                                  child: Text(
                                    _currentDesignation,
                                    style: GoogleFonts.inter(
                                      color: accentGold,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (_currentDepartment.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: Colors.blue.withOpacity(0.5),
                                      ),
                                    ),
                                    child: Text(
                                      _currentDepartment,
                                      style: GoogleFonts.inter(
                                        color: Colors.blue.shade200,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Code: $_currentEmpCd | No: $_currentEmpNo',
                              style: GoogleFonts.inter(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: Colors.white70,
                          size: 28,
                        ),
                        onPressed: () {
                          setState(() {
                            _selectedEmployee = null;
                            _currentEmpCd = '';
                            _currentEmpName = '';
                            _currentEmpNo = '';
                            _currentDesignation = '';
                            _currentDepartment = '';
                            _employeeImageBytes = null;
                            _empSearchController.clear();
                            _empCodeSearchController.clear();
                            _empNumberSearchController.clear();
                            _empCodeController.clear();
                            _empNameController.clear();
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Date Range Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'From Date',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: _showDateRangePickerDialog,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: borderColor),
                            borderRadius: BorderRadius.circular(14),
                            color: backgroundColor,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 22,
                                color: primaryDark,
                              ),
                              const SizedBox(width: 14),
                              Text(
                                _fromDate != null
                                    ? DateFormat(
                                        'yyyy-MM-dd',
                                      ).format(_fromDate!)
                                    : 'Select date',
                                style: GoogleFonts.inter(
                                  fontSize: 15,
                                  color: _fromDate != null
                                      ? textPrimary
                                      : textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'To Date',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: _showDateRangePickerDialog,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: borderColor),
                            borderRadius: BorderRadius.circular(14),
                            color: backgroundColor,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 22,
                                color: primaryDark,
                              ),
                              const SizedBox(width: 14),
                              Text(
                                _toDate != null
                                    ? DateFormat('yyyy-MM-dd').format(_toDate!)
                                    : 'Select date',
                                style: GoogleFonts.inter(
                                  fontSize: 15,
                                  color: _toDate != null
                                      ? textPrimary
                                      : textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitAndNavigate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryDark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 2,
                ),
                child: Text(
                  'Continue to Wages Allocation',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Add this helper method to deduplicate employees
  List<Map<String, dynamic>> _getUniqueEmployees(
    List<Map<String, dynamic>> results,
  ) {
    final Map<String, Map<String, dynamic>> uniqueMap = {};

    for (var employee in results) {
      // Use empcd as the primary unique key
      String uniqueKey = employee['empcd']?.toString() ?? '';

      // If empcd is empty, try empno
      if (uniqueKey.isEmpty) {
        uniqueKey = employee['empno']?.toString() ?? '';
      }

      // If still empty, use combination of name and other fields
      if (uniqueKey.isEmpty) {
        uniqueKey =
            '${employee['empname']}_${employee['designation_name'] ?? ''}_${employee['department_name'] ?? ''}';
      }

      // Only add if we haven't seen this employee before
      if (!uniqueMap.containsKey(uniqueKey)) {
        uniqueMap[uniqueKey] = employee;
      }
    }

    return uniqueMap.values.toList();
  }
}
