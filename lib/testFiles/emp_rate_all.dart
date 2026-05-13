import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:yateem_app/api/auth_api.dart';
import 'package:yateem_app/testFiles/sidebar_test.dart';

class EmployeeRateManagementPage extends StatefulWidget {
  const EmployeeRateManagementPage({super.key});

  @override
  State<EmployeeRateManagementPage> createState() =>
      _EmployeeRateManagementPageState();
}

class _EmployeeRateManagementPageState
    extends State<EmployeeRateManagementPage> {
  // Color scheme
  final Color primaryDark = const Color(0xFF1E2A5A);
  final Color primaryLight = const Color(0xFF384777);
  final Color accentGold = const Color(0xFFD4AF37);
  final Color accentGoldLight = const Color(0xFFE5C87C);
  final Color backgroundColor = const Color(0xFFF8F9FC);
  final Color surfaceColor = Colors.white;
  final Color borderColor = const Color(0xFFE9ECF5);
  final Color textPrimary = const Color(0xFF2C3E50);
  final Color textSecondary = const Color(0xFF7F8C8D);
  final Color dangerColor = const Color(0xFFE74C3C);
  final Color successColor = const Color(0xFF27AE60);
  final Color warningColor = const Color(0xFFF39C12);

  // Search type
  String _searchType = 'name'; // 'name', 'code', 'number'

  // Search controllers
  final TextEditingController _searchController = TextEditingController();

  // Search state
  bool _isSearching = false;

  // Selected employee
  Map<String, dynamic>? _selectedEmployee;
  Uint8List? _employeeImageBytes;
  String _currentEmpCd = '';
  String _currentEmpName = '';
  String _currentEmpNo = '';
  String _currentDesignation = '';
  String _currentDepartment = '';

  // Rate data
  double? _currentRate;
  List<double> _rateHistory = [];
  bool _isLoadingRate = false;
  bool _isSaving = false;
  final TextEditingController _rateController = TextEditingController();
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _searchController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  Widget _buildSearchTypeChip(String label, String type, IconData icon) {
    final isSelected = _searchType == type;

    return GestureDetector(
      onTap: () {
        setState(() {
          _searchType = type;
          _searchController.clear();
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
          mainAxisSize: MainAxisSize.min,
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
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _searchEmployee() async {
    String query = _searchController.text.trim();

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

      // Parse response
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
        final uniqueMap = <String, Map<String, dynamic>>{};
        for (var emp in results) {
          // Use empcd as primary unique key
          String key = emp['empcd']?.toString() ?? '';

          // If empcd is empty, try empno
          if (key.isEmpty) {
            key = emp['empno']?.toString() ?? '';
          }

          // If still empty, use combination of name and other fields
          if (key.isEmpty) {
            key =
                '${emp['empname']}_${emp['designation_name'] ?? ''}_${emp['department_name'] ?? ''}';
          }

          if (!uniqueMap.containsKey(key)) {
            uniqueMap[key] = emp;
          }
        }
        results = uniqueMap.values.toList();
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
    final uniqueMap = <String, Map<String, dynamic>>{};
    for (var emp in results) {
      String key = emp['empcd']?.toString() ?? '';
      if (key.isEmpty) {
        key = emp['empno']?.toString() ?? '';
      }
      if (key.isEmpty) {
        key = '${emp['empname']}_${emp['designation_name'] ?? ''}';
      }
      if (!uniqueMap.containsKey(key)) {
        uniqueMap[key] = emp;
      }
    }

    final uniqueResults = uniqueMap.values.toList();

    if (uniqueResults.isEmpty) {
      _showNoResultsDialog(_searchController.text);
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
                                          if (empNo.isNotEmpty)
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

  void _selectEmployee(Map<String, dynamic> employee) async {
    String empCd = employee['empcd']?.toString() ?? '';
    String empName = employee['empname']?.toString() ?? 'Unknown';
    String empNo = employee['empno']?.toString() ?? '';
    String designation = employee['designation_name']?.toString() ?? '';
    String department = employee['department_name']?.toString() ?? '';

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
      _currentRate = null;
      _rateHistory = [];
      _rateController.clear();
      _errorMessage = null;
      _successMessage = null;
      _isLoadingRate = true;
    });

    await _fetchEmployeeRate(empCd);
  }

  Future<void> _fetchEmployeeRate(String empcd) async {
    try {
      // Use your correct API method name - getEmployeeRateNew
      final response = await AuthApi.getEmployeeRateNew(empcd: empcd);

      if (mounted) {
        if (response['hasRate'] == true) {
          setState(() {
            _currentRate = response['rate'];
            _rateHistory = List<double>.from(response['history']);
            _rateController.text = _currentRate!.toString();
          });
        } else {
          setState(() {
            _currentRate = null;
            _rateHistory = [];
          });
        }
      }
    } catch (e) {
      print('Error fetching rate: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to fetch rate data';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingRate = false;
        });
      }
    }
  }

  Future<void> _saveRate() async {
    if (_selectedEmployee == null) {
      _showSnackBar('Please select an employee first', warningColor);
      return;
    }

    if (_rateController.text.isEmpty) {
      _showSnackBar('Please enter a rate', warningColor);
      return;
    }

    final rate = double.tryParse(_rateController.text);
    if (rate == null) {
      _showSnackBar('Please enter a valid number', warningColor);
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      final response = await AuthApi.insertEmpRate(
        empcd: _currentEmpCd,
        rate: rate,
      );

      if (mounted) {
        setState(() {
          _successMessage = 'Rate saved successfully!';
          _currentRate = rate;
          _rateHistory.add(rate);
          _rateController.text = rate.toString();
        });

        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _successMessage = null;
            });
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error saving rate. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _clearSelection() {
    setState(() {
      _selectedEmployee = null;
      _currentEmpCd = '';
      _currentEmpName = '';
      _currentEmpNo = '';
      _currentDesignation = '';
      _currentDepartment = '';
      _employeeImageBytes = null;
      _currentRate = null;
      _rateHistory = [];
      _rateController.clear();
      _errorMessage = null;
      _successMessage = null;
      _searchController.clear();
    });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        iconTheme: IconThemeData(color: white),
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
                  'Employee Rate Management',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Search, View & Edit Employee Rates',
                  style: GoogleFonts.inter(fontSize: 10, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: primaryDark,
        elevation: 0,
        actions: [
          if (_selectedEmployee != null)
            IconButton(
              onPressed: _clearSelection,
              icon: const Icon(Icons.clear_all),
              tooltip: 'Clear Selection',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              'Employee Rate Management',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: textPrimary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Search employee, view current rate and update',
              style: GoogleFonts.inter(fontSize: 14, color: textSecondary),
            ),
            const SizedBox(height: 24),

            // Search Section - All in one row
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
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
                  // Search Type Chips
                  _buildSearchTypeChip('Name', 'name', Icons.person),
                  const SizedBox(width: 8),
                  _buildSearchTypeChip('Employee Code', 'code', Icons.badge),
                  const SizedBox(width: 8),
                  _buildSearchTypeChip(
                    'Employee Number',
                    'number',
                    Icons.numbers,
                  ),
                  const SizedBox(width: 12),
                  // Search Field
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      style: GoogleFonts.inter(fontSize: 14),
                      keyboardType: _searchType != 'name'
                          ? TextInputType.number
                          : TextInputType.text,
                      decoration: InputDecoration(
                        hintText: _searchType == 'name'
                            ? 'Enter name...'
                            : (_searchType == 'code'
                                  ? 'Enter code...'
                                  : 'Enter number...'),
                        hintStyle: GoogleFonts.inter(
                          color: textSecondary,
                          fontSize: 12,
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: primaryDark,
                            width: 1.5,
                          ),
                        ),
                      ),
                      onSubmitted: (_) => _searchEmployee(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Search Button
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [primaryDark, primaryLight],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ElevatedButton(
                      onPressed: _isSearching ? null : _searchEmployee,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isSearching
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              children: [
                                Icon(Icons.search, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  'Search',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Selected Employee Section
            if (_selectedEmployee != null) ...[
              // Selected Employee Card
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
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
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
                                      size: 70,
                                    );
                                  },
                                )
                              : _buildInitialsAvatar(_currentEmpName, size: 70),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentEmpName,
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                if (_currentDesignation.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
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
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                if (_currentDepartment.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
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
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Code: $_currentEmpCd | No: $_currentEmpNo',
                              style: GoogleFonts.inter(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: Colors.white70,
                          size: 24,
                        ),
                        onPressed: _clearSelection,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Current Rate Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: primaryDark.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 20,
                          decoration: BoxDecoration(
                            color: accentGold,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Current Rate',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_isLoadingRate)
                      Center(
                        child: LoadingAnimationWidget.staggeredDotsWave(
                          size: 40,
                          color: primaryDark,
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Employee Rate',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _currentRate != null
                                      ? '${_currentRate!.toStringAsFixed(2)} BHD/hr'
                                      : 'No rate set',
                                  style: GoogleFonts.poppins(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: _currentRate != null
                                        ? successColor
                                        : textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _currentRate != null
                                    ? successColor.withOpacity(0.1)
                                    : warningColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _currentRate != null ? 'Active' : 'Not Set',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: _currentRate != null
                                      ? successColor
                                      : warningColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              // Rate History
              if (_rateHistory.isNotEmpty && _rateHistory.length > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.history, color: accentGold, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'Rate History',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _rateHistory.reversed.map((rate) {
                              final isLatest = rate == _currentRate;
                              return Container(
                                margin: const EdgeInsets.only(right: 10),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  gradient: isLatest
                                      ? LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            successColor,
                                            successColor.withOpacity(0.8),
                                          ],
                                        )
                                      : null,
                                  color: isLatest ? null : backgroundColor,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isLatest
                                        ? successColor
                                        : borderColor,
                                  ),
                                ),
                                child: Text(
                                  '${rate.toStringAsFixed(2)} BHD',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: isLatest
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    color: isLatest
                                        ? Colors.white
                                        : textSecondary,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Update Rate Section
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 20,
                            decoration: BoxDecoration(
                              color: accentGold,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _currentRate != null
                                ? 'Update Rate'
                                : 'Set New Rate',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _rateController,
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: textPrimary,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Rate (BHD per hour)',
                          labelStyle: GoogleFonts.inter(
                            fontSize: 12,
                            color: textSecondary,
                          ),
                          hintText: 'Enter new rate',
                          prefixIcon: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Image.network(
                              height: 32,
                              width: 32,
                              color: accentGold,
                              'https://cdn-icons-png.flaticon.com/512/15153/15153688.png',
                            ),
                          ),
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
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: accentGold.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: accentGold,
                              size: 16,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'This will create a new rate record with current timestamp',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_errorMessage != null)
                        Container(
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: dangerColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: dangerColor.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: dangerColor,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: dangerColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (_successMessage != null)
                        Container(
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: successColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: successColor.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: successColor,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _successMessage!,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: successColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _saveRate,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryDark,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isSaving
                              ? LoadingAnimationWidget.staggeredDotsWave(
                                  size: 22,
                                  color: Colors.white,
                                )
                              : Text(
                                  _currentRate != null
                                      ? 'Update Rate'
                                      : 'Save Rate',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
