import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:yateem_app/resposives/emp_report_page.dart';
import 'package:yateem_app/services/pdf_report_service.dart';
import 'package:yateem_app/resposives/wages_allocation_search.dart';

import '../api/auth_api.dart';

// Modify the WagesPage class to accept parameters
class WagesPage extends StatefulWidget {
  final String? initialEmpCd;
  final String? initialEmpName;
  final String? initialEmpNo;
  final String? initialDesignation;
  final String? initialDepartment;
  final DateTime? initialFromDate;
  final DateTime? initialToDate;
  final Map<String, dynamic>? selectedEmployee;
  final Uint8List? initialImageBytes; // Add this

  const WagesPage({
    super.key,
    this.initialEmpCd,
    this.initialEmpName,
    this.initialEmpNo,
    this.initialDesignation,
    this.initialDepartment,
    this.initialFromDate,
    this.initialToDate,
    this.selectedEmployee,
    this.initialImageBytes,
  });

  @override
  State<WagesPage> createState() => _WagesPageState();
}

class _WagesPageState extends State<WagesPage> {
  final Color primaryDark = const Color(0xFF1E2A5A);
  final Color primaryLight = const Color(0xFF3A4A7A);
  final Color accentGold = const Color(0xFFD4AF37);
  final Color accentGoldLight = const Color(0xFFE5C87C);
  final Color backgroundColor = const Color(0xFFF8F9FC);
  final Color surfaceColor = Colors.white;
  final Color borderColor = const Color(0xFFE9ECF5);
  final Color textPrimary = const Color(0xFF2C3E50);
  final Color textSecondary = const Color(0xFF7F8C8D);
  final Color successColor = const Color(0xFF27AE60);
  final Color warningColor = const Color(0xFFF39C12);
  final Color dangerColor = const Color(0xFFa22c29);
  final Color holidayColor = const Color(0xFFB23A48);
  final Color fridayColor = const Color(0xFFe5383b);
  final Color workedColor = const Color(0xFFE3F2FD);
  final Color absentColor = const Color(0xFFFFEBEB);
  String _currentEmpNo = '';
  String _currentDesignation = '';
  String _currentDepartment = '';
  final ScrollController _leftPanelScrollController = ScrollController();
  final ScrollController _tableScrollController = ScrollController();
  // Add these to your _WagesAllocationPageState class
  Map<String, List<dynamic>> _jobCache = {}; // Cache for jobs by project ID
  Map<String, bool> _loadingProjects = {}; // Track which projects are loading
  Map<String, List<Map<String, String>>> _cachedJobs =
      {}; // Cache job names and SONOs
  static const Color holidayRowColor = Color(0xFFFFF5F5); // Very faint red wash
  static const Color holidayStrongRowColor = Color(
    0xFFFEE2E2,
  ); // Soft peach/pink tint
  static const Color holidayChipColor = Color(0xFFE53935);
  Uint8List? _employeeImageBytes;
  // Refined Material Red
  static const Color absentRowColor = Color(0xFFF5F5F7); // Very light cool grey
  // Slightly darker for "No Data"
  static const Color absentChipColor = Color(0xFF78909C); // Blue-Grey Slate
  static const Color absentTextColor = Color(0xFF455A64);
  static const Color holidayTextColor = Color(0xFFC62828);
  final Color holidayBorderColor = const Color(0xFFB23A48);
  final TextEditingController _templateRemarkController =
      TextEditingController();
  final Color inputFill = const Color(0xFFF7F9FC);
  final Color inputReadOnlyFill = const Color(0xFFF1F4F8);
  final Color inputSelectedFill = const Color(0xFFFFF8E6);
  final Color inputBorder = const Color(0xFFD8E0EF);
  final Color inputBorderFocused = const Color(0xFF1E2A5A);
  final Color inputBorderSuccess = const Color(0xFF27AE60);
  final Color inputBorderWarning = const Color(0xFFF39C12);
  final Color inputBorderError = const Color(0xFFB23A48);
  final Color inputText = const Color(0xFF223047);
  final Color inputHint = const Color(0xFF8A96A8);
  final Color dateTextColor = const Color(0xFF2C3E50);
  final Color rotaIdTextColor = const Color(0xFF1E2A5A);
  final Color projectTextColor = const Color(0xFF223047);
  final Color soNoTextColor = const Color(0xFF5B4B8A);
  final Color norTextColor = const Color(0xFF1565C0);
  final Color nottTextColor = const Color(0xFFEF6C00);
  final Color hottTextColor = const Color(0xFFC62828);
  final Color sottTextColor = const Color(0xFF6A1B9A);
  final Color totalNeutralColor = const Color(0xFF7F8C8D);
  final Color workHoursTextColor = const Color(0xFF1E2A5A);
  final Color remarksTextColor = const Color(0xFF6B7280);

  Set<String> _loadedAllocationDates = {};
  Map<String, bool> _deletingRows = {};

  // Summary variables
  double _totalWorkDays = 0;
  double _totalWorkHours = 0;
  double _totalAllocatedHours = 0;
  double _totalNOR = 0;
  double _totalNOTT = 0;
  double _totalHOTT = 0;
  double _totalSOTT = 0;

  String _formatNumber(double value) {
    return _formatTimeInput(value);
  }

  String _formatHoursAsTime(double hours) {
    if (hours == 0) return '0';
    if (hours < 0) return '-${_formatHoursAsTime(-hours)}';

    final wholeHours = hours.floor();
    final minutes = ((hours - wholeHours) * 60).round();

    if (minutes == 0) {
      return wholeHours.toString();
    }

    if (minutes < 10) {
      return '$wholeHours.0$minutes';
    }

    return '$wholeHours.$minutes';
  }

  String _formatTimeInput(double hours) {
    if (hours == 0) return '0';
    if (hours < 0) return '-${_formatTimeInput(-hours)}';

    final wholeHours = hours.floor();
    final fractional = hours - wholeHours;

    int minutes = (fractional * 60).round();

    if (minutes >= 60) {
      return '${wholeHours + 1}.00';
    }

    if (minutes == 0) {
      return wholeHours.toString();
    }

    if (minutes < 10) {
      return '$wholeHours.0$minutes';
    }

    return '$wholeHours.$minutes';
  }

  double _parseFormattedNumber(String value) {
    if (value.isEmpty) return 0.0;

    // Try direct parse first
    final directParse = double.tryParse(value);
    if (directParse != null) return directParse;

    // Handle format like "8.30" (8 hours 30 minutes)
    if (value.contains('.')) {
      final parts = value.split('.');
      if (parts.length == 2) {
        final hours = int.tryParse(parts[0]) ?? 0;
        final minutesPart = parts[1];

        // Handle "8.5" as 8.5 hours (already decimal)
        final minutesAsDouble = double.tryParse('0.$minutesPart');
        if (minutesAsDouble != null && minutesAsDouble < 1) {
          // This is already decimal format like "8.5"
          return hours + minutesAsDouble;
        }

        // Handle "8.30" as 8 hours 30 minutes
        int minutes = int.tryParse(minutesPart) ?? 0;
        if (minutes > 59) {
          // If minutes > 59, treat as decimal
          return double.tryParse(value) ?? 0.0;
        }
        return hours + (minutes / 60.0);
      }
    }

    return double.tryParse(value) ?? 0.0;
  }

  bool _hasWageValues(Map<String, dynamic> data) {
    return (data['nor']?.toString().isNotEmpty == true &&
            _parseFormattedNumber(data['nor']?.toString() ?? '0') > 0) ||
        (data['nott']?.toString().isNotEmpty == true &&
            _parseFormattedNumber(data['nott']?.toString() ?? '0') > 0) ||
        (data['hott']?.toString().isNotEmpty == true &&
            _parseFormattedNumber(data['hott']?.toString() ?? '0') > 0) ||
        (data['sott']?.toString().isNotEmpty == true &&
            _parseFormattedNumber(data['sott']?.toString() ?? '0') > 0);
  }

  void _clearAllocationUiForDate(String date) {
    _wageData[date] ??= {
      'project': '',
      'sono': '',
      'nor': '',
      'nott': '',
      'hott': '',
      'sott': '',
      'remark': '',
      'isExisting': false,
    };

    _wageData[date]!['project'] = '';
    _wageData[date]!['sono'] = '';
    _wageData[date]!['nor'] = '';
    _wageData[date]!['nott'] = '';
    _wageData[date]!['hott'] = '';
    _wageData[date]!['sott'] = '';
    _wageData[date]!['remark'] = '';
    _wageData[date]!['isExisting'] = false;

    _norControllers[date]?.text = '';
    _nottControllers[date]?.text = '';
    _hottControllers[date]?.text = '';
    _sottControllers[date]?.text = '';
    _remarkControllers[date]?.text = '';

    _additionalAllocations[date] = [];
    _isAddingNewRow[date] = false;
  }

  Map<String, dynamic> _buildAllocationMapFromApi(Map<String, dynamic> row) {
    double getDoubleValue(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        final parsed = double.tryParse(value);
        return parsed ?? 0.0;
      }
      return 0.0;
    }

    String getStringValue(dynamic value) {
      if (value == null) return '';
      return value.toString().trim(); // 🔥 FIX: Trim whitespace
    }

    return {
      'project': getStringValue(row['JOB_NO']),
      'sono': getStringValue(row['SO_NO']),
      'nor': _formatNumber(getDoubleValue(row['NOR'])),
      'nott': _formatNumber(getDoubleValue(row['NOTT'])),
      'hott': _formatNumber(getDoubleValue(row['HOTT'])),
      'sott': _formatNumber(getDoubleValue(row['SOTT'])),
      'remark': getStringValue(row['REMARKS'] ?? row['Remark'] ?? ''),
      'isNew': false,
      'isExisting': true,
    };
  }

  void _copyFromScheduleRotation(
    String date,
    Map<String, dynamic> attendanceItem,
  ) {
    final projectFromRotation = attendanceItem['PROJECTID']?.toString() ?? '';
    final sonoFromRotation = attendanceItem['SONO']?.toString() ?? '';

    if (projectFromRotation.isNotEmpty && _wageData[date] != null) {
      _wageData[date]!['project'] = projectFromRotation;
      _wageData[date]!['sono'] = sonoFromRotation;
    } else {
      _copyFromPreviousDay(date);
    }
  }

  void _copyFromPreviousDay(String currentDate) {
    final currentDateObj = DateTime.tryParse(currentDate);
    if (currentDateObj == null) return;

    final previousDate = currentDateObj.subtract(const Duration(days: 1));
    final previousDateStr = DateFormat('yyyy-MM-dd').format(previousDate);

    final previousData = _wageData[previousDateStr];
    if (previousData != null && _wageData[currentDate] != null) {
      final prevProject = previousData['project']?.toString() ?? '';
      final prevSono = previousData['sono']?.toString() ?? '';

      if (prevProject.isNotEmpty) {
        _wageData[currentDate]!['project'] = prevProject;
        _wageData[currentDate]!['sono'] = prevSono;
      }
    }
  }

  Future<void> _loadExistingAllocationsForDate(
    String date, {
    bool forceReload = false,
  }) async {
    if (!forceReload && _loadedAllocationDates.contains(date)) {
      return;
    }

    final attendanceItem = _filteredData.firstWhere(
      (item) => item['AttendanceDate']?.toString() == date,
      orElse: () => <String, dynamic>{},
    );

    if (attendanceItem.isEmpty) return;

    final rotaid = attendanceItem['ROTAID']?.toString() ?? '';
    if (rotaid.isEmpty) return;

    try {
      print('🔍 Loading allocations for date: $date, rotaid: $rotaid');
      final records = await AuthApi.getWagesAllocationByRotaId(rotaid);
      print('📋 Loaded ${records.length} allocations for $date');

      if (!mounted) return;

      setState(() {
        _clearAllocationUiForDate(date);

        if (records.isNotEmpty) {
          // Load main allocation (first record)
          final first = _buildAllocationMapFromApi(records.first);
          print('Main allocation: ${first['project']} - ${first['sono']}');

          _wageData[date]!['project'] = first['project'];
          _wageData[date]!['sono'] = first['sono'];
          _wageData[date]!['nor'] = first['nor'];
          _wageData[date]!['nott'] = first['nott'];
          _wageData[date]!['hott'] = first['hott'];
          _wageData[date]!['sott'] = first['sott'];
          _wageData[date]!['remark'] = first['remark'];
          _wageData[date]!['isExisting'] = true;

          // Update controllers
          if (_norControllers[date] != null)
            _norControllers[date]!.text = first['nor'];
          if (_nottControllers[date] != null)
            _nottControllers[date]!.text = first['nott'];
          if (_hottControllers[date] != null)
            _hottControllers[date]!.text = first['hott'];
          if (_sottControllers[date] != null)
            _sottControllers[date]!.text = first['sott'];
          if (_remarkControllers[date] != null)
            _remarkControllers[date]!.text = first['remark'];

          // Load additional allocations (remaining records)
          if (records.length > 1) {
            _additionalAllocations[date] = records
                .skip(1)
                .map((row) => _buildAllocationMapFromApi(row))
                .toList();
            print(
              'Loaded ${_additionalAllocations[date]!.length} additional allocations',
            );
          } else {
            _additionalAllocations[date] = [];
          }

          _isAddingNewRow[date] = false;
        } else {
          // No existing data - use schedule rotation or auto-assign
          print('No existing allocations found, creating new');
          _copyFromScheduleRotation(date, attendanceItem);
          _autoAssignHoursForDate(date, attendanceItem);
          _additionalAllocations[date] = [];
          _isAddingNewRow[date] = false;
        }

        _loadedAllocationDates.add(date);
      });

      // Force rebuild to update UI
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } catch (e) {
      print('❌ Failed to load existing allocations: $e');
      _showSnackBar('Failed to load existing allocations: $e', dangerColor);
    }
  }

  Future<void> _deleteSavedAllocation({
    required String date,
    required String rotaid,
    required String sono,
    required bool isMainRow,
    int? additionalIndex,
  }) async {
    if (sono.trim().isEmpty) {
      _showSnackBar('SO No is required to delete saved record', warningColor);
      return;
    }

    final deleteKey = isMainRow
        ? '$date-main-$sono'
        : '$date-sub-$additionalIndex-$sono';

    setState(() {
      _deletingRows[deleteKey] = true;
    });

    try {
      final result = await AuthApi.deleteWagesAllocation(
        rotaid: rotaid,
        sono: sono,
      );

      if (result['success'] == true) {
        final records = await AuthApi.getWagesAllocationByRotaId(rotaid);

        if (!mounted) return;

        setState(() {
          _clearAllocationUiForDate(date);

          if (records.isNotEmpty) {
            final first = _buildAllocationMapFromApi(records.first);

            _wageData[date]!['project'] = first['project'];
            _wageData[date]!['sono'] = first['sono'];
            _wageData[date]!['nor'] = first['nor'];
            _wageData[date]!['nott'] = first['nott'];
            _wageData[date]!['hott'] = first['hott'];
            _wageData[date]!['sott'] = first['sott'];
            _wageData[date]!['isExisting'] = true;

            _norControllers[date]?.text = first['nor'];
            _nottControllers[date]?.text = first['nott'];
            _hottControllers[date]?.text = first['hott'];
            _sottControllers[date]?.text = first['sott'];

            _additionalAllocations[date] = records
                .skip(1)
                .map((row) => _buildAllocationMapFromApi(row))
                .toList();
          }

          _deletingRows.remove(deleteKey);
        });

        _showSnackBar(
          'Deleted saved allocation for ${_formatDateForDisplay(date)}',
          successColor,
        );
      } else {
        setState(() {
          _deletingRows.remove(deleteKey);
        });

        _showSnackBar(
          result['message']?.toString() ?? 'Delete failed',
          dangerColor,
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _deletingRows.remove(deleteKey);
      });

      _showSnackBar('Delete failed: $e', dangerColor);
    }
  }

  Map<String, dynamic> _buildAllocationObject({
    required DateTime dateTime,
    required String rotaid,
    required String punchLinkId,
    String? nor,
    String? nott,
    String? hott,
    String? sott,
    String? project,
    String? sono,
    String? remark, // Add this parameter
  }) {
    final norValue = _parseFormattedNumber(nor?.toString() ?? '0');
    final nottValue = _parseFormattedNumber(nott?.toString() ?? '0');
    final hottValue = _parseFormattedNumber(hott?.toString() ?? '0');
    final sottValue = _parseFormattedNumber(sott?.toString() ?? '0');

    return {
      'rotaid': rotaid,
      'punchLinkId': punchLinkId,
      'year': dateTime.year,
      'month': dateTime.month,
      'day': dateTime.day,
      'nor': norValue,
      'nott': nottValue,
      'hott': hottValue,
      'sott': sottValue,
      'mBreak': '0',
      'empId': _currentEmpCd,
      'premisesId': rotaid,
      'jobNo': project?.toString() ?? '',
      'soNo': sono?.toString() ?? '',
      'contractorId': 0,
      'remark': remark?.toString() ?? '', // Add remark
    };
  }

  Timer? _debounceTimer;
  final TextEditingController _projectSearchController =
      TextEditingController();

  List<Map<String, dynamic>> _filteredData = [];
  List<Map<String, dynamic>> _allData = [];
  bool _isLoading = false;
  bool _hasSearched = false;
  String? _errorMessage;
  DateTime? _fromDate;
  DateTime? _toDate;
  String? _selectedProject;
  Set<String> _availableProjects = {};

  final TextEditingController _empCodeController = TextEditingController();
  final TextEditingController _empNameController = TextEditingController();
  final TextEditingController _empSearchController = TextEditingController();
  bool _isSearching = false;
  Map<String, dynamic>? _selectedEmployee;
  String _currentEmpCd = '';
  String _currentEmpName = '';
  final FocusNode _empCodeFocusNode = FocusNode();
  final TextEditingController _searchController = TextEditingController();
  Set<String> _selectedDates = {};
  Map<String, Map<String, dynamic>> _wageData = {};
  Map<String, TextEditingController> _norControllers = {};
  Map<String, TextEditingController> _nottControllers = {};
  Map<String, TextEditingController> _hottControllers = {};
  Map<String, TextEditingController> _sottControllers = {};
  Map<String, TextEditingController> _remarkControllers = {};

  final TextEditingController _templateNorController = TextEditingController();
  final TextEditingController _templateNottController = TextEditingController();
  final TextEditingController _templateHottController = TextEditingController();
  final TextEditingController _templateSottController = TextEditingController();
  final TextEditingController _templateRotaidController =
      TextEditingController();
  final TextEditingController _templateProjectController =
      TextEditingController();
  final TextEditingController _templateSONOController = TextEditingController();
  String? _selectedTemplateDate;

  Map<String, List<Map<String, dynamic>>> _additionalAllocations = {};
  Map<String, bool> _isAddingNewRow = {};

  void _setupControllerFormatting(TextEditingController controller) {
    controller.addListener(() {
      String text = controller.text;
      if (text.isNotEmpty && RegExp(r'^\d*\.?\d*$').hasMatch(text)) {}
    });
  }

  void _autoAssignHoursForDate(
    String date,
    Map<String, dynamic> attendanceItem,
  ) {
    final status =
        attendanceItem['AttendanceStatus']?.toString().trim().toLowerCase() ??
        '';
    final totalWorkHours = _parseFormattedNumber(
      attendanceItem['TotalHoursWorked']?.toString() ?? '0',
    );
    final dayOfWeek =
        attendanceItem['DayOfWeek']?.toString().trim().toLowerCase() ?? '';

    final data = _wageData[date];
    if (data == null) return;

    final hasManualEntry = _hasWageValues(data);
    if (hasManualEntry) return;

    final isFriday = dayOfWeek == 'friday';
    final isHoliday = _isHolidayStatus(status);

    // Check if there's any attendance data (check-in/check-out) or just a holiday/weekend
    final hasCheckIn =
        attendanceItem['CheckinTime'] != null &&
        attendanceItem['CheckinTime'].toString().isNotEmpty;
    final hasCheckOut =
        attendanceItem['CheckoutTime'] != null &&
        attendanceItem['CheckoutTime'].toString().isNotEmpty;
    final hasAttendanceData = hasCheckIn || hasCheckOut;
    final hasNoAttendanceData = !hasAttendanceData && totalWorkHours == 0;

    print('📅 Auto-assigning for $date:');
    print('   DayOfWeek: $dayOfWeek');
    print('   Status: $status');
    print('   TotalWorkHours: $totalWorkHours');
    print('   HasCheckIn: $hasCheckIn');
    print('   HasCheckOut: $hasCheckOut');
    print('   IsFriday: $isFriday');
    print('   IsHoliday: $isHoliday');
    print('   HasManualEntry: $hasManualEntry');

    // Friday with no attendance data -> HOTT 8 (Friday Off)
    if (isFriday && hasNoAttendanceData) {
      print('   ➜ Friday with no attendance - Setting HOTT 8');
      data['nor'] = '0';
      data['nott'] = '0';
      data['hott'] = '8';
      data['sott'] = '0';

      if (_norControllers[date] != null)
        _norControllers[date]!.text = data['nor'] as String;
      if (_nottControllers[date] != null)
        _nottControllers[date]!.text = data['nott'] as String;
      if (_hottControllers[date] != null)
        _hottControllers[date]!.text = data['hott'] as String;
      if (_sottControllers[date] != null)
        _sottControllers[date]!.text = data['sott'] as String;

      if (mounted) {
        setState(() {});
      }
      return;
    }

    // Holiday handling
    if (isHoliday) {
      if (totalWorkHours > 0) {
        // Worked on holiday -> All hours go to HOTT
        print('   ➜ Holiday with work - Setting HOTT to $totalWorkHours');
        data['nor'] = '0';
        data['nott'] = '0';
        data['hott'] = _formatTimeInput(totalWorkHours);
        data['sott'] = '0';
      } else {
        // Holiday with no work -> HOTT 8 (default)
        print('   ➜ Holiday with no work - Setting HOTT 8');
        data['nor'] = '0';
        data['nott'] = '0';
        data['hott'] = '8';
        data['sott'] = '0';
      }

      if (_norControllers[date] != null)
        _norControllers[date]!.text = data['nor'] as String;
      if (_nottControllers[date] != null)
        _nottControllers[date]!.text = data['nott'] as String;
      if (_hottControllers[date] != null)
        _hottControllers[date]!.text = data['hott'] as String;
      if (_sottControllers[date] != null)
        _sottControllers[date]!.text = data['sott'] as String;
    }
    // Regular working day (Worked or Present)
    else if (status == 'worked' || status == 'present') {
      final norHours = totalWorkHours > 8 ? 8.0 : totalWorkHours;
      final nottHours = totalWorkHours > 8 ? totalWorkHours - 8 : 0.0;

      print('   ➜ Worked day - NOR: $norHours, NOTT: $nottHours');
      data['nor'] = _formatTimeInput(norHours);
      data['nott'] = _formatTimeInput(nottHours);
      data['hott'] = '0';
      data['sott'] = '0';

      if (_norControllers[date] != null)
        _norControllers[date]!.text = data['nor'] as String;
      if (_nottControllers[date] != null)
        _nottControllers[date]!.text = data['nott'] as String;
      if (_hottControllers[date] != null)
        _hottControllers[date]!.text = data['hott'] as String;
      if (_sottControllers[date] != null)
        _sottControllers[date]!.text = data['sott'] as String;
    }
    // Absent or other status with no work
    else if (totalWorkHours == 0 && !isHoliday && !isFriday) {
      print('   ➜ Absent/No work - Setting all to 0');
      data['nor'] = '0';
      data['nott'] = '0';
      data['hott'] = '0';
      data['sott'] = '0';

      if (_norControllers[date] != null)
        _norControllers[date]!.text = data['nor'] as String;
      if (_nottControllers[date] != null)
        _nottControllers[date]!.text = data['nott'] as String;
      if (_hottControllers[date] != null)
        _hottControllers[date]!.text = data['hott'] as String;
      if (_sottControllers[date] != null)
        _sottControllers[date]!.text = data['sott'] as String;
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _calculateSummary() {
    _totalWorkDays = _filteredData.length.toDouble();
    _totalWorkHours = 0;
    _totalAllocatedHours = 0;
    _totalNOR = 0;
    _totalNOTT = 0;
    _totalHOTT = 0;
    _totalSOTT = 0;

    for (var item in _filteredData) {
      final date = item['AttendanceDate']?.toString() ?? '';
      _totalWorkHours += _parseFormattedNumber(
        item['TotalHoursWorked']?.toString() ?? '0',
      );
      _totalAllocatedHours += _calculateTotalAllocationForDate(date);

      final data = _wageData[date];
      if (data != null) {
        _totalNOR += _parseFormattedNumber(data['nor']?.toString() ?? '0');
        _totalNOTT += _parseFormattedNumber(data['nott']?.toString() ?? '0');
        _totalHOTT += _parseFormattedNumber(data['hott']?.toString() ?? '0');
        _totalSOTT += _parseFormattedNumber(data['sott']?.toString() ?? '0');
      }
    }
  }

  Future<void> _applyAllocation() async {
    if (_selectedDates.isEmpty) {
      _showSnackBar('Please select dates first', warningColor);
      return;
    }

    final nor = _templateNorController.text.trim();
    final nott = _templateNottController.text.trim();
    final hott = _templateHottController.text.trim();
    final sott = _templateSottController.text.trim();
    final project = _templateProjectController.text.trim();
    final sono = _templateSONOController.text.trim();
    final remark = _templateRemarkController.text.trim();

    if (nor.isEmpty &&
        nott.isEmpty &&
        hott.isEmpty &&
        sott.isEmpty &&
        project.isEmpty &&
        sono.isEmpty &&
        remark.isEmpty) {
      _showSnackBar('Please enter values to apply', warningColor);
      return;
    }

    // if (nor.isEmpty && nott.isEmpty && hott.isEmpty && sott.isEmpty) {
    //   _showSnackBar(
    //     'Please enter at least one wage value (NOR/NOTT/HOTT/SOTT) to apply',
    //     warningColor,
    //   );
    //   return;
    // }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Apply Allocation',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This will apply the following values to ${_selectedDates.length} selected date(s):',
            ),
            const SizedBox(height: 12),
            if (project.isNotEmpty) _buildApplyValueChip('Project', project),
            if (sono.isNotEmpty) _buildApplyValueChip('SONO', sono),
            if (nor.isNotEmpty) _buildApplyValueChip('NOR', nor),
            if (nott.isNotEmpty) _buildApplyValueChip('NOTT', nott),
            if (hott.isNotEmpty) _buildApplyValueChip('HOTT', hott),
            if (sott.isNotEmpty) _buildApplyValueChip('SOTT', sott),
            if (remark.isNotEmpty) _buildApplyValueChip('Remarks', remark),
            const SizedBox(height: 16),
            Text(
              'Continue?',
              style: GoogleFonts.inter(fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: GoogleFonts.inter()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: successColor),
            child: Text('Apply', style: GoogleFonts.inter(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      for (var date in _selectedDates) {
        if (!_wageData.containsKey(date)) {
          _wageData[date] = {
            'project': '',
            'sono': '',
            'nor': '',
            'nott': '',
            'hott': '',
            'sott': '',
            'remark': '',
            'isExisting': false,
          };
        }

        final data = _wageData[date];
        if (data != null) {
          if (project.isNotEmpty) data['project'] = project;
          if (sono.isNotEmpty) data['sono'] = sono;
          if (nor.isNotEmpty) {
            final formattedNor = _formatTimeInput(_parseFormattedNumber(nor));
            data['nor'] = formattedNor;
            if (_norControllers[date] != null)
              _norControllers[date]!.text = formattedNor;
          }
          if (nott.isNotEmpty) {
            final formattedNott = _formatTimeInput(_parseFormattedNumber(nott));
            data['nott'] = formattedNott;
            if (_nottControllers[date] != null)
              _nottControllers[date]!.text = formattedNott;
          }
          if (hott.isNotEmpty) {
            final formattedHott = _formatTimeInput(_parseFormattedNumber(hott));
            data['hott'] = formattedHott;
            if (_hottControllers[date] != null)
              _hottControllers[date]!.text = formattedHott;
          }
          if (sott.isNotEmpty) {
            final formattedSott = _formatTimeInput(_parseFormattedNumber(sott));
            data['sott'] = formattedSott;
            if (_sottControllers[date] != null)
              _sottControllers[date]!.text = formattedSott;
          }
          if (remark.isNotEmpty) {
            data['remark'] = remark;
            if (_remarkControllers[date] != null)
              _remarkControllers[date]!.text = remark;
          }
        }
      }
    });

    _showSnackBar(
      '✅ Applied to ${_selectedDates.length} selected date(s)',
      successColor,
    );
  }

  Future<void> _saveAppliedDates() async {
    if (_selectedDates.isEmpty) {
      _showSnackBar('No dates selected to save', warningColor);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Create futures for all selected dates
      final List<Future<Map<String, dynamic>>> saveFutures = _selectedDates.map(
        (date) async {
          final attendanceItem = _filteredData.firstWhere(
            (item) => item['AttendanceDate']?.toString() == date,
            orElse: () => <String, dynamic>{},
          );

          if (attendanceItem.isEmpty) {
            return {
              'date': date,
              'success': false,
              'message': 'No attendance data',
            };
          }

          final String rotaid = attendanceItem['ROTAID']?.toString() ?? '';
          final String punchLinkId =
              attendanceItem['PunchLinkId']?.toString() ?? '';

          if (rotaid.isEmpty) {
            return {
              'date': date,
              'success': false,
              'message': 'No ROTAID found',
            };
          }

          if (_wageData[date] == null) {
            _wageData[date] = {
              'project': '',
              'sono': '',
              'nor': '',
              'nott': '',
              'hott': '',
              'sott': '',
              'remark': '',
              'isExisting': false,
            };
          }

          _autoAssignHoursForDate(date, attendanceItem);

          final Map<String, dynamic>? data = _wageData[date];
          if (data == null) {
            return {'date': date, 'success': false, 'message': 'No wage data'};
          }

          final String jobNo = data['project']?.toString() ?? '';
          final String soNo = data['sono']?.toString() ?? '';

          if (jobNo.isEmpty && soNo.isEmpty) {
            return {
              'date': date,
              'success': false,
              'message': 'Project or SONO required',
            };
          }

          final bool hasWageValues = _hasWageValues(data);
          if (!hasWageValues) {
            return {
              'date': date,
              'success': false,
              'message': 'At least one wage value required',
            };
          }

          final DateTime dateTime = DateTime.parse(date);

          try {
            if (soNo.isNotEmpty) {
              await AuthApi.deleteWagesAllocation(rotaid: rotaid, sono: soNo);
            }

            final Map<String, dynamic> result =
                await AuthApi.insertWagesAllocation(
                  rotaid: rotaid,
                  punchLinkId: punchLinkId,
                  year: dateTime.year,
                  month: dateTime.month,
                  day: dateTime.day,
                  nor: _parseFormattedNumber(data['nor']?.toString() ?? '0'),
                  nott: _parseFormattedNumber(data['nott']?.toString() ?? '0'),
                  hott: _parseFormattedNumber(data['hott']?.toString() ?? '0'),
                  sott: _parseFormattedNumber(
                    data['sott']?.toString() ?? '0',
                  ).toString(),
                  mBreak: '0',
                  empId: _currentEmpCd,
                  premisesId: rotaid,
                  jobNo: jobNo,
                  soNo: soNo,
                  contractorId: 0,
                );

            final bool isSuccess = result['success'] as bool? ?? false;

            if (isSuccess) {
              _clearAllocationUiForDate(date);
              return {'date': date, 'success': true, 'message': null};
            } else {
              final String errorMessage =
                  result['message']?.toString() ?? 'Unknown error';
              return {'date': date, 'success': false, 'message': errorMessage};
            }
          } catch (e) {
            return {'date': date, 'success': false, 'message': e.toString()};
          }
        },
      ).toList();

      // Execute all saves in parallel
      final List<Map<String, dynamic>> results = await Future.wait(saveFutures);

      if (mounted) {
        setState(() => _isLoading = false);
      }

      int savedCount = 0;
      int errorCount = 0;
      List<String> failedDates = [];
      List<String> errorMessages = [];

      for (var result in results) {
        final bool isSuccess = result['success'] as bool? ?? false;
        final String date = result['date'] as String? ?? '';
        final String? message = result['message'] as String?;

        if (isSuccess) {
          savedCount++;
        } else {
          errorCount++;
          failedDates.add(_formatDateForDisplay(date));
          errorMessages.add(
            '${_formatDateForDisplay(date)}: ${message ?? 'Unknown error'}',
          );
        }
      }

      if (savedCount > 0) {
        String successMessage =
            '✅ Saved $savedCount allocation(s) successfully';
        if (errorCount > 0) {
          successMessage += '\n⚠️ $errorCount failed:';
          for (var msg in errorMessages.take(3)) {
            successMessage += '\n   • $msg';
          }
          if (errorMessages.length > 3) {
            successMessage += '\n   • And ${errorMessages.length - 3} more...';
          }
        }
        _showSnackBar(
          successMessage,
          errorCount > 0 ? warningColor : successColor,
        );

        await _fetchWagesData();
      } else {
        String errorMessage = '❌ Failed to save allocations:\n';
        for (var msg in errorMessages.take(5)) {
          errorMessage += '• $msg\n';
        }
        _showSnackBar(errorMessage, dangerColor);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      _showSnackBar('Error saving: $e', dangerColor);
    }
  }

  Future<void> _saveAboveData() async {
    if (_selectedDates.isEmpty) {
      _showSnackBar('No dates selected to save', warningColor);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Create futures for all selected dates
      final List<Future<Map<String, dynamic>>> saveFutures = _selectedDates.map(
        (date) async {
          final attendanceItem = _filteredData.firstWhere(
            (item) => item['AttendanceDate']?.toString() == date,
            orElse: () => {},
          );

          if (attendanceItem.isEmpty) {
            return {
              'date': date,
              'success': false,
              'error': 'No attendance data',
            };
          }

          final String rotaid = attendanceItem['ROTAID']?.toString() ?? '';
          final String punchLinkId =
              attendanceItem['PunchLinkId']?.toString() ?? '';

          if (rotaid.isEmpty) {
            return {'date': date, 'success': false, 'error': 'No ROTAID found'};
          }

          try {
            final bool result = await _saveCompleteWageData(
              date,
              rotaid,
              punchLinkId,
            );
            if (result) {
              _clearAllocationUiForDate(date);
              return {'date': date, 'success': true, 'error': null};
            } else {
              return {'date': date, 'success': false, 'error': 'Save failed'};
            }
          } catch (e) {
            return {'date': date, 'success': false, 'error': e.toString()};
          }
        },
      ).toList();

      // Execute all saves in parallel
      final List<Map<String, dynamic>> results = await Future.wait(saveFutures);

      if (mounted) {
        setState(() => _isLoading = false);
      }

      int totalSaved = 0;
      int totalErrors = 0;
      List<String> savedDates = [];
      List<String> failedDates = [];

      for (var result in results) {
        final bool isSuccess = result['success'] as bool? ?? false;
        final String date = result['date'] as String? ?? '';

        if (isSuccess) {
          totalSaved++;
          savedDates.add(_formatDateForDisplay(date));
        } else {
          totalErrors++;
          failedDates.add(_formatDateForDisplay(date));
        }
      }

      if (totalSaved > 0) {
        String successMessage = '✅ Saved $totalSaved date(s) successfully';
        if (savedDates.isNotEmpty) {
          successMessage +=
              '\n📅 ${savedDates.take(3).join(', ')}${savedDates.length > 3 ? '...' : ''}';
        }
        if (totalErrors > 0) {
          successMessage +=
              '\n⚠️ $totalErrors failed: ${failedDates.take(3).join(', ')}${failedDates.length > 3 ? '...' : ''}';
        }
        _showSnackBar(
          successMessage,
          totalErrors > 0 ? warningColor : successColor,
        );

        await _fetchWagesData();
      } else {
        _showSnackBar('❌ Failed to save any data', dangerColor);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      _showSnackBar('Error saving data: $e', dangerColor);
    }
  }

  Future<bool> _saveCompleteWageData(
    String date,
    String rotaid,
    String punchLinkId,
  ) async {
    try {
      final dateTime = DateTime.parse(date);
      List<Map<String, dynamic>> allocations = [];

      // Ensure wage data exists
      if (_wageData[date] == null) {
        _wageData[date] = {
          'project': '',
          'sono': '',
          'nor': '',
          'nott': '',
          'hott': '',
          'sott': '',
          'remark': '',
          'isExisting': false,
        };
      }

      // Auto-assign hours based on attendance
      final attendanceItem = _filteredData.firstWhere(
        (item) => item['AttendanceDate']?.toString() == date,
        orElse: () => <String, dynamic>{},
      );

      if (attendanceItem.isNotEmpty) {
        _autoAssignHoursForDate(date, attendanceItem);
      }

      final data = _wageData[date];

      // Validate NOR doesn't exceed 8 for main allocation
      if (data != null) {
        double norValue = _parseFormattedNumber(data['nor']?.toString() ?? '0');
        if (norValue > 8) {
          print('⚠️ NOR cannot exceed 8 hours. Setting to 8');
          norValue = 8;
          data['nor'] = _formatTimeInput(norValue);
          if (_norControllers[date] != null) {
            _norControllers[date]!.text = _formatTimeInput(norValue);
          }
          _showSnackBar(
            'NOR cannot exceed 8 hours. Adjusted to 8',
            warningColor,
          );
        }
      }

      // Add main allocation if it has values
      if (data != null && _hasWageValues(data)) {
        final jobNo = data['project']?.toString() ?? '';
        final soNo = data['sono']?.toString() ?? '';

        if (jobNo.isNotEmpty && soNo.isNotEmpty) {
          allocations.add(
            _buildAllocationObject(
              dateTime: dateTime,
              rotaid: rotaid,
              punchLinkId: punchLinkId,
              nor: data['nor'],
              nott: data['nott'],
              hott: data['hott'],
              sott: data['sott'],
              project: jobNo,
              sono: soNo,
              remark: data['remark']?.toString() ?? '',
            ),
          );
        }
      }

      // Add additional allocations with NOR validation
      if (_additionalAllocations[date] != null) {
        for (var alloc in _additionalAllocations[date]!) {
          // Validate NOR doesn't exceed 8 for additional allocations
          double norValue = _parseFormattedNumber(
            alloc['nor']?.toString() ?? '0',
          );
          if (norValue > 8) {
            print(
              '⚠️ Additional allocation NOR cannot exceed 8 hours. Setting to 8',
            );
            norValue = 8;
            alloc['nor'] = _formatTimeInput(norValue);
            _showSnackBar(
              'Additional allocation NOR cannot exceed 8 hours. Adjusted to 8',
              warningColor,
            );
          }

          if (_hasWageValues(alloc)) {
            final jobNo = alloc['project']?.toString() ?? '';
            final soNo = alloc['sono']?.toString() ?? '';

            if (jobNo.isNotEmpty && soNo.isNotEmpty) {
              allocations.add(
                _buildAllocationObject(
                  dateTime: dateTime,
                  rotaid: rotaid,
                  punchLinkId: punchLinkId,
                  nor: alloc['nor'],
                  nott: alloc['nott'],
                  hott: alloc['hott'],
                  sott: alloc['sott'],
                  project: jobNo,
                  sono: soNo,
                  remark: alloc['remark']?.toString() ?? '',
                ),
              );
            }
          }
        }
      }

      if (allocations.isEmpty) {
        print('⚠️ No allocations to save for $date');
        return false;
      }

      // Delete existing allocations for these SONOs
      final sonos = allocations.map((a) => a['soNo'].toString()).toSet();
      for (var sono in sonos) {
        if (sono.isNotEmpty) {
          try {
            await AuthApi.deleteWagesAllocation(rotaid: rotaid, sono: sono);
            print('🗑️ Deleted existing allocation for SONO: $sono');
          } catch (e) {
            print('⚠️ Error deleting existing allocation: $e');
          }
        }
      }

      // Save all allocations
      int savedCount = 0;
      for (var allocation in allocations) {
        try {
          final result = await AuthApi.insertWagesAllocation(
            rotaid: allocation['rotaid'],
            punchLinkId: allocation['punchLinkId'],
            year: allocation['year'],
            month: allocation['month'],
            day: allocation['day'],
            nor: allocation['nor'],
            nott: allocation['nott'],
            hott: allocation['hott'],
            sott: allocation['sott'].toString(),
            mBreak: allocation['mBreak'],
            empId: allocation['empId'],
            premisesId: allocation['premisesId'],
            jobNo: allocation['jobNo'],
            soNo: allocation['soNo'],
            contractorId: allocation['contractorId'],
          );

          if (result['success']) {
            savedCount++;
            print('✅ Saved allocation for SONO: ${allocation['soNo']}');
          } else {
            print('❌ Failed to save allocation: ${result['message']}');
          }
        } catch (e) {
          print('❌ Error saving allocation: $e');
        }
      }

      return savedCount > 0;
    } catch (e) {
      print('❌ Error saving wage data for $date: $e');
      return false;
    }
  }

  Future<void> _showAllocatedHours() async {
    if (_selectedDates.isEmpty) {
      _showSnackBar('No dates selected', warningColor);
      return;
    }

    Map<String, double> allocatedHours = {};
    Map<String, double> workHours = {};
    double totalAllocated = 0;
    double totalWorkHours = 0;

    for (var date in _selectedDates) {
      double dateAllocated = _calculateTotalAllocationForDate(date);
      allocatedHours[date] = dateAllocated;
      totalAllocated += dateAllocated;

      final attendanceItem = _filteredData.firstWhere(
        (item) => item['AttendanceDate']?.toString() == date,
        orElse: () => {},
      );

      double workHrs = 0;
      if (attendanceItem.isNotEmpty) {
        workHrs = _parseFormattedNumber(
          attendanceItem['TotalHoursWorked']?.toString() ?? '0',
        );
      }
      workHours[date] = workHrs;
      totalWorkHours += workHrs;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.access_time, color: accentGold, size: 28),
            const SizedBox(width: 12),
            Text(
              'Allocated Hours Summary',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: Container(
          width: 500,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.6,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [primaryDark, primaryLight],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            'Total Allocated',
                            style: GoogleFonts.inter(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${_formatHoursAsTime(totalAllocated)} hrs',
                            style: GoogleFonts.inter(
                              color: accentGold,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 50, color: Colors.white24),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            'Total Work Hours',
                            style: GoogleFonts.inter(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${_formatHoursAsTime(totalWorkHours)} hrs',
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 50, color: Colors.white24),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            'Selected Dates',
                            style: GoogleFonts.inter(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${_selectedDates.length}',
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: successColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('Matched', style: GoogleFonts.inter(fontSize: 11)),
                    const SizedBox(width: 16),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: warningColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('Under/Over', style: GoogleFonts.inter(fontSize: 11)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Breakdown by Date:',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: borderColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: allocatedHours.keys.length,
                    itemBuilder: (context, index) {
                      final date = allocatedHours.keys.elementAt(index);
                      final allocated = allocatedHours[date]!;
                      final workHrs = workHours[date]!;
                      final difference = allocated - workHrs;
                      final isMatched = difference.abs() < 0.01;

                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          border: index < allocatedHours.length - 1
                              ? Border(bottom: BorderSide(color: borderColor))
                              : null,
                          color: isMatched
                              ? successColor.withOpacity(0.05)
                              : (allocated > 0
                                    ? warningColor.withOpacity(0.05)
                                    : null),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                _formatDateForDisplay(date),
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Alloc: ${_formatHoursAsTime(allocated)}',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: successColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'Work: ${_formatHoursAsTime(workHrs)}',
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 60,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isMatched
                                    ? successColor.withOpacity(0.1)
                                    : (allocated > 0
                                          ? warningColor.withOpacity(0.1)
                                          : Colors.grey.shade100),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                difference.abs() < 0.01
                                    ? 'Match'
                                    : (difference > 0
                                          ? '+${_formatHoursAsTime(difference)}'
                                          : _formatHoursAsTime(difference)),
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isMatched
                                      ? successColor
                                      : (difference > 0
                                            ? warningColor
                                            : dangerColor),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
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
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _exportAllocationReport(allocatedHours, workHours);
            },
            icon: Icon(Icons.download, size: 18),
            label: Text('Export', style: GoogleFonts.inter()),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryDark,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    // Use passed parameters if available
    if (widget.initialFromDate != null && widget.initialToDate != null) {
      _fromDate = widget.initialFromDate;
      _toDate = widget.initialToDate;
    } else {
      _setDefaultDateRange();
    }

    if (widget.selectedEmployee != null) {
      _selectedEmployee = widget.selectedEmployee;
      _currentEmpCd = widget.initialEmpCd ?? '';
      _currentEmpName = widget.initialEmpName ?? '';
      _currentEmpNo = widget.initialEmpNo ?? '';
      _currentDesignation = widget.initialDesignation ?? '';
      _currentDepartment = widget.initialDepartment ?? '';
      _employeeImageBytes = widget.initialImageBytes; // Add this
      _empCodeController.text = _currentEmpCd;
      _empNameController.text = _currentEmpName;
      _empSearchController.text = _currentEmpName;

      // Automatically fetch wages data
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fetchWagesData();
      });
    }
  }

  void _setDefaultDateRange() {
    final now = DateTime.now();
    _fromDate = DateTime(now.year, now.month, 1);
    _toDate = _fromDate!.add(const Duration(days: 29));
  }

  @override
  void dispose() {
    _templateRemarkController.dispose();
    _empCodeController.dispose();
    _empNameController.dispose();
    _empSearchController.dispose();
    _searchController.dispose();
    _empCodeFocusNode.dispose();
    _templateNorController.dispose();
    _templateNottController.dispose();
    _templateHottController.dispose();
    _templateSottController.dispose();
    _templateRotaidController.dispose();
    _templateProjectController.dispose();
    _templateSONOController.dispose();
    _projectSearchController.dispose();
    _debounceTimer?.cancel();
    _leftPanelScrollController.dispose(); // Add this line
    _disposeAllControllers();
    super.dispose();
  }

  void _disposeAllControllers() {
    _norControllers.forEach((date, controller) => controller.dispose());
    _nottControllers.forEach((date, controller) => controller.dispose());
    _hottControllers.forEach((date, controller) => controller.dispose());
    _sottControllers.forEach((date, controller) => controller.dispose());
    _remarkControllers.forEach((date, controller) => controller.dispose());
    _norControllers.clear();
    _nottControllers.clear();
    _hottControllers.clear();
    _sottControllers.clear();
    _remarkControllers.clear();
  }

  void _initializeWageControllers() {
    _disposeAllControllers();
    _wageData.clear();
    _additionalAllocations.clear();
    _isAddingNewRow.clear();
    _loadedAllocationDates.clear();

    for (var item in _filteredData) {
      String date = item['AttendanceDate']?.toString() ?? '';
      String dayOfWeek = item['DayOfWeek']?.toString() ?? '';
      String status = item['AttendanceStatus']?.toString() ?? '';
      double workHours = _parseFormattedNumber(
        item['TotalHoursWorked']?.toString() ?? '0',
      );

      // Check if there's any check-in/check-out data
      final hasCheckIn =
          item['CheckinTime'] != null &&
          item['CheckinTime'].toString().isNotEmpty;
      final hasCheckOut =
          item['CheckoutTime'] != null &&
          item['CheckoutTime'].toString().isNotEmpty;
      final hasAnyAttendance = hasCheckIn || hasCheckOut;

      // Friday with NO attendance data (no check-in/check-out)
      bool isFridayNoData =
          dayOfWeek.toLowerCase().trim() == 'friday' &&
          !hasAnyAttendance &&
          workHours == 0;

      if (!_wageData.containsKey(date)) {
        _wageData[date] = {
          'project': item['PROJECTID']?.toString() ?? '',
          'sono': item['SONO']?.toString() ?? '',
          'nor': '',
          'nott': '',
          'hott': '',
          'sott': '',
          'remark': '',
          'isExisting': false,
        };

        _norControllers[date] = TextEditingController();
        _nottControllers[date] = TextEditingController();
        _hottControllers[date] = TextEditingController();
        _sottControllers[date] = TextEditingController();
        _remarkControllers[date] = TextEditingController();

        _setupControllerFormatting(_norControllers[date]!);
        _setupControllerFormatting(_nottControllers[date]!);
        _setupControllerFormatting(_hottControllers[date]!);
        _setupControllerFormatting(_sottControllers[date]!);

        // Set Friday default values if no attendance data
        if (isFridayNoData) {
          print(
            '📅 Initializing Friday with no data for $date - Setting HOTT 8',
          );
          _wageData[date]!['nor'] = '0';
          _wageData[date]!['nott'] = '0';
          _wageData[date]!['hott'] = '8';
          _wageData[date]!['sott'] = '0';

          _norControllers[date]!.text = '0';
          _nottControllers[date]!.text = '0';
          _hottControllers[date]!.text = '8';
          _sottControllers[date]!.text = '0';
        }

        _norControllers[date]!.addListener(() {
          _wageData[date]!['nor'] = _norControllers[date]!.text;
          setState(() {});
        });
        _nottControllers[date]!.addListener(() {
          _wageData[date]!['nott'] = _nottControllers[date]!.text;
          setState(() {});
        });
        _hottControllers[date]!.addListener(() {
          _wageData[date]!['hott'] = _hottControllers[date]!.text;
          setState(() {});
        });
        _sottControllers[date]!.addListener(() {
          _wageData[date]!['sott'] = _sottControllers[date]!.text;
          setState(() {});
        });
        _remarkControllers[date]!.addListener(() {
          _wageData[date]!['remark'] = _remarkControllers[date]!.text;
        });

        _additionalAllocations[date] = [];
        _isAddingNewRow[date] = false;

        // Only auto-assign if not Friday with no data (already set above)
        if (!isFridayNoData) {
          _autoAssignHoursForDate(date, item);
        }
      }
    }
  }

  void _toggleDateSelection(String date) {
    final isSelecting = !_selectedDates.contains(date);

    setState(() {
      if (_selectedDates.contains(date)) {
        _selectedDates.remove(date);
      } else {
        _selectedDates.add(date);
      }
    });

    if (isSelecting) {
      _loadExistingAllocationsForDate(date);
    }
  }

  void _selectAllDates() {
    setState(() {
      if (_selectedDates.length == _filteredData.length) {
        _selectedDates.clear();
      } else {
        _selectedDates = Set.from(
          _filteredData.map((item) => item['AttendanceDate']?.toString() ?? ''),
        );
      }
    });

    // Load allocations for all selected dates in parallel
    if (_selectedDates.isNotEmpty) {
      // Create futures for all selected dates
      final List<Future<Map<String, dynamic>?>> loadFutures = _selectedDates
          .map((date) async {
            if (_loadedAllocationDates.contains(date)) return null;

            final attendanceItem = _filteredData.firstWhere(
              (item) => item['AttendanceDate']?.toString() == date,
              orElse: () => <String, dynamic>{},
            );

            if (attendanceItem.isEmpty) return null;

            final String rotaid = attendanceItem['ROTAID']?.toString() ?? '';
            if (rotaid.isEmpty) return null;

            try {
              final List<Map<String, dynamic>> records =
                  await AuthApi.getWagesAllocationByRotaId(rotaid);
              return {
                'date': date,
                'records': records,
                'attendanceItem': attendanceItem,
                'rotaid': rotaid,
              };
            } catch (e) {
              print('❌ Failed to load $date: $e');
              return null;
            }
          })
          .toList();

      // Execute all loads in parallel
      Future.wait(loadFutures)
          .then((List<Map<String, dynamic>?> results) {
            if (!mounted) return;

            setState(() {
              for (var result in results) {
                if (result == null) continue;

                final String date = result['date'] as String;
                final List<Map<String, dynamic>> records =
                    result['records'] as List<Map<String, dynamic>>;
                final Map<String, dynamic> attendanceItem =
                    result['attendanceItem'] as Map<String, dynamic>;

                _clearAllocationUiForDate(date);

                if (records.isNotEmpty) {
                  final Map<String, dynamic> first = _buildAllocationMapFromApi(
                    records.first,
                  );
                  _wageData[date]!['project'] = first['project'];
                  _wageData[date]!['sono'] = first['sono'];
                  _wageData[date]!['nor'] = first['nor'];
                  _wageData[date]!['nott'] = first['nott'];
                  _wageData[date]!['hott'] = first['hott'];
                  _wageData[date]!['sott'] = first['sott'];
                  _wageData[date]!['remark'] = first['remark'];
                  _wageData[date]!['isExisting'] = true;

                  if (_norControllers[date] != null)
                    _norControllers[date]!.text = first['nor'] as String? ?? '';
                  if (_nottControllers[date] != null)
                    _nottControllers[date]!.text =
                        first['nott'] as String? ?? '';
                  if (_hottControllers[date] != null)
                    _hottControllers[date]!.text =
                        first['hott'] as String? ?? '';
                  if (_sottControllers[date] != null)
                    _sottControllers[date]!.text =
                        first['sott'] as String? ?? '';
                  if (_remarkControllers[date] != null)
                    _remarkControllers[date]!.text =
                        first['remark'] as String? ?? '';

                  if (records.length > 1) {
                    _additionalAllocations[date] = records
                        .skip(1)
                        .map((row) => _buildAllocationMapFromApi(row))
                        .toList();
                  } else {
                    _additionalAllocations[date] = [];
                  }
                } else {
                  _copyFromScheduleRotation(date, attendanceItem);
                  _autoAssignHoursForDate(date, attendanceItem);
                  _additionalAllocations[date] = [];
                }

                _isAddingNewRow[date] = false;
                _loadedAllocationDates.add(date);
              }
            });
          })
          .catchError((e) {
            print('❌ Error loading dates in parallel: $e');
            if (mounted) {
              _showSnackBar('Failed to load allocations: $e', dangerColor);
            }
          });
    }
  }

  void _loadDateToTemplate(String date) {
    setState(() {
      _selectedTemplateDate = date;

      final data = _wageData[date];
      if (data != null) {
        _templateNorController.text = data['nor']?.toString() ?? '';
        _templateNottController.text = data['nott']?.toString() ?? '';
        _templateHottController.text = data['hott']?.toString() ?? '';
        _templateSottController.text = data['sott']?.toString() ?? '';
        _templateProjectController.text = data['project']?.toString() ?? '';
        _templateSONOController.text = data['sono']?.toString() ?? '';
        _templateRemarkController.text = data['remark']?.toString() ?? '';
      }

      final attendanceItem = _filteredData.firstWhere(
        (item) => item['AttendanceDate']?.toString() == date,
        orElse: () => {},
      );
      if (attendanceItem.isNotEmpty) {
        _templateRotaidController.text =
            attendanceItem['ROTAID']?.toString() ?? '';
      }
    });

    _showSnackBar('Loaded from ${_formatDateForDisplay(date)}', successColor);
  }

  void _copyToSelectedDates() {
    if (_selectedDates.isEmpty) {
      _showSnackBar('Please select at least one date to copy to', warningColor);
      return;
    }

    final nor = _templateNorController.text.trim();
    final nott = _templateNottController.text.trim();
    final hott = _templateHottController.text.trim();
    final sott = _templateSottController.text.trim();
    final project = _templateProjectController.text.trim();
    final sono = _templateSONOController.text.trim();
    final remark = _templateRemarkController.text.trim();

    if (nor.isEmpty &&
        nott.isEmpty &&
        hott.isEmpty &&
        sott.isEmpty &&
        project.isEmpty &&
        sono.isEmpty &&
        remark.isEmpty) {
      _showSnackBar('Please enter values to copy', warningColor);
      return;
    }

    setState(() {
      for (var date in _selectedDates) {
        if (date == _selectedTemplateDate) continue;

        if (!_wageData.containsKey(date)) {
          _wageData[date] = {
            'project': '',
            'sono': '',
            'nor': '',
            'nott': '',
            'hott': '',
            'sott': '',
            'remark': '',
            'isExisting': false,
          };
        }

        final data = _wageData[date];
        if (data != null) {
          // Copy project and sono
          if (project.isNotEmpty) data['project'] = project;
          if (sono.isNotEmpty) data['sono'] = sono;

          // Copy wage values with NOR validation (max 8 hours)
          if (nor.isNotEmpty) {
            var norValue = _parseFormattedNumber(nor);
            if (norValue > 8) {
              norValue = 8;
              _showSnackBar(
                'NOR cannot exceed 8 hours. Adjusted to 8 for $_formatDateForDisplay(date)',
                warningColor,
              );
            }
            final formattedNor = _formatTimeInput(norValue);
            data['nor'] = formattedNor;
            _ensureControllerExists(date, 'nor', formattedNor);
          }
          if (nott.isNotEmpty) {
            final formattedNott = _formatTimeInput(_parseFormattedNumber(nott));
            data['nott'] = formattedNott;
            _ensureControllerExists(date, 'nott', formattedNott);
          }
          if (hott.isNotEmpty) {
            final formattedHott = _formatTimeInput(_parseFormattedNumber(hott));
            data['hott'] = formattedHott;
            _ensureControllerExists(date, 'hott', formattedHott);
          }
          if (sott.isNotEmpty) {
            final formattedSott = _formatTimeInput(_parseFormattedNumber(sott));
            data['sott'] = formattedSott;
            _ensureControllerExists(date, 'sott', formattedSott);
          }
          if (remark.isNotEmpty) {
            data['remark'] = remark;
            _ensureControllerExists(date, 'remark', remark);
          }
        }
      }
    });

    _showSnackBar(
      'Copied to ${_selectedDates.length} selected date(s)',
      successColor,
    );
  }

  // Helper method to ensure controllers exist
  void _ensureControllerExists(String date, String type, String value) {
    switch (type) {
      case 'nor':
        if (_norControllers[date] == null) {
          _norControllers[date] = TextEditingController(text: value);
          _setupControllerFormatting(_norControllers[date]!);
          _norControllers[date]!.addListener(() {
            if (_wageData.containsKey(date)) {
              _wageData[date]!['nor'] = _norControllers[date]!.text;
              setState(() {});
            }
          });
        } else {
          _norControllers[date]!.text = value;
        }
        break;
      case 'nott':
        if (_nottControllers[date] == null) {
          _nottControllers[date] = TextEditingController(text: value);
          _setupControllerFormatting(_nottControllers[date]!);
          _nottControllers[date]!.addListener(() {
            if (_wageData.containsKey(date)) {
              _wageData[date]!['nott'] = _nottControllers[date]!.text;
              setState(() {});
            }
          });
        } else {
          _nottControllers[date]!.text = value;
        }
        break;
      case 'hott':
        if (_hottControllers[date] == null) {
          _hottControllers[date] = TextEditingController(text: value);
          _setupControllerFormatting(_hottControllers[date]!);
          _hottControllers[date]!.addListener(() {
            if (_wageData.containsKey(date)) {
              _wageData[date]!['hott'] = _hottControllers[date]!.text;
              setState(() {});
            }
          });
        } else {
          _hottControllers[date]!.text = value;
        }
        break;
      case 'sott':
        if (_sottControllers[date] == null) {
          _sottControllers[date] = TextEditingController(text: value);
          _setupControllerFormatting(_sottControllers[date]!);
          _sottControllers[date]!.addListener(() {
            if (_wageData.containsKey(date)) {
              _wageData[date]!['sott'] = _sottControllers[date]!.text;
              setState(() {});
            }
          });
        } else {
          _sottControllers[date]!.text = value;
        }
        break;
      case 'remark':
        if (_remarkControllers[date] == null) {
          _remarkControllers[date] = TextEditingController(text: value);
          _remarkControllers[date]!.addListener(() {
            if (_wageData.containsKey(date)) {
              _wageData[date]!['remark'] = _remarkControllers[date]!.text;
            }
          });
        } else {
          _remarkControllers[date]!.text = value;
        }
        break;
    }
  }

  void _clearTemplate() {
    setState(() {
      _selectedTemplateDate = null;
      _templateNorController.clear();
      _templateNottController.clear();
      _templateHottController.clear();
      _templateSottController.clear();
      _templateRotaidController.clear();
      _templateProjectController.clear();
      _templateSONOController.clear();
      _templateRemarkController.clear();
    });
  }

  Future<void> _searchEmployee() async {
    String query = _empSearchController.text.trim();

    if (query.isEmpty) {
      _showSnackBar('Please enter employee name to search', warningColor);
      return;
    }

    if (query.length < 2) {
      _showSnackBar('Please enter at least 2 characters', warningColor);
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final response = await AuthApi.searchEmployeeByName(query);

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
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.6,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.7,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primaryDark,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.people, color: accentGold),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Select Employee',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    border: Border(bottom: BorderSide(color: borderColor)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, size: 16, color: textSecondary),
                      const SizedBox(width: 8),
                      Text(
                        '${results.length} employee(s) found',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final emp = results[index];
                      String empName = emp['empname']?.toString() ?? 'Unknown';
                      String empCd = emp['empcd']?.toString() ?? 'N/A';
                      String empNo = emp['empno']?.toString() ?? '';
                      String designation =
                          emp['designation_name']?.toString() ?? '';
                      String department =
                          emp['department_name']?.toString() ?? '';

                      return InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          _selectEmployee(emp);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            border: index < results.length - 1
                                ? Border(bottom: BorderSide(color: borderColor))
                                : null,
                            color: Colors.white,
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: accentGold.withOpacity(0.1),
                                child: Text(
                                  empName.isNotEmpty
                                      ? empName[0].toUpperCase()
                                      : '?',
                                  style: GoogleFonts.poppins(
                                    color: primaryDark,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      empName,
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      spacing: 12,
                                      runSpacing: 4,
                                      children: [
                                        _buildEmployeeInfoChip(
                                          icon: Icons.badge,
                                          label: 'Code: $empCd',
                                        ),
                                        _buildEmployeeInfoChip(
                                          icon: Icons.numbers,
                                          label: 'No: $empNo',
                                        ),
                                        if (designation.isNotEmpty)
                                          _buildEmployeeInfoChip(
                                            icon: Icons.work,
                                            label: designation,
                                          ),
                                        if (department.isNotEmpty)
                                          _buildEmployeeInfoChip(
                                            icon: Icons.business,
                                            label: department,
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: accentGold.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.arrow_forward_ios,
                                  color: accentGold,
                                  size: 16,
                                ),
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
        );
      },
    );
  }

  Widget _buildEmployeeInfoChip({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: accentGold),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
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

    setState(() {
      _selectedEmployee = employee;
      _currentEmpCd = empCd;
      _currentEmpName = empName;
      _currentEmpNo = empNo;
      _currentDesignation = designation;
      _empCodeController.text = empCd;
      _empNameController.text = empName;
      _empSearchController.text = empName;
      _allData = [];
      _filteredData = [];
      _hasSearched = false;
      _selectedProject = null;
      _searchController.clear();
      _errorMessage = null;
      _selectedDates.clear();
      _clearTemplate();
    });

    _empCodeFocusNode.unfocus();

    _showSnackBar('Employee selected: $empName (Code: $empCd)', successColor);
  }

  Future<void> _fetchWagesData() async {
    if (_currentEmpCd.isEmpty) {
      _showSnackBar('Please select an employee first', warningColor);
      return;
    }

    if (_fromDate == null || _toDate == null) {
      _showSnackBar('Please select date range', warningColor);
      return;
    }

    setState(() {
      _isLoading = true;
      _hasSearched = true;
      _errorMessage = null;
      _selectedDates.clear();
    });

    try {
      final fromDate = DateFormat('yyyy-MM-dd').format(_fromDate!);
      final toDate = DateFormat('yyyy-MM-dd').format(_toDate!);

      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      final response = await dio.get(
        'https://ifayacapi.theworkpc.com/api/reports/empYacAttReport/$_currentEmpCd/$fromDate/$toDate',
      );

      if (response.statusCode == 200 && response.data != null) {
        List<dynamic> records = [];

        if (response.data is List) {
          records = response.data;
        } else if (response.data['recordsets'] != null &&
            response.data['recordsets'].isNotEmpty) {
          records = response.data['recordsets'][0] ?? [];
        }

        setState(() {
          _allData = records.map((item) {
            final map = Map<String, dynamic>.from(item);
            map.forEach((key, value) {
              if (value is String && key == 'TotalHoursWorked') {
                map[key] = double.tryParse(value) ?? 0.0;
              }
            });
            return map;
          }).toList();
          _filteredData = List.from(_allData);

          _availableProjects = _allData
              .where(
                (e) =>
                    e['PROJECTID'] != null &&
                    e['PROJECTID'].toString().isNotEmpty,
              )
              .map((e) => e['PROJECTID'].toString())
              .toSet();

          _initializeWageControllers();
          _isLoading = false;
        });
      } else {
        setState(() {
          _allData = [];
          _filteredData = [];
          _errorMessage =
              'No data found for this employee in the selected date range';
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Get Wages Error: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load wages data: $e';
      });
    }
  }

  void _filterData(String query) {
    if (_allData.isEmpty) return;

    setState(() {
      _filteredData = _allData.where((item) {
        final projectId = item['PROJECTID']?.toString().toLowerCase() ?? '';
        final sono = item['SONO']?.toString().toLowerCase() ?? '';
        final name = item['Name']?.toString().toLowerCase() ?? '';

        final matchesSearch =
            query.isEmpty ||
            projectId.contains(query.toLowerCase()) ||
            sono.contains(query.toLowerCase()) ||
            name.contains(query.toLowerCase());

        final matchesProject =
            _selectedProject == null ||
            item['PROJECTID']?.toString() == _selectedProject;

        return matchesSearch && matchesProject;
      }).toList();

      _selectedDates.clear();
    });
  }

  String _formatDateForDisplay(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  String _formatTimeShort(String? dateTimeString) {
    if (dateTimeString == null) return 'N/A';
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return DateFormat('HH:mm').format(dateTime);
    } catch (e) {
      return 'N/A';
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'worked':
      case 'present':
        return Colors.green;
      case 'public holiday':
        return Colors.purple;
      case 'absent':
        return Colors.red;
      case 'leave':
      case 'sick leave':
        return Colors.orange;
      case 'weekend':
        return Colors.blueGrey;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'worked':
        return Icons.check_circle_outline;
      case 'public holiday':
        return Icons.festival_outlined;
      case 'absent':
        return Icons.cancel_outlined;
      case 'leave':
        return Icons.time_to_leave_outlined;
      default:
        return Icons.help_outline;
    }
  }

  Widget _buildStatusChipCompact(String status) {
    final color = _getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getStatusIcon(status), size: 10, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              status.toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _addNewAllocationRow(String date) {
    if (_isAddingNewRow[date]!) {
      _showSnackBar(
        'Please save or cancel the current new row first',
        warningColor,
      );
      return;
    }

    setState(() {
      _isAddingNewRow[date] = true;
      _additionalAllocations[date]!.add({
        'project': '',
        'sono': '',
        'nor': '',
        'nott': '',
        'hott': '',
        'sott': '',
        'remark': '',
        'isNew': true,
        'jobs': <dynamic>[],
        'isLoadingJobs': false,
        'jobsLoadedForProject': '',
      });
    });

    // Auto-scroll to this date in the left panel
    _autoScrollToDate(date);

    // Also scroll the table horizontally if needed to show the new row
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Optional: Scroll the table to show the new row
      // You can add a scroll controller for the table as well
    });
  }

  void _saveNewAllocation(String date, int index) {
    setState(() {
      if (_additionalAllocations[date] != null &&
          index < _additionalAllocations[date]!.length) {
        _additionalAllocations[date]![index]['isNew'] = false;
        _isAddingNewRow[date] = false;
      }
    });

    _showSnackBar(
      'New job allocation added for ${_formatDateForDisplay(date)}',
      successColor,
    );
  }

  void _cancelNewAllocation(String date) {
    setState(() {
      if (_additionalAllocations[date]!.isNotEmpty &&
          _additionalAllocations[date]!.last['isNew'] == true) {
        _additionalAllocations[date]!.removeLast();
      }
      _isAddingNewRow[date] = false;
    });
  }

  void _deleteAdditionalAllocation(String date, int index) {
    setState(() {
      _additionalAllocations[date]!.removeAt(index);
      if (_additionalAllocations[date]!.isEmpty) {
        _isAddingNewRow[date] = false;
      }
    });

    _showSnackBar('Allocation removed', dangerColor);
  }

  double _calculateTotalAllocationForDate(String date) {
    final data = _wageData[date];
    double total = 0;

    if (data != null) {
      total += _parseFormattedNumber(data['nor']?.toString() ?? '0');
      total += _parseFormattedNumber(data['nott']?.toString() ?? '0');
      total += _parseFormattedNumber(data['hott']?.toString() ?? '0');
      total += _parseFormattedNumber(data['sott']?.toString() ?? '0');
    }

    if (_additionalAllocations[date] != null) {
      for (var alloc in _additionalAllocations[date]!) {
        total += _parseFormattedNumber(alloc['nor']?.toString() ?? '0');
        total += _parseFormattedNumber(alloc['nott']?.toString() ?? '0');
        total += _parseFormattedNumber(alloc['hott']?.toString() ?? '0');
        total += _parseFormattedNumber(alloc['sott']?.toString() ?? '0');
      }
    }

    return total;
  }

  double _calculateAllocationTotal(Map<String, dynamic> allocation) {
    double nor = _parseFormattedNumber(allocation['nor']?.toString() ?? '0');
    double nott = _parseFormattedNumber(allocation['nott']?.toString() ?? '0');
    double hott = _parseFormattedNumber(allocation['hott']?.toString() ?? '0');
    double sott = _parseFormattedNumber(allocation['sott']?.toString() ?? '0');
    return nor + nott + hott + sott;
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
              title: Row(
                children: [
                  Icon(Icons.date_range, color: accentGold),
                  const SizedBox(width: 8),
                  Text(
                    'Select Date Range',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: MediaQuery.of(context).size.width * 0.8,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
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
                                        size: 18,
                                        color: primaryDark,
                                      ),
                                      border: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 12,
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
                              const SizedBox(width: 8),
                              IconButton(
                                icon: Icon(
                                  Icons.calendar_today,
                                  color: primaryDark,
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
                      margin: const EdgeInsets.only(bottom: 16),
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
                                        size: 18,
                                        color: primaryDark,
                                      ),
                                      border: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 12,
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
                              const SizedBox(width: 8),
                              IconButton(
                                icon: Icon(
                                  Icons.calendar_today,
                                  color: primaryDark,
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
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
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
                              _buildQuickSelectButton('Current Week', () {
                                final now = DateTime.now();
                                final startOfWeek = now.subtract(
                                  Duration(days: now.weekday - 1),
                                );
                                final endOfWeek = startOfWeek.add(
                                  const Duration(days: 6),
                                );
                                setStateDialog(() {
                                  tempStartDate = startOfWeek;
                                  tempEndDate = endOfWeek;
                                  startDateController.text = DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(startOfWeek);
                                  endDateController.text = DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(endOfWeek);
                                });
                              }),
                              _buildQuickSelectButton('Last 7 Days', () {
                                final end = DateTime.now();
                                final start = end.subtract(
                                  const Duration(days: 6),
                                );
                                setStateDialog(() {
                                  tempStartDate = start;
                                  tempEndDate = end;
                                  startDateController.text = DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(start);
                                  endDateController.text = DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(end);
                                });
                              }),
                              _buildQuickSelectButton('Last 30 Days', () {
                                final end = DateTime.now();
                                final start = end.subtract(
                                  const Duration(days: 29),
                                );
                                setStateDialog(() {
                                  tempStartDate = start;
                                  tempEndDate = end;
                                  startDateController.text = DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(start);
                                  endDateController.text = DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(end);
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
                      color: textSecondary,
                      fontWeight: FontWeight.w500,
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
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Apply',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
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

  Widget _buildApplyValueChip(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: primaryDark.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label:',
            style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: GoogleFonts.inter(fontSize: 13, color: primaryDark),
          ),
        ],
      ),
    );
  }

  void _exportAllocationReport(
    Map<String, double> allocatedHours,
    Map<String, double> workHours,
  ) {
    _showSnackBar('Export feature coming soon!', warningColor);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          _buildAppBar(),
          Expanded(child: _buildMainContent()),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    _calculateSummary();

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [primaryDark, primaryLight],
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
                ),
                Hero(
                  tag: 'companyLogo',
                  child: Image.asset(
                    'assets/YateemLogo.png',
                    height: 40,
                    width: 40,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 40,
                      width: 40,
                      color: Colors.white,
                      child: Icon(Icons.business, color: primaryDark),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YATEEM AIR CONDITIONING WLL',
                      style: GoogleFonts.archivoBlack(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Wages Allocation',
                      style: GoogleFonts.poppins(
                        color: accentGoldLight,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Employee info section - Beautiful Container
                if (_selectedEmployee != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withOpacity(0.15),
                          Colors.white.withOpacity(0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: accentGold.withOpacity(0.4),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Avatar with gradient
                        // Employee Avatar - With circular border and image support
                        // In your _buildAppBar method, replace the employee avatar section with:

                        // Employee Avatar - With circular border and image support
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [accentGold, accentGoldLight],
                            ),
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: [
                              BoxShadow(
                                color: accentGold.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Container(
                            width: 48,
                            height: 48,
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: primaryDark,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: _getEmployeeAvatar(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Employee Details
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentEmpName,
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                // Designation Badge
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
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.work,
                                        size: 12,
                                        color: accentGold,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _currentDesignation,
                                        style: GoogleFonts.inter(
                                          color: accentGold,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),

                                // Department Badge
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
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.business_center,
                                          size: 12,
                                          color: Colors.blue.shade200,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          _currentDepartment,
                                          style: GoogleFonts.inter(
                                            color: Colors.blue.shade200,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.badge,
                                        size: 10,
                                        color: Colors.white70,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Code: $_currentEmpCd',
                                        style: GoogleFonts.inter(
                                          color: Colors.white70,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.numbers,
                                        size: 10,
                                        color: Colors.white70,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'No: $_currentEmpNo',
                                        style: GoogleFonts.inter(
                                          color: Colors.white70,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),

                        // Vertical Divider
                        Container(
                          width: 1,
                          height: 60,
                          color: Colors.white.withOpacity(0.2),
                        ),
                        const SizedBox(width: 16),

                        // Action Buttons
                        Column(
                          children: [
                            // Change Employee Button
                            InkWell(
                              onTap: _showChangeEmployeeDialog,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.switch_account,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Change',
                                      style: GoogleFonts.inter(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Reports Button
                            InkWell(
                              onTap: _navigateToReports,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.bar_chart,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Reports',
                                      style: GoogleFonts.inter(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 8),

                        // Print Button
                        InkWell(
                          onTap: _generatePdfReport,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                              ),
                            ),
                            child: Icon(
                              Icons.print,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Summary Cards Section - Balanced Size Version
          if (_hasSearched && _filteredData.isNotEmpty)
            FittedBox(
              child: Container(
                // width: MediaQuery.of(context).size.width * 1.3,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  border: Border(
                    bottom: BorderSide(color: borderColor.withOpacity(0.5)),
                  ),
                ),
                child: Row(
                  children: [
                    // Work Summary Card
                    _buildBalancedCard(
                      title: 'WORK SUMMARY',
                      color: const Color(0xFF2196F3),
                      children: [
                        _buildBalancedItem(
                          value: _totalWorkDays.toStringAsFixed(0),
                          label: 'Days',
                          color: const Color(0xFF2196F3),
                        ),
                        _buildVerticalDivider(),
                        _buildBalancedItem(
                          value: _formatHoursAsTime(_totalWorkHours),
                          label: 'Hours',
                          color: const Color(0xFF1976D2),
                        ),
                        _buildVerticalDivider(),
                        _buildBalancedItem(
                          value:
                              '${(_totalWorkHours / _totalWorkDays).toStringAsFixed(1)}',
                          label: 'Avg/Day',
                          color: const Color(0xFF00BCD4),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),

                    // Allocation Card
                    _buildBalancedCard(
                      title: 'ALLOCATION',
                      color: const Color(0xFF4CAF50),
                      children: [
                        _buildBalancedItem(
                          value: _formatHoursAsTime(_totalAllocatedHours),
                          label: 'Total',
                          color: const Color(0xFF4CAF50),
                        ),
                        _buildVerticalDivider(),
                        _buildBalancedItem(
                          value: _formatHoursAsTime(_totalNOR),
                          label: 'NOR',
                          color: const Color(0xFF1565C0),
                        ),
                        _buildVerticalDivider(),
                        _buildBalancedItem(
                          value: _formatHoursAsTime(_totalNOTT),
                          label: 'NOTT',
                          color: const Color(0xFFEF6C00),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),

                    // Overtime Card
                    _buildBalancedCard(
                      title: 'OVERTIME',
                      color: const Color(0xFFFF9800),
                      children: [
                        _buildBalancedItem(
                          value: _formatHoursAsTime(_totalHOTT),
                          label: 'HOTT',
                          color: const Color(0xFFC62828),
                        ),
                        _buildVerticalDivider(),
                        _buildBalancedItem(
                          value: _formatHoursAsTime(_totalSOTT),
                          label: 'SOTT',
                          color: const Color(0xFF6A1B9A),
                        ),
                        _buildVerticalDivider(),
                        _buildBalancedItem(
                          value: _calculateOTPercentage(),
                          label: 'OT%',
                          color: const Color(0xFFFF6B35),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),

                    // Leave & Holiday Card
                    _buildBalancedCard(
                      title: 'LEAVE & HOLIDAY',
                      color: const Color(0xFF9C27B0),
                      children: [
                        _buildBalancedItem(
                          value: _calculateTotalLeaves().toString(),
                          label: 'Leaves',
                          color: const Color(0xFF9C27B0),
                        ),
                        _buildVerticalDivider(),
                        _buildBalancedItem(
                          value: _calculateTotalHolidays().toString(),
                          label: 'Holidays',
                          color: const Color(0xFFE91E63),
                        ),
                        _buildVerticalDivider(),
                        _buildBalancedItem(
                          value: _calculateTotalAbsents().toString(),
                          label: 'Absents',
                          color: const Color(0xFFF44336),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),

                    // Attendance Rate Card
                    _buildBalancedCard(
                      title: 'ATTENDANCE',
                      color: const Color(0xFF00BCD4),
                      children: [
                        _buildBalancedItem(
                          value: '${_calculateAttendanceRate()}%',
                          label: 'Rate',
                          color: const Color(0xFF00BCD4),
                        ),
                        _buildVerticalDivider(),
                        _buildBalancedItem(
                          value: _calculatePresentDays().toString(),
                          label: 'Present',
                          color: const Color(0xFF4CAF50),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),

                    // Performance Card
                    _buildPerformanceCard(),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDateRangeFieldsWithPicker() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'From Date',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: TextEditingController(
                        text: _fromDate != null
                            ? DateFormat('yyyy-MM-dd').format(_fromDate!)
                            : '',
                      ),
                      style: GoogleFonts.inter(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'YYYY-MM-DD',
                        hintStyle: GoogleFonts.inter(color: textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(08),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                      onChanged: (value) {
                        try {
                          if (value.length == 10) {
                            final date = DateTime.parse(value);
                            setState(() {
                              _fromDate = date;
                              if (_toDate != null &&
                                  _toDate!.isBefore(_fromDate!)) {
                                _toDate = _fromDate;
                              }
                            });
                          }
                        } catch (e) {
                          // Invalid date
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.calendar_today, color: primaryDark),
                    onPressed: () => _showDateRangePickerDialog(),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'To Date',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: TextEditingController(
                        text: _toDate != null
                            ? DateFormat('yyyy-MM-dd').format(_toDate!)
                            : '',
                      ),
                      style: GoogleFonts.inter(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'YYYY-MM-DD',
                        hintStyle: GoogleFonts.inter(color: textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(08),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                      onChanged: (value) {
                        try {
                          if (value.length == 10) {
                            final date = DateTime.parse(value);
                            setState(() {
                              _toDate = date;
                              if (_fromDate != null &&
                                  _toDate!.isBefore(_fromDate!)) {
                                _fromDate = _toDate;
                              }
                            });
                          }
                        } catch (e) {
                          // Invalid date
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.calendar_today, color: primaryDark),
                    onPressed: () => _showDateRangePickerDialog(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmployeeSearchField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Search Employee',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: _empSearchController,
          style: GoogleFonts.inter(
            color: inputText,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          onSubmitted: (_) => _searchEmployee(),
          decoration: _fieldDecoration(
            hint: 'Enter employee name (e.g., Santhosh)',
            prefixIcon: Icon(Icons.search, color: primaryDark, size: 18),
            suffixIcon: _isSearching
                ? Padding(
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: primaryDark,
                      ),
                    ),
                  )
                : (_empSearchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            size: 18,
                            color: textSecondary,
                          ),
                          onPressed: () {
                            _clearAllEmployeeData();
                          },
                        )
                      : null),
          ),
        ),
      ],
    );
  }

  Widget _buildEmployeeCodeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Employee Code',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: _empCodeController,
          readOnly: true,
          style: GoogleFonts.inter(
            color: inputText,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          decoration: _fieldDecoration(
            hint: 'Selected employee code',
            readOnly: true,
            prefixIcon: Icon(Icons.badge, color: textSecondary, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildEmployeeNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Employee Name',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: _empNameController,
          readOnly: true,
          style: GoogleFonts.inter(
            color: primaryDark,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          decoration: _fieldDecoration(
            hint: 'Selected employee name',
            readOnly: true,
            prefixIcon: Icon(
              Icons.person_outline,
              color: textSecondary,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMainContent() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LoadingAnimationWidget.staggeredDotsWave(
              size: 60,
              color: primaryDark,
            ),
            const SizedBox(height: 20),
            Text(
              'Loading wages data...',
              style: GoogleFonts.inter(color: textSecondary),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: dangerColor.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Error',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                _errorMessage!,
                style: GoogleFonts.inter(color: textSecondary),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }

    if (!_hasSearched) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: accentGold.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off,
                size: 80,
                color: accentGold.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Data to Display',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Select an employee and date range to view wages',
                style: GoogleFonts.inter(fontSize: 14, color: textSecondary),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }

    if (_filteredData.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.payments_outlined,
              size: 80,
              color: textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No wages data found',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try selecting a different date range',
              style: GoogleFonts.inter(color: textSecondary),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isSmallScreen = constraints.maxWidth < 1000;
          if (constraints.maxWidth < 600) {
            return Column(
              children: [
                Expanded(child: _buildAttendanceSummaryColumn(isSmallScreen)),
                Expanded(
                  child: _selectedDates.isEmpty
                      ? _buildNoDatesSelectedWidget()
                      : _buildWageEntryViewWithTemplate(isSmallScreen),
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(
                flex: 3,
                child: _buildAttendanceSummaryColumn(isSmallScreen),
              ),
              Expanded(
                flex: 8,
                child: _selectedDates.isEmpty
                    ? _buildNoDatesSelectedWidget()
                    : _buildWageEntryViewWithTemplate(isSmallScreen),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAttendanceSummaryColumn(bool isSmallScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildElegantHeader(),
        if (_allData.isNotEmpty && _availableProjects.isNotEmpty)
          _buildModernFilter(),
        Expanded(
          child: _leftPanelScrollController.hasClients
              ? RawScrollbar(
                  controller: _leftPanelScrollController,
                  thumbVisibility: true,
                  trackVisibility: true,
                  radius: const Radius.circular(8),
                  thickness: 10.0,
                  mainAxisMargin: 4,
                  crossAxisMargin: 4,
                  thumbColor: Colors.black87,
                  trackColor: Colors.grey.shade200,
                  child: ListView.builder(
                    controller: _leftPanelScrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _filteredData.length,
                    itemBuilder: (context, index) {
                      final item = _filteredData[index];
                      return _buildAttendanceCard(item);
                    },
                  ),
                )
              : ListView.builder(
                  controller: _leftPanelScrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  physics: const BouncingScrollPhysics(),
                  itemCount: _filteredData.length,
                  itemBuilder: (context, index) {
                    final item = _filteredData[index];
                    return _buildAttendanceCard(item);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAttendanceCard(Map<String, dynamic> item) {
    final date = item['AttendanceDate']?.toString() ?? '';
    final isSelected = _selectedDates.contains(date);
    final status = (item['AttendanceStatus']?.toString() ?? '').toUpperCase();
    final dayOfWeek = item['DayOfWeek']?.toString() ?? '';
    final double totalHours = _parseFormattedNumber(
      item['TotalHoursWorked']?.toString() ?? '0',
    );

    final bool isHoliday = _isHolidayStatus(status);
    final bool isFridayNoData =
        dayOfWeek.toLowerCase().trim() == 'friday' && totalHours == 0;
    final bool isNotWorked =
        !isHoliday && !isFridayNoData && totalHours == 0 && status != 'PRESENT';

    Color cardColor = surfaceColor;
    Color textColor = textPrimary; // Add this for text contrast

    if (isSelected) {
      cardColor = inputSelectedFill;
      textColor = textPrimary;
    } else if (isFridayNoData || isHoliday) {
      cardColor = isHoliday ? holidayRowColor : holidayStrongRowColor;
      textColor = holidayTextColor;
    } else if (isNotWorked) {
      cardColor = absentRowColor;
      textColor = absentTextColor;
    }

    Color accentColor = (isHoliday || isFridayNoData)
        ? holidayTextColor
        : (isNotWorked ? absentTextColor : accentGold);

    return Card(
      elevation: 2,
      color: cardColor, // Ensure card uses the color directly
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? accentGold : borderColor.withOpacity(0.3),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () => _toggleDateSelection(date),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  // Date Circle
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(
                        0.15,
                      ), // Increased opacity for better visibility
                      shape: BoxShape.circle,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _formatDateForDisplay(date).split('/')[0],
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            color: accentColor,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          dayOfWeek.substring(0, 3).toUpperCase(),
                          style: GoogleFonts.inter(
                            fontSize: 7,
                            color: accentColor,
                            fontWeight: FontWeight.w600, // Added bold
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['PROJECTID']?.toString() ?? 'No Project',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor, // Use dynamic text color
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'SO: ${item['SONO'] ?? 'N/A'}',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  (isHoliday || isFridayNoData || isNotWorked)
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isNotWorked
                                ? absentChipColor
                                : holidayChipColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isFridayNoData
                                ? 'FRIDAY OFF'
                                : (isNotWorked ? 'NOT WORKED' : status),
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : _buildStatusChipCompact(status),
                ],
              ),

              Divider(
                height: 12,
                thickness: 0.5,
                color: borderColor.withOpacity(0.2),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildTimeInfo('IN', _formatTimeShort(item['CheckinTime'])),
                  _buildTimeInfo('OUT', _formatTimeShort(item['CheckoutTime'])),
                  _buildTimeInfo(
                    'HRS',
                    _formatHoursAsTime(totalHours),
                    isHighlight: !isHoliday && !isFridayNoData && !isNotWorked,
                  ),
                  SizedBox(
                    height: 24,
                    width: 24,
                    child: IconButton(
                      icon: Icon(
                        Icons.copy_all_rounded,
                        size: 16,
                        color: accentColor,
                      ),
                      onPressed: () => _loadDateToTemplate(date),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeInfo(
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 9,
            color: textSecondary,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500,
            color: isHighlight ? primaryDark : textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildNoDatesSelectedWidget() {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.edit_note,
              size: 64,
              color: textSecondary.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'No Dates Selected',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Select dates from the left column to enter wages and remarks',
                style: GoogleFonts.inter(fontSize: 14, color: textSecondary),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWageEntryViewWithTemplate(bool isSmallScreen) {
    final selectedEntries = _filteredData
        .where(
          (item) => _selectedDates.contains(item['AttendanceDate']?.toString()),
        )
        .toList();

    double totalWorkHours = 0;
    for (var item in selectedEntries) {
      totalWorkHours += _parseFormattedNumber(
        item['TotalHoursWorked']?.toString() ?? '0',
      );
    }

    double totalAllocation = 0;
    for (var item in selectedEntries) {
      final date = item['AttendanceDate']?.toString() ?? '';
      totalAllocation += _calculateTotalAllocationForDate(date);
    }

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: primaryDark.withOpacity(0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            child: Row(
              children: [
                Icon(Icons.copy, color: accentGold, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Copy Allocation Template',
                  style: GoogleFonts.poppins(
                    fontSize: isSmallScreen ? 14 : 16,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: successColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_selectedDates.length} date(s) selected',
                    style: GoogleFonts.inter(
                      fontSize: isSmallScreen ? 11 : 13,
                      color: successColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: backgroundColor,
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.content_copy, size: 18, color: accentGold),
                    const SizedBox(width: 8),
                    Text(
                      'Template Values (Copy from selected date)',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isMobile = constraints.maxWidth < 600;
                    if (isMobile) {
                      return Column(
                        children: [
                          _buildTemplateROTAIDField(isSmallScreen),
                          const SizedBox(height: 8),
                          _buildTemplateProjectSearchField(isSmallScreen),
                          const SizedBox(height: 8),
                          _buildTemplateSONODropdown(isSmallScreen),
                          const SizedBox(height: 8),
                          _buildTemplateRemarkField(isSmallScreen),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              SizedBox(
                                width: (constraints.maxWidth - 24) / 2,
                                child: _buildTemplateInputField(
                                  'NOR',
                                  _templateNorController,
                                  isSmallScreen,
                                ),
                              ),
                              SizedBox(
                                width: (constraints.maxWidth - 24) / 2,
                                child: _buildTemplateInputField(
                                  'NOTT',
                                  _templateNottController,
                                  isSmallScreen,
                                ),
                              ),
                              SizedBox(
                                width: (constraints.maxWidth - 24) / 2,
                                child: _buildTemplateInputField(
                                  'HOTT',
                                  _templateHottController,
                                  isSmallScreen,
                                ),
                              ),
                              SizedBox(
                                width: (constraints.maxWidth - 24) / 2,
                                child: _buildTemplateInputField(
                                  'SOTT',
                                  _templateSottController,
                                  isSmallScreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: ElevatedButton.icon(
                                  onPressed: _copyToSelectedDates,
                                  icon: Icon(Icons.copy_all, size: 18),
                                  label: Text(
                                    'Copy to Selected',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: successColor,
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
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: _clearTemplate,
                                child: Icon(
                                  Icons.delete,
                                  color: Colors.red[800],
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              flex: 2,
                              child: _buildTemplateROTAIDField(isSmallScreen),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: _buildTemplateProjectSearchField(
                                isSmallScreen,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: _buildTemplateSONODropdown(isSmallScreen),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 1,
                              child: _buildTemplateInputField(
                                'NOR',
                                _templateNorController,
                                isSmallScreen,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 1,
                              child: _buildTemplateInputField(
                                'NOTT',
                                _templateNottController,
                                isSmallScreen,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 1,
                              child: _buildTemplateInputField(
                                'HOTT',
                                _templateHottController,
                                isSmallScreen,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 1,
                              child: _buildTemplateInputField(
                                'SOTT',
                                _templateSottController,
                                isSmallScreen,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 1,
                              child: _buildTemplateRemarkField(isSmallScreen),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 1,
                              child: ElevatedButton.icon(
                                onPressed: _copyToSelectedDates,
                                icon: Icon(Icons.copy_all, size: 18),
                                label: Text(
                                  'Copy',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: successColor,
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
                            SizedBox(width: 8),
                            InkWell(
                              onTap: _clearTemplate,
                              child: Icon(Icons.delete, color: Colors.red[800]),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          // Replace the Container with the buttons in _buildWageEntryViewWithTemplate method
          // Find this section and replace it:
          // Replace the Container in _buildWageEntryViewWithTemplate with this:
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: primaryDark.withOpacity(0.05),
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            child: Row(
              children: [
                Icon(Icons.table_chart, color: accentGold, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Wage Breakdown (Selected Dates)',
                  style: GoogleFonts.poppins(
                    fontSize: isSmallScreen ? 14 : 16,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
                const Spacer(),
                if (isSmallScreen) ...[
                  _buildMiniTotalCard(totalAllocation, totalWorkHours),
                ],
                // Small compact buttons
                _buildSmallButton(
                  label: 'Save',
                  icon: Icons.save,
                  color: primaryDark,
                  onPressed: _isLoading ? null : _saveAboveData,
                ),
                const SizedBox(width: 6),
                _buildSmallButton(
                  label: 'Hours',
                  icon: Icons.access_time,
                  color: accentGold,
                  onPressed: _isLoading ? null : _showAllocatedHours,
                ),
                const SizedBox(width: 6),
                _buildSmallButton(
                  label: 'Apply',
                  icon: Icons.calculate,
                  color: const Color(0xff4A90E2),
                  onPressed: _isLoading ? null : _applyAllocation,
                ),
                const SizedBox(width: 6),
                _buildSmallButton(
                  label: 'Save All',
                  icon: Icons.save_alt,
                  color: successColor,
                  onPressed: _isLoading ? null : _saveAppliedDates,
                ),
                const SizedBox(width: 6),
                _buildSmallButton(
                  label: 'PDF',
                  icon: Icons.download,
                  color: const Color(0xFF7C3AED),
                  onPressed: _isLoading ? null : _showDownloadOptionsDialog,
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 36,
                  child: _buildTotalWorkHoursCard(
                    isSmallScreen,
                    totalWorkHours,
                  ),
                ),
              ],
            ),
          ),

          // Add this helper method for small buttons:

          //
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availableWidth = constraints.maxWidth;
                final bool isDesktop = availableWidth >= 1200;

                double dateWidth, rotaidWidth, projectWidth, soNoWidth;
                double norWidth,
                    nottWidth,
                    hottWidth,
                    sottWidth,
                    totalWidth,
                    workHrsWidth;
                double remarksWidth, actionWidth;

                if (isDesktop) {
                  dateWidth = 130;
                  rotaidWidth = 150;
                  projectWidth = 130;
                  soNoWidth = 130;
                  norWidth = 90;
                  nottWidth = 90;
                  hottWidth = 90;
                  sottWidth = 90;
                  totalWidth = 90;
                  workHrsWidth = 90;
                  remarksWidth = 120;
                  actionWidth = 115;
                } else {
                  dateWidth = 130;
                  rotaidWidth = 130;
                  projectWidth = 100;
                  soNoWidth = 130;
                  norWidth = 55;
                  nottWidth = 55;
                  hottWidth = 55;
                  sottWidth = 55;
                  totalWidth = 55;
                  workHrsWidth = 60;
                  remarksWidth = 90;
                  actionWidth = 95;
                }

                final totalTableWidth =
                    dateWidth +
                    rotaidWidth +
                    projectWidth +
                    soNoWidth +
                    norWidth +
                    nottWidth +
                    hottWidth +
                    sottWidth +
                    totalWidth +
                    workHrsWidth +
                    remarksWidth +
                    actionWidth +
                    15;

                final needsHorizontalScroll = totalTableWidth > availableWidth;

                return Container(
                  constraints: BoxConstraints(
                    minHeight: 200,
                    maxHeight: MediaQuery.of(context).size.height * 0.6,
                  ),

                  // Inside _buildWageEntryViewWithTemplate method, replace the RawScrollbar section with:
                  child: RawScrollbar(
                    controller: _tableScrollController,
                    thumbVisibility: true,
                    trackVisibility: true,
                    radius: const Radius.circular(8),
                    thickness: 10.0,
                    mainAxisMargin: 4,
                    crossAxisMargin: 4,
                    thumbColor: Colors.black87,
                    trackColor: Colors.grey.shade200,
                    child: SingleChildScrollView(
                      controller: _tableScrollController,
                      scrollDirection: Axis.horizontal,
                      physics: needsHorizontalScroll
                          ? const BouncingScrollPhysics()
                          : const NeverScrollableScrollPhysics(),
                      child: Container(
                        width: needsHorizontalScroll ? totalTableWidth : null,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header Row
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: primaryDark,
                                  border: Border(
                                    bottom: BorderSide(
                                      color: accentGold.withOpacity(0.3),
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(width: 10),
                                    _buildHeaderCell(
                                      'Date',
                                      dateWidth,
                                      isSmallScreen,
                                    ),
                                    _buildHeaderCell(
                                      'ROTAID',
                                      rotaidWidth,
                                      isSmallScreen,
                                    ),
                                    _buildHeaderCell(
                                      'Project',
                                      projectWidth,
                                      isSmallScreen,
                                    ),
                                    _buildHeaderCell(
                                      'SO No',
                                      soNoWidth,
                                      isSmallScreen,
                                    ),
                                    _buildHeaderCell(
                                      'NOR',
                                      norWidth,
                                      isSmallScreen,
                                    ),
                                    _buildHeaderCell(
                                      'NOTT',
                                      nottWidth,
                                      isSmallScreen,
                                    ),
                                    _buildHeaderCell(
                                      'HOTT',
                                      hottWidth,
                                      isSmallScreen,
                                    ),
                                    _buildHeaderCell(
                                      'SOTT',
                                      sottWidth,
                                      isSmallScreen,
                                    ),
                                    _buildHeaderCell(
                                      'Total',
                                      totalWidth,
                                      isSmallScreen,
                                    ),
                                    _buildHeaderCell(
                                      'HRS',
                                      workHrsWidth,
                                      isSmallScreen,
                                    ),
                                    _buildHeaderCell(
                                      'Remarks',
                                      remarksWidth,
                                      isSmallScreen,
                                    ),
                                    _buildHeaderCell(
                                      'Action',
                                      actionWidth,
                                      isSmallScreen,
                                    ),
                                  ],
                                ),
                              ),
                              // Data Rows
                              ...selectedEntries.map((item) {
                                final date =
                                    item['AttendanceDate']?.toString() ?? '';
                                final rotaid =
                                    item['ROTAID']?.toString() ?? 'N/A';
                                final punchLinkId =
                                    item['PunchLinkId']?.toString() ?? '';
                                final workHours = _parseFormattedNumber(
                                  item['TotalHoursWorked']?.toString() ?? '0',
                                );
                                final totalAllocationForDate =
                                    _calculateTotalAllocationForDate(date);
                                final isMatched =
                                    (totalAllocationForDate - workHours).abs() <
                                    0.01;
                                final mainDeleteKey =
                                    '$date-main-${_wageData[date]?['sono'] ?? ''}';
                                final isDeletingMain =
                                    _deletingRows[mainDeleteKey] == true;

                                Color rowColor = Colors.white;
                                if (totalAllocationForDate > 0 && !isMatched) {
                                  rowColor = dangerColor.withOpacity(0.1);
                                } else if (isMatched &&
                                    totalAllocationForDate > 0) {
                                  rowColor = successColor.withOpacity(0.1);
                                }

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.symmetric(
                                        vertical: 2,
                                        horizontal: 4,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: rowColor,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color:
                                              !isMatched &&
                                                  totalAllocationForDate > 0
                                              ? dangerColor
                                              : (isMatched &&
                                                        totalAllocationForDate >
                                                            0
                                                    ? successColor
                                                    : borderColor),
                                          width:
                                              !isMatched &&
                                                  totalAllocationForDate > 0
                                              ? 2
                                              : 1,
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          _buildCenteredDisplayCell(
                                            value: _formatDateForDisplay(date),
                                            width: dateWidth,
                                            textColor: dateTextColor,
                                            isSmallScreen: isSmallScreen,
                                          ),
                                          _buildCenteredDisplayCell(
                                            value: rotaid,
                                            width: rotaidWidth,
                                            textColor: rotaIdTextColor,
                                            isSmallScreen: isSmallScreen,
                                          ),
                                          SizedBox(
                                            width: projectWidth,
                                            child: _buildRowProjectField(
                                              date,
                                              isSmallScreen,
                                            ),
                                          ),
                                          SizedBox(
                                            width: soNoWidth,
                                            child: _buildRowSONODropdown(
                                              date,
                                              isSmallScreen,
                                            ),
                                          ),
                                          SizedBox(
                                            width: norWidth,
                                            child:
                                                _buildCenteredTableInputField(
                                                  _norControllers[date] ??
                                                      TextEditingController(),
                                                  'NOR',
                                                  isSmallScreen,
                                                ),
                                          ),
                                          SizedBox(
                                            width: nottWidth,
                                            child:
                                                _buildCenteredTableInputField(
                                                  _nottControllers[date] ??
                                                      TextEditingController(),
                                                  'NOTT',
                                                  isSmallScreen,
                                                ),
                                          ),
                                          SizedBox(
                                            width: hottWidth,
                                            child:
                                                _buildCenteredTableInputField(
                                                  _hottControllers[date] ??
                                                      TextEditingController(),
                                                  'HOTT',
                                                  isSmallScreen,
                                                ),
                                          ),
                                          SizedBox(
                                            width: sottWidth,
                                            child:
                                                _buildCenteredTableInputField(
                                                  _sottControllers[date] ??
                                                      TextEditingController(),
                                                  'SOTT',
                                                  isSmallScreen,
                                                ),
                                          ),
                                          SizedBox(
                                            width: totalWidth,
                                            child: Text(
                                              _formatHoursAsTime(
                                                totalAllocationForDate,
                                              ),
                                              style: GoogleFonts.inter(
                                                fontSize: isSmallScreen
                                                    ? 11
                                                    : 12,
                                                fontWeight: FontWeight.bold,
                                                color: isMatched
                                                    ? successColor
                                                    : (totalAllocationForDate >
                                                              0
                                                          ? dangerColor
                                                          : totalNeutralColor),
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                          SizedBox(
                                            width: workHrsWidth,
                                            child: Text(
                                              _formatHoursAsTime(workHours),
                                              style: GoogleFonts.inter(
                                                fontSize: isSmallScreen
                                                    ? 11
                                                    : 12,
                                                fontWeight: FontWeight.w600,
                                                color: workHoursTextColor,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                          SizedBox(
                                            width: remarksWidth,
                                            child:
                                                _buildCenteredTableInputField(
                                                  _remarkControllers[date] ??
                                                      TextEditingController(),
                                                  'Remark',
                                                  isSmallScreen,
                                                ),
                                          ),
                                          SizedBox(
                                            width: actionWidth,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                GestureDetector(
                                                  onTap: () {
                                                    _addNewAllocationRow(date);
                                                  },
                                                  child: Container(
                                                    height: 28,
                                                    width: 28,
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                        0xffFFC006,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                    ),
                                                    child: const Icon(
                                                      Icons.add,
                                                      color: Colors.black,
                                                      size: 16,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                GestureDetector(
                                                  onTap: () {
                                                    _saveSingleWage(
                                                      date,
                                                      rotaid,
                                                      punchLinkId,
                                                    );
                                                  },
                                                  child: Container(
                                                    height: 28,
                                                    width: 28,
                                                    decoration: BoxDecoration(
                                                      color: successColor,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                    ),
                                                    child: const Icon(
                                                      Icons.save,
                                                      color: Colors.white,
                                                      size: 16,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                GestureDetector(
                                                  onTap:
                                                      (_wageData[date]?['isExisting'] ==
                                                              true &&
                                                          (_wageData[date]?['project']
                                                                  ?.toString()
                                                                  .isNotEmpty ==
                                                              true) &&
                                                          (_wageData[date]?['sono']
                                                                  ?.toString()
                                                                  .isNotEmpty ==
                                                              true) &&
                                                          !isDeletingMain)
                                                      ? () {
                                                          _deleteSavedAllocation(
                                                            date: date,
                                                            rotaid: rotaid,
                                                            sono:
                                                                _wageData[date]!['sono']
                                                                    .toString(),
                                                            isMainRow: true,
                                                          );
                                                        }
                                                      : null,
                                                  child: Container(
                                                    height: 28,
                                                    width: 28,
                                                    decoration: BoxDecoration(
                                                      color: isDeletingMain
                                                          ? Colors.grey
                                                          : ((_wageData[date]?['isExisting'] ==
                                                                        true &&
                                                                    (_wageData[date]?['project']
                                                                            ?.toString()
                                                                            .isNotEmpty ==
                                                                        true) &&
                                                                    (_wageData[date]?['sono']
                                                                            ?.toString()
                                                                            .isNotEmpty ==
                                                                        true))
                                                                ? dangerColor
                                                                : Colors
                                                                      .grey
                                                                      .shade300),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                    ),
                                                    child: isDeletingMain
                                                        ? const Padding(
                                                            padding:
                                                                EdgeInsets.all(
                                                                  6,
                                                                ),
                                                            child:
                                                                CircularProgressIndicator(
                                                                  strokeWidth:
                                                                      2,
                                                                  color: Colors
                                                                      .white,
                                                                ),
                                                          )
                                                        : const Icon(
                                                            Icons.delete,
                                                            color: Colors.white,
                                                            size: 16,
                                                          ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (_additionalAllocations[date] != null &&
                                        _additionalAllocations[date]!
                                            .isNotEmpty)
                                      ..._additionalAllocations[date]!
                                          .asMap()
                                          .entries
                                          .map((entry) {
                                            final allocIndex = entry.key;
                                            final allocation = entry.value;
                                            return _buildAdditionalAllocationRowResponsive(
                                              date,
                                              allocIndex,
                                              allocation,
                                              isSmallScreen,
                                              dateWidth,
                                              rotaidWidth,
                                              projectWidth,
                                              soNoWidth,
                                              norWidth,
                                              nottWidth,
                                              hottWidth,
                                              sottWidth,
                                              totalWidth,
                                              workHrsWidth,
                                              remarksWidth,
                                              actionWidth,
                                            );
                                          }),
                                  ],
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // In the Container with padding at the bottom of _buildWageEntryViewWithTemplate method,
          // add this button with the others:
          const SizedBox(),
        ],
      ),
    );
  }

  // --- Helper Widgets (to be added as per your original code) ---

  bool _isHolidayStatus(String? status) {
    final value = status?.toString().trim().toLowerCase() ?? '';
    return value == 'holiday' ||
        value == 'public holiday' ||
        value == 'publicholiday' ||
        value == 'weekoff' ||
        value ==
            'friday'; // Add this if "Friday" is considered a holiday in your system
  }

  Widget _buildElegantHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primaryDark.withOpacity(0.03),
        border: Border(bottom: BorderSide(color: borderColor.withOpacity(0.5))),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Attendance Summary',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              Text(
                'Select dates to allocate wages',
                style: GoogleFonts.inter(fontSize: 11, color: textSecondary),
              ),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: _selectAllDates,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _selectedDates.isEmpty
                    ? Colors.grey.shade200
                    : accentGold,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Text(
                    _selectedDates.length == _filteredData.length
                        ? 'Clear'
                        : 'Select All',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: _selectedDates.isEmpty
                          ? textSecondary
                          : Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${_selectedDates.length}',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: accentGold,
                        fontWeight: FontWeight.bold,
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

  Widget _buildModernFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(Icons.filter_list_rounded, size: 18, color: accentGold),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: borderColor),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _selectedProject,
                  hint: Text(
                    'Filter by Project',
                    style: GoogleFonts.inter(fontSize: 12),
                  ),
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: textSecondary,
                  ),
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('All Projects'),
                    ),
                    ..._availableProjects.map(
                      (p) => DropdownMenuItem(value: p, child: Text(p)),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedProject = value;
                      _filterData(_searchController.text);
                    });
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String label, double width, bool isSmallScreen) {
    Color headerColor = Colors.white;

    switch (label) {
      case 'NOR':
        headerColor = const Color(0xFF90CAF9);
        break;
      case 'NOTT':
        headerColor = const Color(0xFFFFCC80);
        break;
      case 'HOTT':
        headerColor = const Color(0xFFEF9A9A);
        break;
      case 'SOTT':
        headerColor = const Color(0xFFE1BEE7);
        break;
      case 'Total':
        headerColor = const Color(0xFFA5D6A7);
        break;
      case 'HRS':
        headerColor = const Color(0xFFFFF59D);
        break;
      default:
        headerColor = Colors.white;
    }

    return SizedBox(
      width: width,
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: isSmallScreen ? 11 : 13,
          fontWeight: FontWeight.w700,
          color: headerColor,
        ),
      ),
    );
  }

  Future<void> _saveSingleWage(
    String date,
    String rotaid,
    String punchLinkId,
  ) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final dateTime = DateTime.parse(date);
      List<Map<String, dynamic>> allocations = [];

      final attendanceItem = _filteredData.firstWhere(
        (item) => item['AttendanceDate']?.toString() == date,
        orElse: () => <String, dynamic>{},
      );

      if (attendanceItem.isNotEmpty) {
        if (_wageData[date] == null) {
          _wageData[date] = {
            'project': '',
            'sono': '',
            'nor': '',
            'nott': '',
            'hott': '',
            'sott': '',
            'remark': '',
            'isExisting': false,
          };
        }
        _autoAssignHoursForDate(date, attendanceItem);
      }

      final data = _wageData[date];

      // ✅ ADD NOR VALIDATION HERE - Right after getting data
      if (data != null) {
        // Validate NOR doesn't exceed 8 for main allocation
        double norValue = _parseFormattedNumber(data['nor']?.toString() ?? '0');
        if (norValue > 8) {
          _showSnackBar(
            'NOR cannot exceed 8 hours for ${_formatDateForDisplay(date)}',
            dangerColor,
          );
          setState(() => _isLoading = false);
          return;
        }
      }

      // Add main allocation if it has values
      if (data != null && _hasWageValues(data)) {
        final jobNo = data['project']?.toString() ?? '';
        final soNo = data['sono']?.toString() ?? '';

        if (jobNo.isNotEmpty && soNo.isNotEmpty) {
          allocations.add(
            _buildAllocationObject(
              dateTime: dateTime,
              rotaid: rotaid,
              punchLinkId: punchLinkId,
              nor: data['nor'],
              nott: data['nott'],
              hott: data['hott'],
              sott: data['sott'],
              project: jobNo,
              sono: soNo,
            ),
          );
        }
      }

      // Validate additional allocations NOR values
      if (_additionalAllocations[date] != null) {
        for (var alloc in _additionalAllocations[date]!) {
          double additionalNorValue = _parseFormattedNumber(
            alloc['nor']?.toString() ?? '0',
          );
          if (additionalNorValue > 8) {
            _showSnackBar(
              'Additional allocation NOR cannot exceed 8 hours for ${_formatDateForDisplay(date)}',
              dangerColor,
            );
            setState(() => _isLoading = false);
            return;
          }

          if ((alloc['nor']?.toString().isEmpty ?? true) &&
              (alloc['nott']?.toString().isEmpty ?? true) &&
              (alloc['hott']?.toString().isEmpty ?? true) &&
              (alloc['sott']?.toString().isEmpty ?? true)) {
            continue;
          }

          final jobNo = alloc['project']?.toString() ?? '';
          final soNo = alloc['sono']?.toString() ?? '';

          if (jobNo.isNotEmpty && soNo.isNotEmpty) {
            allocations.add(
              _buildAllocationObject(
                dateTime: dateTime,
                rotaid: rotaid,
                punchLinkId: punchLinkId,
                nor: alloc['nor'],
                nott: alloc['nott'],
                hott: alloc['hott'],
                sott: alloc['sott'],
                project: jobNo,
                sono: soNo,
              ),
            );
          }
        }
      }

      if (allocations.isEmpty) {
        _showSnackBar(
          'No wage entries to save for this date (Job No or SONO required)',
          warningColor,
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      int savedCount = 0;
      int errorCount = 0;

      final sonos = allocations.map((a) => a['soNo'].toString()).toSet();
      for (var sono in sonos) {
        if (sono.isNotEmpty) {
          try {
            await AuthApi.deleteWagesAllocation(rotaid: rotaid, sono: sono);
          } catch (e) {
            print('⚠️ Error deleting allocation: $e');
          }
        }
      }

      for (var allocation in allocations) {
        try {
          final result = await AuthApi.insertWagesAllocation(
            rotaid: allocation['rotaid'],
            punchLinkId: allocation['punchLinkId'],
            year: allocation['year'],
            month: allocation['month'],
            day: allocation['day'],
            nor: allocation['nor'],
            nott: allocation['nott'],
            hott: allocation['hott'],
            sott: allocation['sott'].toString(),
            mBreak: allocation['mBreak'],
            empId: allocation['empId'],
            premisesId: allocation['premisesId'],
            jobNo: allocation['jobNo'],
            soNo: allocation['soNo'],
            contractorId: allocation['contractorId'],
          );

          if (result['success']) {
            savedCount++;
          } else {
            errorCount++;
          }
        } catch (e) {
          errorCount++;
        }
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        String message =
            '✅ $savedCount wage entries saved for ${_formatDateForDisplay(date)}';
        if (errorCount > 0) {
          message += ' ($errorCount failed)';
        }

        _showSnackBar(message, errorCount > 0 ? warningColor : successColor);
        await _fetchWagesData();
      }
    } catch (e) {
      print('❌ Error saving wages for date $date: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showSnackBar('Error saving wages: $e', dangerColor);
      }
    }
  }

  InputDecoration _fieldDecoration({
    required String hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
    bool readOnly = false,
    bool selected = false,
    bool warning = false,
    bool error = false,
    bool dense = false,
  }) {
    Color border = inputBorder;
    Color fill = readOnly
        ? inputReadOnlyFill
        : selected
        ? inputSelectedFill
        : inputFill;

    if (error) {
      border = inputBorderError;
    } else if (warning) {
      border = inputBorderWarning;
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(
        color: inputHint,
        fontSize: dense ? 10 : 12,
        fontWeight: FontWeight.w500,
      ),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: fill,
      isDense: dense,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(dense ? 6 : 8),
        borderSide: BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(dense ? 6 : 8),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(dense ? 6 : 8),
        borderSide: BorderSide(color: inputBorderFocused, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(dense ? 6 : 8),
        borderSide: BorderSide(color: inputBorderError, width: 1.4),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(dense ? 6 : 8),
        borderSide: BorderSide(color: inputBorderError, width: 1.6),
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 8 : 10,
      ),
    );
  }

  Widget _buildTemplateROTAIDField(bool isSmallScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ROTAID',
          style: GoogleFonts.inter(
            fontSize: isSmallScreen ? 10 : 11,
            fontWeight: FontWeight.w600,
            color: textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 40,
          child: TextField(
            controller: _templateRotaidController,
            readOnly: true,
            style: GoogleFonts.inter(
              fontSize: isSmallScreen ? 12 : 13,
              fontWeight: FontWeight.w600,
              color: inputText,
            ),
            decoration: _fieldDecoration(
              hint: 'Auto-loaded from selected date',
              readOnly: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTemplateProjectSearchField(bool isSmallScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Project',
          style: GoogleFonts.inter(
            fontSize: isSmallScreen ? 10 : 11,
            fontWeight: FontWeight.w600,
            color: textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(8),
            color: surfaceColor,
          ),
          child: InkWell(
            onTap: () {
              _showTemplateProjectSearchDialog(isSmallScreen);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _templateProjectController.text.isEmpty
                          ? 'Search Project'
                          : _templateProjectController.text,
                      style: GoogleFonts.inter(
                        fontSize: isSmallScreen ? 12 : 13,
                        color: _templateProjectController.text.isEmpty
                            ? textSecondary
                            : textPrimary,
                      ),
                    ),
                  ),
                  Icon(Icons.search, size: 18, color: primaryDark),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTemplateSONODropdown(bool isSmallScreen) {
    final projectId = _templateProjectController.text.trim();

    return FutureBuilder<List<dynamic>>(
      key: ValueKey('template_future_$projectId'),
      future: projectId.isNotEmpty
          ? _loadJobsForProject(projectId)
          : Future.value([]),
      builder: (context, snapshot) {
        final jobs = snapshot.data ?? [];
        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        final currentSONO = _templateSONOController.text;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SONO',
              style: GoogleFonts.inter(
                fontSize: isSmallScreen ? 10 : 11,
                fontWeight: FontWeight.w600,
                color: textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              height: 40,
              decoration: BoxDecoration(
                border: Border.all(color: borderColor),
                borderRadius: BorderRadius.circular(8),
                color: surfaceColor,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: isLoading
                    ? Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: primaryDark,
                          ),
                        ),
                      )
                    : DropdownButton<String>(
                        value:
                            jobs.any(
                                  (job) =>
                                      job['sono']?.toString() == currentSONO,
                                ) &&
                                currentSONO.isNotEmpty
                            ? currentSONO
                            : null,
                        isExpanded: true,
                        underline: const SizedBox(),
                        style: GoogleFonts.inter(
                          fontSize: isSmallScreen ? 12 : 13,
                          color: textPrimary,
                        ),
                        hint: Text(
                          projectId.isEmpty
                              ? 'Select project first'
                              : (jobs.isEmpty
                                    ? 'No jobs available'
                                    : 'Select SONO'),
                          style: GoogleFonts.inter(
                            fontSize: isSmallScreen ? 10 : 11,
                            color: projectId.isEmpty
                                ? textSecondary
                                : (jobs.isEmpty ? dangerColor : textSecondary),
                          ),
                        ),
                        items: jobs.map((job) {
                          final sono = job['sono']?.toString() ?? '';
                          return DropdownMenuItem<String>(
                            value: sono,
                            child: Text(
                              sono,
                              style: GoogleFonts.inter(
                                fontSize: isSmallScreen ? 11 : 12,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: jobs.isEmpty || projectId.isEmpty
                            ? null
                            : (value) {
                                setState(() {
                                  _templateSONOController.text = value ?? '';
                                });
                              },
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTemplateRemarkField(bool isSmallScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Remarks',
          style: GoogleFonts.inter(
            fontSize: isSmallScreen ? 10 : 11,
            fontWeight: FontWeight.w600,
            color: textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 40,
          child: TextField(
            controller: _templateRemarkController,
            style: GoogleFonts.inter(
              fontSize: isSmallScreen ? 12 : 13,
              fontWeight: FontWeight.w500,
              color: inputText,
            ),
            decoration: _fieldDecoration(
              hint: 'Enter remarks...',
              selected: _templateRemarkController.text.isNotEmpty,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTemplateInputField(
    String label,
    TextEditingController controller,
    bool isSmallScreen,
  ) {
    final isNumberField =
        label == 'NOR' || label == 'NOTT' || label == 'HOTT' || label == 'SOTT';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: isSmallScreen ? 10 : 11,
            fontWeight: FontWeight.w600,
            color: textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 40,
          child: TextField(
            controller: controller,
            keyboardType: isNumberField
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
            textAlign: isNumberField ? TextAlign.center : TextAlign.left,
            onEditingComplete: () {
              if (isNumberField) {
                final text = controller.text.trim();
                if (text.isNotEmpty) {
                  final hours = _parseFormattedNumber(text);
                  final formatted = _formatTimeInput(hours);
                  if (formatted != text) {
                    controller.text = formatted;
                  }
                }
              }
              FocusScope.of(context).unfocus();
            },
            style: GoogleFonts.inter(
              fontSize: isSmallScreen ? 12 : 13,
              fontWeight: FontWeight.w600,
              color: inputText,
            ),
            decoration: _fieldDecoration(
              hint: isNumberField ? '0.00' : '',
              selected: controller.text.isNotEmpty,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMiniTotalCard(double totalAllocation, double totalWorkHours) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: primaryDark.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Alloc: ${_formatNumber(totalAllocation)}h',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: successColor,
                ),
              ),
              Text(
                'Work: ${_formatNumber(totalWorkHours)}h',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: primaryDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotalWorkHoursCard(bool isSmallScreen, double totalWorkHours) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryDark, primaryLight],
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.access_time, color: accentGold, size: 14),
          const SizedBox(width: 6),
          Text(
            'Work:',
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
            constraints: const BoxConstraints(minWidth: 40),
            child: Text(
              _formatHoursAsTime(totalWorkHours),
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: primaryDark,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Text(
            'hrs',
            style: GoogleFonts.inter(
              fontSize: 9,
              color: accentGoldLight,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCenteredDisplayCell({
    required String value,
    required double width,
    required Color textColor,
    required bool isSmallScreen,
  }) {
    return SizedBox(
      width: width,
      child: Container(
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(6),
          color: backgroundColor,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: isSmallScreen ? 11 : 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRowProjectField(String date, bool isSmallScreen) {
    final value = _wageData[date]?['project']?.toString() ?? '';

    return InkWell(
      onTap: () {
        _showProjectSearchDialog(date, isSmallScreen);
      },
      child: IgnorePointer(
        child: TextField(
          controller: TextEditingController(text: value),
          readOnly: true,
          style: GoogleFonts.inter(
            fontSize: isSmallScreen ? 11 : 12,
            fontWeight: FontWeight.w500,
            color: value.isEmpty ? textSecondary : inputText,
          ),
          decoration: _fieldDecoration(
            hint: 'Select Project',
            selected: value.isNotEmpty,
            suffixIcon: value.isNotEmpty
                ? GestureDetector(
                    onTap: () {
                      setState(() {
                        _wageData[date]!['project'] = '';
                        _wageData[date]!['sono'] = '';
                      });
                    },
                    child: Icon(Icons.clear, size: 16, color: textSecondary),
                  )
                : Icon(Icons.search, size: 16, color: primaryDark),
            dense: true,
          ),
        ),
      ),
    );
  }

  Widget _buildRowSONODropdown(String date, bool isSmallScreen) {
    final projectId = _wageData[date]?['project'] ?? '';

    return FutureBuilder<List<dynamic>>(
      key: ValueKey('dropdown_${date}_$projectId'),
      future: projectId.isNotEmpty
          ? _loadJobsForProject(projectId)
          : Future.value([]),
      builder: (context, snapshot) {
        final jobs = snapshot.data ?? [];
        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        final currentSONO = _wageData[date]?['sono'] ?? '';

        return Container(
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(8),
            color: Colors.white,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: isLoading
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: primaryDark,
                        ),
                      ),
                    ),
                  )
                : DropdownButton<String>(
                    value:
                        jobs.any(
                              (job) => job['sono']?.toString() == currentSONO,
                            ) &&
                            currentSONO.isNotEmpty
                        ? currentSONO
                        : null,
                    isExpanded: true,
                    underline: const SizedBox(),
                    style: GoogleFonts.inter(
                      fontSize: isSmallScreen ? 11 : 12,
                      color: textPrimary,
                    ),
                    hint: Text(
                      projectId.isEmpty
                          ? 'Select project first'
                          : (jobs.isEmpty
                                ? 'No jobs available'
                                : 'Select SONO'),
                      style: GoogleFonts.inter(
                        fontSize: isSmallScreen ? 10 : 11,
                        color: projectId.isEmpty
                            ? textSecondary
                            : (jobs.isEmpty ? dangerColor : textSecondary),
                      ),
                    ),
                    items: jobs.map((job) {
                      final sono = job['sono']?.toString() ?? '';
                      return DropdownMenuItem<String>(
                        value: sono,
                        child: Text(
                          sono,
                          style: GoogleFonts.inter(
                            fontSize: isSmallScreen ? 10 : 11,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: jobs.isEmpty || projectId.isEmpty
                        ? null
                        : (value) {
                            setState(() {
                              if (_wageData[date] != null) {
                                _wageData[date]!['sono'] = value ?? '';
                              }
                            });
                          },
                  ),
          ),
        );
      },
    );
  }

  Widget _buildSONODropdownInternal(String date, bool isSmallScreen) {
    final projectId = _wageData[date]?['project'] ?? '';
    final currentSONO = _wageData[date]?['sono'] ?? '';

    // Use FutureBuilder for async data loading
    return FutureBuilder<List<dynamic>>(
      key: ValueKey('future_${date}_$projectId'),
      future: projectId.isNotEmpty
          ? _loadJobsForProject(projectId)
          : Future.value([]),
      builder: (context, snapshot) {
        final jobs = snapshot.data ?? [];
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        return Container(
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(8),
            color: Colors.white,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: isLoading
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: primaryDark,
                        ),
                      ),
                    ),
                  )
                : DropdownButton<String>(
                    value:
                        jobs.any(
                              (job) => job['sono']?.toString() == currentSONO,
                            ) &&
                            currentSONO.isNotEmpty
                        ? currentSONO
                        : null,
                    isExpanded: true,
                    underline: const SizedBox(),
                    style: GoogleFonts.inter(
                      fontSize: isSmallScreen ? 11 : 12,
                      color: textPrimary,
                    ),
                    hint: Text(
                      projectId.isEmpty
                          ? 'Select project first'
                          : (jobs.isEmpty
                                ? 'No jobs available'
                                : 'Select SONO'),
                      style: GoogleFonts.inter(
                        fontSize: isSmallScreen ? 10 : 11,
                        color: projectId.isEmpty
                            ? textSecondary
                            : (jobs.isEmpty ? dangerColor : textSecondary),
                      ),
                    ),
                    items: jobs.map((job) {
                      final sono = job['sono']?.toString() ?? '';
                      final jobName = job['jobname']?.toString() ?? sono;
                      return DropdownMenuItem<String>(
                        value: sono,
                        child: Text(
                          jobName,
                          style: GoogleFonts.inter(
                            fontSize: isSmallScreen ? 10 : 11,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: jobs.isEmpty || projectId.isEmpty
                        ? null
                        : (value) {
                            setState(() {
                              if (_wageData[date] != null) {
                                _wageData[date]!['sono'] = value ?? '';
                              }
                            });
                          },
                  ),
          ),
        );
      },
    );
  }

  Widget _buildCenteredTableInputField(
    TextEditingController controller,
    String hint,
    bool isSmallScreen,
  ) {
    Color textColor = inputText;

    switch (hint) {
      case 'NOR':
        textColor = norTextColor;
        break;
      case 'NOTT':
        textColor = nottTextColor;
        break;
      case 'HOTT':
        textColor = hottTextColor;
        break;
      case 'SOTT':
        textColor = sottTextColor;
        break;
      case 'Remark':
        textColor = remarksTextColor;
        break;
    }

    return Container(
      height: 36,
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(6),
        color: backgroundColor,
      ),
      child: TextField(
        controller: controller,
        keyboardType: hint == 'Remark'
            ? TextInputType.text
            : const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.center,
        textAlignVertical: TextAlignVertical.center,
        onChanged: (text) {
          // Allow decimal input without formatting during typing
          if (hint != 'Remark') {
            // Allow numbers, decimal point, and backspace
            final RegExp regex = RegExp(r'^\d*\.?\d*$');
            if (!regex.hasMatch(text) && text.isNotEmpty) {
              // Remove invalid characters
              final cleaned = text.replaceAll(RegExp(r'[^\d.]'), '');
              if (controller.text != cleaned) {
                controller.value = controller.value.copyWith(
                  text: cleaned,
                  selection: TextSelection.collapsed(offset: cleaned.length),
                );
              }
            }
          }
        },
        onEditingComplete: () {
          if (hint != 'Remark') {
            final text = controller.text.trim();
            if (text.isNotEmpty) {
              double value = _parseFormattedNumber(text);
              String formatted = _formatTimeInput(value);
              if (formatted != text) {
                controller.text = formatted;
              }
            }
          }
          FocusScope.of(context).unfocus();
        },
        style: GoogleFonts.inter(
          fontSize: isSmallScreen ? 11 : 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(
            fontSize: isSmallScreen ? 9 : 10,
            color: textSecondary,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 10,
          ),
        ),
      ),
    );
  }

  Widget _buildAdditionalAllocationRowResponsive(
    String date,
    int index,
    Map<String, dynamic> allocation,
    bool isSmallScreen,
    double dateWidth,
    double rotaidWidth,
    double projectWidth,
    double soNoWidth,
    double norWidth,
    double nottWidth,
    double hottWidth,
    double sottWidth,
    double totalWidth,
    double workHrsWidth,
    double remarksWidth,
    double actionWidth,
  ) {
    TextEditingController norController = TextEditingController(
      text: allocation['nor'] ?? '',
    );
    TextEditingController nottController = TextEditingController(
      text: allocation['nott'] ?? '',
    );
    TextEditingController hottController = TextEditingController(
      text: allocation['hott'] ?? '',
    );
    TextEditingController sottController = TextEditingController(
      text: allocation['sott'] ?? '',
    );
    TextEditingController remarkController = TextEditingController(
      text: allocation['remark'] ?? '',
    );
    final deleteKey = '$date-sub-$index-${allocation['sono'] ?? ''}';
    final isDeletingSub = _deletingRows[deleteKey] == true;

    norController.addListener(() {
      allocation['nor'] = norController.text;
      setState(() {});
    });
    nottController.addListener(() {
      allocation['nott'] = nottController.text;
      setState(() {});
    });
    hottController.addListener(() {
      allocation['hott'] = hottController.text;
      setState(() {});
    });
    sottController.addListener(() {
      allocation['sott'] = sottController.text;
      setState(() {});
    });
    remarkController.addListener(() {
      allocation['remark'] = remarkController.text;
      setState(() {});
    });

    final bool isNewRow = allocation['isNew'] == true;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isNewRow ? accentGold.withOpacity(0.1) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isNewRow ? accentGold : borderColor.withOpacity(0.5),
          width: isNewRow ? 1.5 : 0.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 28,
            child: Icon(
              isNewRow
                  ? Icons.add_circle_outline
                  : Icons.subdirectory_arrow_right,
              size: 14,
              color: isNewRow ? accentGold : accentGold,
            ),
          ),
          // Empty space to align with Date and ROTAID columns
          SizedBox(width: dateWidth + rotaidWidth - 28),
          SizedBox(
            width: projectWidth,
            child: _buildAdditionalProjectFieldCompact(
              date,
              allocation,
              isSmallScreen,
            ),
          ),
          SizedBox(
            width: soNoWidth,
            child: _buildAdditionalSONOFieldCompact(
              date,
              allocation,
              isSmallScreen,
            ),
          ),
          SizedBox(
            width: norWidth,
            child: _buildTableWageInputFieldCompact(
              norController,
              'NOR',
              isSmallScreen,
            ),
          ),
          SizedBox(
            width: nottWidth,
            child: _buildTableWageInputFieldCompact(
              nottController,
              'NOTT',
              isSmallScreen,
            ),
          ),
          SizedBox(
            width: hottWidth,
            child: _buildTableWageInputFieldCompact(
              hottController,
              'HOTT',
              isSmallScreen,
            ),
          ),
          SizedBox(
            width: sottWidth,
            child: _buildTableWageInputFieldCompact(
              sottController,
              'SOTT',
              isSmallScreen,
            ),
          ),
          SizedBox(
            width: totalWidth,
            child: Text(
              _formatNumber(_calculateAllocationTotal(allocation)),
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Empty space for Work Hrs column
          SizedBox(width: workHrsWidth),
          SizedBox(
            width: remarksWidth,
            child: _buildInlineEditableField(
              initialValue: allocation['remark']?.toString() ?? '',
              hint: 'Remark',
              onChanged: (value) {
                allocation['remark'] = value;
              },
            ),
          ),
          SizedBox(
            width: actionWidth,
            child: isNewRow
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => _saveNewAllocation(date, index),
                        child: Container(
                          height: 24,
                          width: 24,
                          decoration: BoxDecoration(
                            color: successColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => _cancelNewAllocation(date),
                        child: Container(
                          height: 24,
                          width: 24,
                          decoration: BoxDecoration(
                            color: dangerColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline,
                          size: 16,
                          color: dangerColor,
                        ),
                        onPressed: () =>
                            _deleteAdditionalAllocation(date, index),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      if (allocation['isExisting'] == true &&
                          (allocation['sono']?.toString().isNotEmpty == true))
                        IconButton(
                          icon: isDeletingSub
                              ? SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: dangerColor,
                                  ),
                                )
                              : Icon(
                                  Icons.cloud_off,
                                  size: 16,
                                  color: dangerColor,
                                ),
                          onPressed: isDeletingSub
                              ? null
                              : () {
                                  final attendanceItem = _filteredData
                                      .firstWhere(
                                        (item) =>
                                            item['AttendanceDate']
                                                ?.toString() ==
                                            date,
                                        orElse: () => <String, dynamic>{},
                                      );
                                  final rotaid =
                                      attendanceItem['ROTAID']?.toString() ??
                                      '';

                                  if (rotaid.isNotEmpty) {
                                    _deleteSavedAllocation(
                                      date: date,
                                      rotaid: rotaid,
                                      sono: allocation['sono'].toString(),
                                      isMainRow: false,
                                      additionalIndex: index,
                                    );
                                  }
                                },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _showTemplateProjectSearchDialog(bool isSmallScreen) {
    TextEditingController searchController = TextEditingController();
    List<dynamic> searchResults = [];
    bool isLoading = false;
    Timer? debounceTimer;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            void searchProjects(String searchTerm) {
              debounceTimer?.cancel();

              if (searchTerm.isEmpty) {
                setStateDialog(() {
                  searchResults = [];
                  isLoading = false;
                });
                return;
              }

              setStateDialog(() => isLoading = true);

              debounceTimer = Timer(const Duration(milliseconds: 300), () async {
                try {
                  final data = await AuthApi.searchProjects(searchTerm);

                  setStateDialog(() => isLoading = false);

                  if (data['recordsets'] != null &&
                      data['recordsets'].isNotEmpty &&
                      data['recordsets'][0] is List) {
                    final List<dynamic> results = data['recordsets'][0];
                    final Map<String, Map<String, dynamic>> projectMap = {};

                    for (var item in results) {
                      final projectId = item['projectid']?.toString() ?? '';
                      final jobName = item['jobname']?.toString() ?? '';
                      final sono = item['sono']?.toString() ?? '';

                      if (projectId.isNotEmpty) {
                        final searchLower = searchTerm.toLowerCase();
                        final matchesProjectId = projectId
                            .toLowerCase()
                            .contains(searchLower);
                        final matchesJobName = jobName.toLowerCase().contains(
                          searchLower,
                        );
                        final matchesSONO = sono.toLowerCase().contains(
                          searchLower,
                        );

                        if (matchesProjectId || matchesJobName || matchesSONO) {
                          if (!projectMap.containsKey(projectId)) {
                            // Initialize with count 1
                            projectMap[projectId] = {
                              'projectid': projectId,
                              'count': 1,
                              'sono': sono,
                              'jobname': jobName,
                              'matchingField': matchesProjectId
                                  ? 'project'
                                  : (matchesJobName ? 'job' : 'sono'),
                            };
                          } else {
                            // Increment count for existing project
                            final existingCount =
                                projectMap[projectId]!['count'] as int;
                            projectMap[projectId]!['count'] = existingCount + 1;
                          }
                        }
                      }
                    }

                    final List<dynamic> projectList = projectMap.values
                        .toList();
                    projectList.sort(
                      (a, b) => (a['projectid'] as String).compareTo(
                        b['projectid'] as String,
                      ),
                    );

                    print(
                      '📊 Project search found ${projectList.length} projects',
                    );
                    for (var project in projectList) {
                      print(
                        '   - ${project['projectid']}: ${project['count']} jobs',
                      );
                    }

                    setStateDialog(() {
                      searchResults = projectList;
                    });
                  } else {
                    setStateDialog(() {
                      searchResults = [];
                    });
                  }
                } catch (e) {
                  print('Error searching projects: $e');
                  setStateDialog(() {
                    searchResults = [];
                    isLoading = false;
                  });
                }
              });
            }

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                width: isSmallScreen
                    ? MediaQuery.of(context).size.width * 0.9
                    : 450,
                height: 550,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: primaryDark,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search, color: accentGold),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Search Project',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: borderColor),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: searchController,
                          autofocus: true,
                          decoration: InputDecoration(
                            hintText:
                                'Search by Project ID, Job Name, or SONO...',
                            hintStyle: GoogleFonts.inter(
                              color: textSecondary,
                              fontSize: 13,
                            ),
                            prefixIcon: Icon(Icons.search, color: primaryDark),
                            suffixIcon: isLoading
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
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                          onChanged: searchProjects,
                        ),
                      ),
                    ),
                    if (searchController.text.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Found ${searchResults.length} project(s) for "${searchController.text}"',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: searchResults.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 48,
                                    color: textSecondary.withOpacity(0.5),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    searchController.text.isEmpty
                                        ? 'Type to search projects by ID, job name, or SONO'
                                        : 'No projects found',
                                    style: GoogleFonts.inter(
                                      color: textSecondary,
                                      fontSize: 14,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  if (searchController.text.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        'Try a different keyword',
                                        style: GoogleFonts.inter(
                                          color: textSecondary.withOpacity(0.7),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              itemCount: searchResults.length,
                              itemBuilder: (context, index) {
                                final project = searchResults[index];
                                final projectId =
                                    project['projectid']?.toString() ?? '';
                                final jobCount = project['count'] ?? 0;
                                final jobName =
                                    project['jobname']?.toString() ?? '';
                                final matchingField =
                                    project['matchingField'] ?? '';

                                // Determine match indicator
                                Color matchColor = accentGold;
                                String matchText = '';
                                if (matchingField == 'project') {
                                  matchColor = const Color(0xFF4CAF50);
                                  matchText = 'Project ID';
                                } else if (matchingField == 'job') {
                                  matchColor = const Color(0xFF2196F3);
                                  matchText = 'Job Name';
                                } else if (matchingField == 'sono') {
                                  matchColor = const Color(0xFFFF9800);
                                  matchText = 'SONO';
                                }

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(color: borderColor),
                                  ),
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        _templateProjectController.text =
                                            projectId;
                                        _templateSONOController.clear();
                                        _templateRemarkController.clear();
                                      });
                                      Navigator.pop(context);
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 45,
                                            height: 45,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: [
                                                  primaryDark,
                                                  primaryLight,
                                                ],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Center(
                                              child: Text(
                                                projectId
                                                    .substring(
                                                      0,
                                                      min(2, projectId.length),
                                                    )
                                                    .toUpperCase(),
                                                style: GoogleFonts.poppins(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Text(
                                                      projectId,
                                                      style: GoogleFonts.inter(
                                                        fontSize: 15,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: textPrimary,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    if (matchText.isNotEmpty)
                                                      Container(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 6,
                                                              vertical: 2,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: matchColor
                                                              .withOpacity(0.1),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                10,
                                                              ),
                                                          border: Border.all(
                                                            color: matchColor
                                                                .withOpacity(
                                                                  0.3,
                                                                ),
                                                          ),
                                                        ),
                                                        child: Text(
                                                          matchText,
                                                          style:
                                                              GoogleFonts.inter(
                                                                fontSize: 8,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color:
                                                                    matchColor,
                                                              ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                                const SizedBox(height: 4),
                                                if (jobName.isNotEmpty)
                                                  Text(
                                                    jobName,
                                                    style: GoogleFonts.inter(
                                                      fontSize: 11,
                                                      color: textSecondary,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '$jobCount job${jobCount != 1 ? 's' : ''} available',
                                                  style: GoogleFonts.inter(
                                                    fontSize: 10,
                                                    color: accentGold,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Icon(
                                            Icons.arrow_forward_ios,
                                            size: 16,
                                            color: accentGold,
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
      },
    );
  }

  void _showProjectSearchDialog(String date, bool isSmallScreen) {
    TextEditingController searchController = TextEditingController();
    List<dynamic> searchResults = [];
    bool isLoading = false;
    Timer? debounceTimer;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            void searchProjects(String searchTerm) {
              debounceTimer?.cancel();

              if (searchTerm.isEmpty) {
                setStateDialog(() {
                  searchResults = [];
                  isLoading = false;
                });
                return;
              }

              debounceTimer = Timer(
                const Duration(milliseconds: 300),
                () async {
                  setStateDialog(() => isLoading = true);

                  try {
                    final data = await AuthApi.searchProjects(searchTerm);

                    if (data['recordsets'] != null &&
                        data['recordsets'].isNotEmpty &&
                        data['recordsets'][0] is List) {
                      final List<dynamic> results = data['recordsets'][0];
                      final Map<String, Map<String, dynamic>> projectMap = {};

                      for (var item in results) {
                        final projectId = item['projectid']?.toString() ?? '';
                        if (projectId.isNotEmpty) {
                          if (!projectMap.containsKey(projectId)) {
                            projectMap[projectId] = {
                              'projectid': projectId,
                              'count': 1,
                            };
                          } else {
                            projectMap[projectId]!['count'] =
                                (projectMap[projectId]!['count'] as int) + 1;
                          }
                        }
                      }

                      final List<dynamic> projectList = projectMap.values
                          .toList();
                      projectList.sort(
                        (a, b) => (a['projectid'] as String).compareTo(
                          b['projectid'] as String,
                        ),
                      );

                      setStateDialog(() {
                        searchResults = projectList;
                        isLoading = false;
                      });
                    } else {
                      setStateDialog(() {
                        searchResults = [];
                        isLoading = false;
                      });
                    }
                  } catch (e) {
                    print('Error searching projects: $e');
                    setStateDialog(() {
                      searchResults = [];
                      isLoading = false;
                    });
                  }
                },
              );
            }

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                width: isSmallScreen
                    ? MediaQuery.of(context).size.width * 0.9
                    : 400,
                height: 500,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: primaryDark,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.folder, color: accentGold),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Search Project',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: borderColor),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: searchController,
                          autofocus: true,
                          decoration: InputDecoration(
                            hintText: 'Enter project code...',
                            hintStyle: GoogleFonts.inter(color: textSecondary),
                            prefixIcon: Icon(Icons.search, color: primaryDark),
                            suffixIcon: isLoading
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
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                          ),
                          onChanged: searchProjects,
                        ),
                      ),
                    ),
                    Expanded(
                      child: searchResults.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 48,
                                    color: textSecondary.withOpacity(0.5),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    searchController.text.isEmpty
                                        ? 'Type to search projects'
                                        : 'No projects found',
                                    style: GoogleFonts.inter(
                                      color: textSecondary,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              itemCount: searchResults.length,
                              itemBuilder: (context, index) {
                                final project = searchResults[index];
                                final projectId =
                                    project['projectid']?.toString() ?? '';
                                final jobCount = project['count'] ?? 0;

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(color: borderColor),
                                  ),
                                  child: InkWell(
                                    // In _showProjectSearchDialog method, when a project is selected:
                                    onTap: () {
                                      setState(() {
                                        if (_wageData[date] != null) {
                                          _wageData[date]!['project'] =
                                              projectId;
                                          _wageData[date]!['sono'] =
                                              ''; // Clear SONO when project changes
                                        }
                                      });
                                      Navigator.pop(context);
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: primaryDark.withOpacity(
                                                0.1,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Center(
                                              child: Text(
                                                projectId.substring(
                                                  0,
                                                  min(2, projectId.length),
                                                ),
                                                style: GoogleFonts.poppins(
                                                  color: primaryDark,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  projectId,
                                                  style: GoogleFonts.inter(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: textPrimary,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '$jobCount job${jobCount != 1 ? 's' : ''} available',
                                                  style: GoogleFonts.inter(
                                                    fontSize: 11,
                                                    color: textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Icon(
                                            Icons.arrow_forward_ios,
                                            size: 16,
                                            color: accentGold,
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
      },
    );
  }

  Widget _buildAdditionalProjectFieldCompact(
    String date,
    Map<String, dynamic> allocation,
    bool isSmallScreen,
  ) {
    final controller = TextEditingController(text: allocation['project'] ?? '');

    return SizedBox(
      height: 32,
      child: TextField(
        controller: controller,
        readOnly: true,
        onTap: () {
          _showAdditionalProjectSearchDialogCompact(
            date,
            allocation,
            controller,
            isSmallScreen,
          );
        },
        style: GoogleFonts.inter(
          fontSize: 10,
          color: inputText,
          fontWeight: FontWeight.w500,
        ),
        decoration: _fieldDecoration(
          hint: 'Project',
          dense: true,
          selected: controller.text.isNotEmpty,
          suffixIcon: Icon(Icons.search, size: 14, color: primaryDark),
        ),
      ),
    );
  }

  void _showAdditionalProjectSearchDialogCompact(
    String date,
    Map<String, dynamic> allocation,
    TextEditingController controller,
    bool isSmallScreen,
  ) {
    TextEditingController searchController = TextEditingController();
    List<dynamic> searchResults = [];
    bool isLoading = false;
    Timer? debounceTimer;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            void searchProjects(String searchTerm) {
              debounceTimer?.cancel();

              if (searchTerm.isEmpty) {
                setStateDialog(() {
                  searchResults = [];
                  isLoading = false;
                });
                return;
              }

              debounceTimer = Timer(
                const Duration(milliseconds: 300),
                () async {
                  setStateDialog(() => isLoading = true);

                  try {
                    final data = await AuthApi.searchProjects(searchTerm);

                    if (data['recordsets'] != null &&
                        data['recordsets'].isNotEmpty &&
                        data['recordsets'][0] is List) {
                      final List<dynamic> results = data['recordsets'][0];
                      final Map<String, Map<String, dynamic>> projectMap = {};

                      for (var item in results) {
                        final projectId = item['projectid']?.toString() ?? '';
                        if (projectId.isNotEmpty) {
                          if (!projectMap.containsKey(projectId)) {
                            projectMap[projectId] = {
                              'projectid': projectId,
                              'count': 1,
                            };
                          } else {
                            projectMap[projectId]!['count'] =
                                (projectMap[projectId]!['count'] as int) + 1;
                          }
                        }
                      }

                      final List<dynamic> projectList = projectMap.values
                          .toList();
                      projectList.sort(
                        (a, b) => (a['projectid'] as String).compareTo(
                          b['projectid'] as String,
                        ),
                      );

                      setStateDialog(() {
                        searchResults = projectList;
                        isLoading = false;
                      });
                    } else {
                      setStateDialog(() {
                        searchResults = [];
                        isLoading = false;
                      });
                    }
                  } catch (e) {
                    print('Error searching projects: $e');
                    setStateDialog(() {
                      searchResults = [];
                      isLoading = false;
                    });
                  }
                },
              );
            }

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Container(
                width: isSmallScreen
                    ? MediaQuery.of(context).size.width * 0.85
                    : 350,
                height: 400,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: primaryDark,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.folder, color: accentGold, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Search Project',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 18,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: borderColor),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: TextField(
                          controller: searchController,
                          autofocus: true,
                          decoration: InputDecoration(
                            hintText: 'Enter project code...',
                            hintStyle: GoogleFonts.inter(
                              color: textSecondary,
                              fontSize: 12,
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: primaryDark,
                              size: 16,
                            ),
                            suffixIcon: isLoading
                                ? Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.5,
                                        color: primaryDark,
                                      ),
                                    ),
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 8,
                            ),
                          ),
                          onChanged: searchProjects,
                        ),
                      ),
                    ),
                    Expanded(
                      child: searchResults.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 40,
                                    color: textSecondary.withOpacity(0.5),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    searchController.text.isEmpty
                                        ? 'Type to search projects'
                                        : 'No projects found',
                                    style: GoogleFonts.inter(
                                      color: textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              itemCount: searchResults.length,
                              itemBuilder: (context, index) {
                                final project = searchResults[index];
                                final projectId =
                                    project['projectid']?.toString() ?? '';
                                final jobCount = project['count'] ?? 0;

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: BorderSide(color: borderColor),
                                  ),
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        allocation['project'] = projectId;
                                        allocation['sono'] = '';
                                        allocation['jobs'] = <dynamic>[];
                                        allocation['isLoadingJobs'] = false;
                                        allocation['jobsLoadedForProject'] = '';
                                      });

                                      Navigator.pop(context);
                                    },
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 32,
                                            height: 32,
                                            decoration: BoxDecoration(
                                              color: primaryDark.withOpacity(
                                                0.1,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Center(
                                              child: Text(
                                                projectId.substring(
                                                  0,
                                                  min(2, projectId.length),
                                                ),
                                                style: GoogleFonts.poppins(
                                                  color: primaryDark,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  projectId,
                                                  style: GoogleFonts.inter(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: textPrimary,
                                                  ),
                                                ),
                                                Text(
                                                  '$jobCount job${jobCount != 1 ? 's' : ''}',
                                                  style: GoogleFonts.inter(
                                                    fontSize: 10,
                                                    color: textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Icon(
                                            Icons.arrow_forward_ios,
                                            size: 14,
                                            color: accentGold,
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
      },
    );
  }

  Widget _buildAdditionalSONOFieldCompact(
    String date,
    Map<String, dynamic> allocation,
    bool isSmallScreen,
  ) {
    final project = allocation['project']?.toString() ?? '';
    final selectedSONO = allocation['sono']?.toString() ?? '';

    return FutureBuilder<List<dynamic>>(
      key: ValueKey('additional_future_${date}_$project'),
      future: project.isNotEmpty
          ? _loadJobsForProject(project)
          : Future.value([]),
      builder: (context, snapshot) {
        final jobs = snapshot.data ?? [];
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        return Container(
          height: 32,
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(4),
            color: Colors.white,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: isLoading
                ? Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5,
                        color: primaryDark,
                      ),
                    ),
                  )
                : DropdownButton<String>(
                    value:
                        jobs.any(
                              (job) => job['sono']?.toString() == selectedSONO,
                            ) &&
                            selectedSONO.isNotEmpty
                        ? selectedSONO
                        : null,
                    isExpanded: true,
                    underline: const SizedBox(),
                    style: GoogleFonts.inter(fontSize: 10, color: textPrimary),
                    hint: Text(
                      project.isEmpty
                          ? 'Select'
                          : jobs.isEmpty
                          ? 'No jobs'
                          : 'SONO',
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        color: textSecondary,
                      ),
                    ),
                    items: jobs.map((job) {
                      final sono = job['sono']?.toString() ?? '';
                      return DropdownMenuItem<String>(
                        value: sono,
                        child: Text(
                          sono,
                          style: GoogleFonts.inter(fontSize: 9),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: project.isEmpty || jobs.isEmpty
                        ? null
                        : (value) {
                            setState(() {
                              allocation['sono'] = value ?? '';
                            });
                          },
                  ),
          ),
        );
      },
    );
  }

  Widget _buildTableWageInputFieldCompact(
    TextEditingController controller,
    String hint,
    bool isSmallScreen,
  ) {
    Color textColor = inputText;

    switch (hint) {
      case 'NOR':
        textColor = norTextColor;
        break;
      case 'NOTT':
        textColor = nottTextColor;
        break;
      case 'HOTT':
        textColor = hottTextColor;
        break;
      case 'SOTT':
        textColor = sottTextColor;
        break;
    }

    return Container(
      height: 32,
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(4),
        color: backgroundColor,
      ),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        onEditingComplete: () {
          String text = controller.text;
          if (text.isNotEmpty) {
            double value = _parseFormattedNumber(text);
            controller.text = _formatTimeInput(value);
          }
          FocusScope.of(context).unfocus();
        },
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(fontSize: 9, color: textSecondary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 8,
          ),
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildInlineEditableField({
    required String initialValue,
    required String hint,
    required ValueChanged<String> onChanged,
    TextInputType keyboardType = TextInputType.text,
    bool center = false,
  }) {
    return SizedBox(
      height: 32,
      child: TextFormField(
        initialValue: initialValue,
        keyboardType: keyboardType,
        textAlign: center ? TextAlign.center : TextAlign.left,
        onChanged: onChanged,
        onFieldSubmitted: (value) {
          if (keyboardType == TextInputType.number) {
            final hours = _parseFormattedNumber(value);
            onChanged(_formatTimeInput(hours));
          }
        },
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: inputText,
        ),
        decoration: _fieldDecoration(
          hint: hint,
          dense: true,
          selected: initialValue.isNotEmpty,
        ),
      ),
    );
  }

  int _calculateTotalLeaves() {
    int leaves = 0;
    for (var item in _filteredData) {
      final status = item['AttendanceStatus']?.toString().toLowerCase() ?? '';
      if (status == 'leave' ||
          status == 'sick leave' ||
          status == 'casual leave') {
        leaves++;
      }
    }
    return leaves;
  }

  int _calculateTotalHolidays() {
    int holidays = 0;
    for (var item in _filteredData) {
      final status = item['AttendanceStatus']?.toString().toLowerCase() ?? '';
      if (status == 'holiday' ||
          status == 'public holiday' ||
          status == 'weekoff') {
        holidays++;
      }
    }
    return holidays;
  }

  int _calculateTotalAbsents() {
    int absents = 0;
    for (var item in _filteredData) {
      final status = item['AttendanceStatus']?.toString().toLowerCase() ?? '';
      if (status == 'absent') {
        absents++;
      }
    }
    return absents;
  }

  String _calculateMatchRate() {
    if (_totalWorkHours == 0) return '0%';
    final matchRate = (_totalAllocatedHours / _totalWorkHours) * 100;
    return '${matchRate.toStringAsFixed(1)}%';
  }

  String _calculateUtilization() {
    if (_totalWorkHours == 0) return '0%';
    final totalDays = _filteredData.length;
    final workingDays =
        totalDays - _calculateTotalHolidays() - _calculateTotalLeaves();
    if (workingDays <= 0) return '0%';
    final utilization = (workingDays / totalDays) * 100;
    return '${utilization.toStringAsFixed(1)}%';
  }

  Widget _buildSummaryCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: borderColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(children: children),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                  color: textSecondary,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _clearAllEmployeeData() {
    setState(() {
      // Clear employee search field
      _empSearchController.clear();

      // Clear employee selection
      _selectedEmployee = null;
      _currentEmpCd = '';
      _currentEmpName = '';
      _currentEmpNo = '';
      _currentDesignation = '';

      // Clear employee code and name fields
      _empCodeController.clear();
      _empNameController.clear();

      // Clear all data
      _allData = [];
      _filteredData = [];
      _hasSearched = false;
      _errorMessage = null;

      // Clear selected dates
      _selectedDates.clear();

      // Clear wage data and controllers
      _wageData.clear();
      _disposeAllControllers();
      _norControllers.clear();
      _nottControllers.clear();
      _hottControllers.clear();
      _sottControllers.clear();
      _remarkControllers.clear();

      // Clear additional allocations
      _additionalAllocations.clear();
      _isAddingNewRow.clear();
      _loadedAllocationDates.clear();
      _deletingRows.clear();

      // Clear template values
      _clearTemplate();

      // Clear project search
      _projectSearchController.clear();

      // Clear search results
      _searchController.clear();

      // Reset summary variables
      _totalWorkDays = 0;
      _totalWorkHours = 0;
      _totalAllocatedHours = 0;
      _totalNOR = 0;
      _totalNOTT = 0;
      _totalHOTT = 0;
      _totalSOTT = 0;
    });
  }

  void _autoScrollToDate(String date) {
    // Find the index of the date in filteredData
    final index = _filteredData.indexWhere(
      (item) => item['AttendanceDate']?.toString() == date,
    );

    if (index != -1) {
      // Calculate the approximate position to scroll to
      // Each card is roughly 120-140 pixels tall
      final double itemHeight = 140.0;
      final double scrollPosition = index * itemHeight;

      // Animate scroll to the position
      _leftPanelScrollController.animateTo(
        scrollPosition,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _generatePdfReport() async {
    if (_currentEmpCd.isEmpty) {
      _showSnackBar('Please select an employee first', warningColor);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await AuthApi.getWagesReport(_currentEmpCd);

      if (response['success'] &&
          response['data'] != null &&
          response['data'].isNotEmpty) {
        List<Map<String, dynamic>> wagesData = List<Map<String, dynamic>>.from(
          response['data'],
        );

        // Get date range from the data
        String fromDate = _fromDate != null
            ? DateFormat('yyyy-MM-dd').format(_fromDate!)
            : 'N/A';
        String toDate = _toDate != null
            ? DateFormat('yyyy-MM-dd').format(_toDate!)
            : 'N/A';

        await PdfReportService.generateWagesReport(
          employeeName: _currentEmpName,
          employeeCode: _currentEmpCd,
          employeeNo: _currentEmpNo,
          designation: _currentDesignation,
          wagesData: wagesData,
          fromDate: fromDate,
          toDate: toDate,
        );
      } else {
        _showSnackBar('No wages data found for this employee', warningColor);
      }
    } catch (e) {
      print('Error generating PDF: $e');
      _showSnackBar('Failed to generate report: $e', dangerColor);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Add this method to download the Excel file

  // Add this method to show download options dialog
  void _showDownloadOptionsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.download, color: accentGold),
              const SizedBox(width: 12),
              Text(
                'Download Allocation Summary',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 500,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // WAGES file option
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: borderColor),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.calendar_today,
                        color: Colors.green,
                        size: 24,
                      ),
                    ),
                    title: Text(
                      'WAGES-2026-MONTHWISE-SUMMARY.xlsx',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      'Monthly wages summary for 2026',
                      style: GoogleFonts.inter(fontSize: 12),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.download, color: Colors.green),
                      onPressed: () {
                        Navigator.pop(context);
                        _saveToDownloadsFolder(
                          'WAGES-2026-MONTHWISE-SUMMARY.xlsx',
                          'assets/WAGES-2026-MONTHWISE-SUMMARY.xlsx',
                        );
                      },
                      tooltip: 'Save to Downloads',
                    ),
                  ),
                ),
                // JOBCOSTING file option
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: borderColor),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.analytics,
                        color: Colors.blue,
                        size: 24,
                      ),
                    ),
                    title: Text(
                      'JOBCOSTING-ANALYSIS.xlsx',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      'Job costing analysis data',
                      style: GoogleFonts.inter(fontSize: 12),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.download, color: Colors.blue),
                      onPressed: () {
                        Navigator.pop(context);
                        _saveToDownloadsFolder(
                          'JOBCOSTING-ANALYSIS.xlsx',
                          'assets/JOBCOSTING-ANALYSIS.xlsx',
                        );
                      },
                      tooltip: 'Save to Downloads',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: accentGold, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Files will be saved to your Downloads folder. If a file already exists, you will be prompted to overwrite it.',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Close',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  color: textSecondary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveToDownloadsFolder(String fileName, String assetPath) async {
    try {
      // Read the asset file
      final byteData = await rootBundle.load(assetPath);
      final bytes = byteData.buffer.asUint8List();

      // Get Downloads folder path for Windows
      Directory downloadsDir;

      if (Platform.isWindows) {
        // Windows: Get the user's Downloads folder
        final userProfile =
            Platform.environment['USERPROFILE'] ?? r'C:\Users\Default';
        downloadsDir = Directory('$userProfile\\Downloads');

        // Create Downloads directory if it doesn't exist
        if (!await downloadsDir.exists()) {
          await downloadsDir.create(recursive: true);
        }
      } else if (Platform.isAndroid || Platform.isIOS) {
        // For mobile fallback
        final tempDir = await getTemporaryDirectory();
        downloadsDir = tempDir;
      } else {
        // For other platforms
        final tempDir = await getTemporaryDirectory();
        downloadsDir = tempDir;
      }

      final file = File('${downloadsDir.path}\\$fileName');

      // Check if file already exists and handle duplicate
      if (await file.exists()) {
        final shouldOverwrite = await _showOverwriteDialog(fileName);
        if (shouldOverwrite != true) {
          _showSnackBar('Save cancelled', warningColor);
          return;
        }
      }

      await file.writeAsBytes(bytes);
      _showSnackBar('✅ File saved to:\n${file.path}', successColor);

      // Optional: Open the folder containing the file
      if (Platform.isWindows) {
        await _openFolder(downloadsDir.path);
      }
    } catch (e) {
      print('Error saving to Downloads: $e');
      _showSnackBar('Failed to save: $e', dangerColor);
    }
  }

  Future<void> _openFolder(String folderPath) async {
    if (Platform.isWindows) {
      try {
        await Process.run('explorer', [folderPath]);
      } catch (e) {
        print('Could not open folder: $e');
      }
    }
  }

  Future<bool?> _showOverwriteDialog(String fileName) async {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'File Already Exists',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          content: Text(
            '$fileName already exists in Downloads folder.\nDo you want to overwrite it?',
            style: GoogleFonts.inter(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel', style: GoogleFonts.inter()),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: dangerColor),
              child: Text(
                'Overwrite',
                style: GoogleFonts.inter(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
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

  void _navigateToReports() {
    if (_currentEmpNo.isEmpty || _currentEmpCd.isEmpty) {
      _showSnackBar('Please select an employee first', warningColor);
      return;
    }

    if (_filteredData.isEmpty) {
      _showSnackBar(
        'Please load attendance data first (click Get Wages)',
        warningColor,
      );
      return;
    }

    print('📊 Navigation data:');
    print('   empNo: $_currentEmpNo'); // This is 172
    print('   empCd: $_currentEmpCd'); // This might be 146 - USE THIS FOR API!
    print('   empName: $_currentEmpName');
    print('   attendanceData length: ${_filteredData.length}');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EmployeeReportsPage(
          empId: _currentEmpCd, // CHANGE THIS - use empCd instead of empNo
          empCode: _currentEmpCd,
          empName: _currentEmpName,
          cachedAttendanceData: _filteredData,
        ),
      ),
    );
  }

  void _showChangeEmployeeDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WagesInitialPopup(
          onEmployeeSelected:
              (
                employee,
                empCd,
                empName,
                empNo,
                designation,
                department,
                fromDate,
                toDate,
                imageBytes,
              ) {
                setState(() {
                  _selectedEmployee = employee;
                  _currentEmpCd = empCd;
                  _currentEmpName = empName;
                  _currentEmpNo = empNo;
                  _currentDesignation = designation;
                  _currentDepartment = department;
                  _employeeImageBytes = imageBytes; // Store image bytes
                  _fromDate = fromDate;
                  _toDate = toDate;
                  _empCodeController.text = empCd;
                  _empNameController.text = empName;
                  _empSearchController.text = empName;

                  // Clear existing data
                  _allData = [];
                  _filteredData = [];
                  _selectedDates.clear();
                  _clearTemplate();

                  // Fetch new data
                  _fetchWagesData();
                });
              },
        ),
      ),
    );
  }

  Widget _buildEnhancedSummaryCard({
    required String title,
    required IconData icon,
    required List<Color> gradientColors,
    required List<Widget> children,
  }) {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Colors.white,
            gradientColors[0].withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: gradientColors[0].withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: gradientColors,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: gradientColors[0].withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(icon, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                  letterSpacing: 0.3,
                ),
              ),
              const Spacer(),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: gradientColors[0],
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 4,
                height: 4,
                margin: const EdgeInsets.only(left: 4),
                decoration: BoxDecoration(
                  color: gradientColors[0].withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 4,
                height: 4,
                margin: const EdgeInsets.only(left: 4),
                decoration: BoxDecoration(
                  color: gradientColors[0].withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Divider
          Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  gradientColors[0].withOpacity(0.3),
                  gradientColors[0].withOpacity(0.05),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Children
          Row(
            children: children.map((child) {
              return Expanded(child: child);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedSummaryItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.15), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: textSecondary.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEfficiencyCard() {
    double matchRate = _totalWorkHours > 0
        ? (_totalAllocatedHours / _totalWorkHours) * 100
        : 0;
    double utilization = _filteredData.isNotEmpty
        ? ((_filteredData.length -
                      _calculateTotalHolidays() -
                      _calculateTotalLeaves()) /
                  _filteredData.length) *
              100
        : 0;

    return Container(
      width: 280,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Colors.white,
            const Color(0xFF00BCD4).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00BCD4).withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: const Color(0xFF00BCD4).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF00BCD4), Color(0xFF0097A7)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00BCD4).withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(Icons.speed, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Text(
                'Performance',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  const Color(0xFF00BCD4).withOpacity(0.3),
                  const Color(0xFF00BCD4).withOpacity(0.05),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Match Rate
              _buildCircularProgressIndicator(
                value: matchRate,
                label: 'Match Rate',
                color: const Color(0xFF4CAF50),
                icon: Icons.trending_up,
              ),
              const SizedBox(width: 16),

              // Utilization
              _buildCircularProgressIndicator(
                value: utilization,
                label: 'Utilization',
                color: const Color(0xFF2196F3),
                icon: Icons.pie_chart,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCircularProgressIndicator({
    required double value,
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: CircularProgressIndicator(
                  value: value / 100,
                  strokeWidth: 6,
                  backgroundColor: color.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              Column(
                children: [
                  Icon(icon, size: 20, color: color),
                  const SizedBox(height: 4),
                  Text(
                    '${value.toStringAsFixed(1)}%',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              value >= 80
                  ? 'Excellent'
                  : (value >= 60
                        ? 'Good'
                        : (value >= 40 ? 'Average' : 'Needs Improvement')),
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactSummaryCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> items,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Row(children: items),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactSummaryItem({
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactEfficiencyCard() {
    double matchRate = _totalWorkHours > 0
        ? (_totalAllocatedHours / _totalWorkHours) * 100
        : 0;
    double utilization = _filteredData.isNotEmpty
        ? ((_filteredData.length -
                      _calculateTotalHolidays() -
                      _calculateTotalLeaves()) /
                  _filteredData.length) *
              100
        : 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF00BCD4).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.speed, size: 16, color: Color(0xFF00BCD4)),
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              _buildCompactEfficiencyItem(
                value: '${matchRate.toStringAsFixed(1)}%',
                label: 'Match',
                color: matchRate >= 80
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFFFF9800),
              ),
              const SizedBox(width: 8),
              Container(width: 1, height: 24, color: borderColor),
              const SizedBox(width: 8),
              _buildCompactEfficiencyItem(
                value: '${utilization.toStringAsFixed(1)}%',
                label: 'Util',
                color: utilization >= 80
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFFFF9800),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactEfficiencyItem({
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 9,
            fontWeight: FontWeight.w500,
            color: textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildUltraCompactItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(width: 1, height: 30, color: borderColor);
  }

  Widget _buildUltraCompactEfficiency() {
    double matchRate = _totalWorkHours > 0
        ? (_totalAllocatedHours / _totalWorkHours) * 100
        : 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Icon(
            Icons.speed,
            size: 14,
            color: matchRate >= 80
                ? const Color(0xFF4CAF50)
                : const Color(0xFFFF9800),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${matchRate.toStringAsFixed(1)}%',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: matchRate >= 80
                      ? const Color(0xFF4CAF50)
                      : const Color(0xFFFF9800),
                ),
              ),
              Text(
                'Match',
                style: GoogleFonts.inter(
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalancedCard({
    required String title,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon Container
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_getCardIcon(title), size: 24, color: color),
          ),
          const SizedBox(width: 14),

          // Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Row(children: children),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalancedItem({
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      // width: 80,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(width: 1, height: 35, color: borderColor);
  }

  Widget _buildPerformanceCard() {
    double matchRate = _totalWorkHours > 0
        ? (_totalAllocatedHours / _totalWorkHours) * 100
        : 0;
    double utilization = _filteredData.isNotEmpty
        ? ((_filteredData.length -
                      _calculateTotalHolidays() -
                      _calculateTotalLeaves()) /
                  _filteredData.length) *
              100
        : 0;

    Color matchColor = matchRate >= 80
        ? const Color(0xFF4CAF50)
        : (matchRate >= 60 ? const Color(0xFFFF9800) : const Color(0xFFF44336));

    Color utilColor = utilization >= 80
        ? const Color(0xFF4CAF50)
        : (utilization >= 60
              ? const Color(0xFFFF9800)
              : const Color(0xFFF44336));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon Container
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF00BCD4).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.speed, size: 24, color: Color(0xFF00BCD4)),
          ),
          const SizedBox(width: 14),

          // Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PERFORMANCE',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildPerformanceItem(
                    value: '${matchRate.toStringAsFixed(1)}%',
                    label: 'Match Rate',
                    color: matchColor,
                  ),
                  _buildVerticalDivider(),
                  _buildPerformanceItem(
                    value: '${utilization.toStringAsFixed(1)}%',
                    label: 'Utilization',
                    color: utilColor,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceItem({
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCardIcon(String title) {
    switch (title) {
      case 'WORK SUMMARY':
        return Icons.work_outline;
      case 'ALLOCATION':
        return Icons.assignment_turned_in;
      case 'OVERTIME':
        return Icons.timer_outlined;
      case 'LEAVE & HOLIDAY':
        return Icons.beach_access;
      default:
        return Icons.info_outline;
    }
  }

  Widget _getEmployeeAvatar() {
    if (_employeeImageBytes != null) {
      return Image.memory(
        _employeeImageBytes!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildAvatarInitials();
        },
      );
    } else {
      return _buildAvatarInitials();
    }
  }

  Widget _buildAvatarInitials() {
    String initials = '';
    if (_currentEmpName.isNotEmpty) {
      List<String> nameParts = _currentEmpName.split(' ');
      if (nameParts.length >= 2) {
        initials = '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
      } else if (_currentEmpName.isNotEmpty) {
        initials = _currentEmpName[0].toUpperCase();
      } else {
        initials = '?';
      }
    } else {
      initials = '?';
    }

    return Container(
      decoration: BoxDecoration(
        color: primaryDark,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Text(
          initials,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: accentGold,
          ),
        ),
      ),
    );
  }

  Widget _buildInitialsAvatar(String name) {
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
      decoration: BoxDecoration(
        color: primaryDark,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Text(
          initials,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: accentGold,
          ),
        ),
      ),
    );
  }

  // Calculate OT Percentage (Overtime hours as percentage of total hours)
  String _calculateOTPercentage() {
    if (_totalWorkHours == 0) return '0%';
    final totalOT = _totalNOTT + _totalHOTT + _totalSOTT;
    final otPercentage = (totalOT / _totalWorkHours) * 100;
    return '${otPercentage.toStringAsFixed(1)}%';
  }

  // Calculate Attendance Rate (Present days / Total working days * 100)
  double _calculateAttendanceRate() {
    if (_totalWorkDays == 0) return 0;
    final presentDays = _calculatePresentDays();
    final attendanceRate = (presentDays / _totalWorkDays) * 100;
    return double.parse(attendanceRate.toStringAsFixed(1));
  }

  // Calculate Present Days (Total days - Leaves - Holidays - Absents)
  int _calculatePresentDays() {
    final totalDays = _filteredData.length;
    final leaves = _calculateTotalLeaves();
    final holidays = _calculateTotalHolidays();
    final absents = _calculateTotalAbsents();

    // Days that are not leaves, holidays, or absents
    final presentDays = totalDays - leaves - holidays - absents;
    return presentDays > 0 ? presentDays : 0;
  }

  // Calculate Productivity Score (Allocated hours / Work hours * 100)
  String _calculateProductivityScore() {
    if (_totalWorkHours == 0) return '0%';
    final productivity = (_totalAllocatedHours / _totalWorkHours) * 100;
    return '${productivity.toStringAsFixed(1)}%';
  }

  Widget _buildSmallButton({
    required String label,
    required IconData icon,
    required Color color,
    VoidCallback? onPressed,
  }) {
    return Container(
      height: 32,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 14),
        label: Text(
          label,
          style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: 0,
        ),
      ),
    );
  }
}
