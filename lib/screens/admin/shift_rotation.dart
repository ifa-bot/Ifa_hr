// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:math';

import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:yateem_app/api/auth_api.dart' show AuthApi;

class Shift_Rotation extends StatefulWidget {
  final String employeeId;
  final Map<String, dynamic> employeeData;

  const Shift_Rotation({
    super.key,
    required this.employeeId,
    required this.employeeData,
  });

  @override
  State<Shift_Rotation> createState() => _Shift_RotationState();
}

class _Shift_RotationState extends State<Shift_Rotation> {
  final Color primaryDark = const Color(0xFF251973);
  final Color secondaryDark = const Color(0xFF241C59);
  final Color accentGold = const Color(0xFFBFA584);
  final Color neutralBlack = const Color(0xFF0D0D0D);
  Map<String, bool> _loadingProjects = {};
  Map<String, List<dynamic>> _jobCache = {};
  final Color backgroundColor = Colors.white;
  final Color surfaceColor = const Color(0xFFF5F4FA);
  final Color lightSurface = const Color(0xFFFAF9FF);
  final Color borderColor = const Color(0xFFE8E6F0);
  final Color textSecondary = const Color(0xFF5D5B7A);

  final TextEditingController _remarkController = TextEditingController();
  Uint8List? _employeeImage;
  bool _isLoadingImage = false;
  Timer? _debounceTimer;
  bool _isSearchingProjects = false;

  bool isLoadingSubMenu = false;
  int? loadingMenuId;
  final TextEditingController _empSearchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();
  bool isLoadingMenu = false;
  List<dynamic> headerMenu = [];
  Map<int, List<dynamic>> subMenuMap = {};

  List<dynamic> divisions = [];
  List<dynamic> designations = [];
  List<dynamic> employees = [];
  List<dynamic> shifts = [];
  List<dynamic> premises = [];

  String? selectedDivisionId;
  String? selectedDesignationId;
  String? selectedWorkedAsDesignationId;
  List<String> selectedEmployeeIds = [];
  String? selectedShiftId;
  DateTime? startDate;
  DateTime? endDate;

  Map<String, dynamic>? searchedEmployee;
  bool isSearching = false;

  bool isLoadingDivisions = false;
  bool isLoadingDesignations = false;
  bool isLoadingEmployees = false;
  bool isLoadingShifts = false;
  bool isLoadingPremises = false;
  bool isSubmitting = false;
  bool isCheckingExistingData = false;
  bool isUpdateMode = false;
  bool ifSelected = false;
  bool isLoadingEmployeeSearch = false;

  List<dynamic> projects = [];
  List<dynamic> jobs = [];
  bool isLoadingProjects = false;
  bool isLoadingJobs = false;
  String? selectedProjectId;
  String? selectedProjectName;
  String? selectedSONO;
  String? selectedJobName;
  TextEditingController _projectSearchController = TextEditingController();
  Map<String, bool> employeeHasExistingRotation = {};
  List<String> employeesWithExistingRotation = [];

  List<dynamic> filteredEmployees = [];
  List<String> tempSelectedEmployeeIds = [];

  Map<String, dynamic> existingRotationData = {};
  String? _empcd;

  @override
  void initState() {
    super.initState();

    print('🔵 AdminHome initState started');
    print('Employee ID: ${widget.employeeId}');

    try {
      _empcd = _getEmpcdFromEmployeeData();
      print('Empcd from data: $_empcd');

      _loadEmployeeImage();

      if (_empcd != null && _empcd!.isNotEmpty) {
        print('✅ Using empcd: $_empcd');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _loadInitialData();
          _loadHeaderMenu(_empcd!);
        });
      } else {
        print('⚠️ empcd not found');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _loadInitialData();
          _fetchAndLoadEmpcd();
        });
      }

      print('🔵 AdminHome initState completed');
    } catch (e, stack) {
      print('❌ Error in initState: $e');
      print('Stack trace: $stack');
    }
  }

  Future<void> _searchProjects(String searchTerm) async {
    _debounceTimer?.cancel();

    if (searchTerm.isEmpty) {
      setState(() {
        projects = [];
        _isSearchingProjects = false;
      });
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      setState(() {
        _isSearchingProjects = true;
      });

      try {
        print('🔍 Searching projects with term: "$searchTerm"');
        final data = await AuthApi.searchProjects(searchTerm);

        if (data['recordsets'] != null &&
            data['recordsets'].isNotEmpty &&
            data['recordsets'][0] is List) {
          final List<dynamic> results = data['recordsets'][0];
          print('📊 Found ${results.length} total results');

          final Map<String, Map<String, dynamic>> projectMap = {};

          for (var item in results) {
            final projectId = item['projectid']?.toString() ?? '';
            if (projectId.isNotEmpty) {
              if (!projectMap.containsKey(projectId)) {
                String sampleJobName = item['jobname']?.toString() ?? '';

                projectMap[projectId] = {
                  'projectid': projectId,
                  'jobname': sampleJobName,
                  'sono': item['sono']?.toString() ?? '',
                  'count': 1,
                };
              } else {
                projectMap[projectId]!['count'] =
                    (projectMap[projectId]!['count'] as int) + 1;
              }
            }
          }

          final List<dynamic> projectList = projectMap.values.toList();

          projectList.sort(
            (a, b) =>
                (a['projectid'] as String).compareTo(b['projectid'] as String),
          );

          setState(() {
            projects = projectList;
            _isSearchingProjects = false;
          });

          print('✅ Showing ${projects.length} unique projects');
        } else {
          setState(() {
            projects = [];
            _isSearchingProjects = false;
          });
        }
      } catch (e) {
        print('❌ Error searching projects: $e');
        setState(() {
          projects = [];
          _isSearchingProjects = false;
        });
        _showError('Failed to search projects');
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

  Future<void> _loadEmployeeImage() async {
    String? empno =
        widget.employeeData['empno']?.toString() ??
        widget.employeeData['EMPNO']?.toString() ??
        widget.employeeData['Empno']?.toString();

    if (empno == null || empno.isEmpty) {
      print('⚠️ No empno found for image loading');
      return;
    }

    if (!mounted) return;

    final loadingTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted && _employeeImage == null) {
        setState(() {
          _isLoadingImage = true;
        });
      }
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

      loadingTimer.cancel();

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
      loadingTimer.cancel();

      if (mounted) {
        setState(() {
          _isLoadingImage = false;
        });
      }
    } catch (e) {
      loadingTimer.cancel();

      if (mounted) {
        setState(() {
          _isLoadingImage = false;
        });
      }
    }
  }

  String? _getEmpcdFromEmployeeData() {
    return widget.employeeData['empcd']?.toString() ??
        widget.employeeData['EMPCD']?.toString() ??
        widget.employeeData['Empcd']?.toString();
  }

  Future<void> _fetchAndLoadEmpcd() async {
    try {
      print('🔄 Fetching employee details to get empid...');
      final employeeDetails = await AuthApi.searchEmployee(widget.employeeId);

      if (employeeDetails['recordsets'] != null &&
          employeeDetails['recordsets'][0].isNotEmpty) {
        final employeeData = employeeDetails['recordsets'][0][0];

        _empcd =
            employeeData['empid']?.toString() ??
            employeeData['EMPID']?.toString() ??
            employeeData['Empid']?.toString();

        if (_empcd != null && _empcd!.isNotEmpty) {
          print('✅ Found empid from API: $_empcd');
          widget.employeeData['empid'] = _empcd;
          _loadHeaderMenu(_empcd!);
          return;
        }
      }

      print('⚠️ Could not find empid, using employeeId as fallback');
      _empcd = widget.employeeId;
      _loadHeaderMenu(_empcd!);
    } catch (e) {
      print('❌ Error fetching empid: $e');
      _empcd = widget.employeeId;
      _loadHeaderMenu(_empcd!);
    }
  }

  Future<void> _loadHeaderMenu(String empcd) async {
    setState(() {
      isLoadingMenu = true;
    });

    try {
      print('🔄 Loading header menu for empcd: $empcd');
      final data = await AuthApi.getHeaderMenu(empcd);

      if (!_isValidApiResponse(data)) {
        print('⚠️ Invalid API response for header menu');
        setState(() {
          headerMenu = [];
        });
        return;
      }

      setState(() {
        headerMenu = data!['recordsets'][0] ?? [];
      });

      print('✅ Loaded ${headerMenu.length} header menu items');
    } catch (e) {
      print('❌ Error loading header menu: $e');
      setState(() {
        headerMenu = [];
      });
    } finally {
      setState(() {
        isLoadingMenu = false;
      });
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _empSearchController.dispose();
    _remarkController.dispose();
    _projectSearchController.dispose();
    super.dispose();
  }

  bool get isMobile => MediaQuery.of(context).size.width < 600;
  bool get isTablet =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1200;
  bool get isDesktop => MediaQuery.of(context).size.width >= 1200;

  double get horizontalPadding {
    if (isMobile) return 16;
    if (isTablet) return 24;
    return 32;
  }

  double get verticalPadding {
    if (isMobile) return 16;
    if (isTablet) return 20;
    return 24;
  }

  double get cardPadding {
    if (isMobile) return 16;
    if (isTablet) return 20;
    return 24;
  }

  double get elementSpacing {
    if (isMobile) return 12;
    if (isTablet) return 16;
    return 20;
  }

  void _loadInitialData() {
    _loadDivisions();
    _loadDesignations();
    _loadShifts();
    _loadPremises();
  }

  Future<void> _loadDivisions() async {
    setState(() {
      isLoadingDivisions = true;
    });
    try {
      final data = await AuthApi.getDivisionMaster();
      setState(() {
        divisions = data['recordsets'][0] ?? [];
      });
    } catch (e) {
      _showError('Error loading divisions: $e');
    } finally {
      setState(() {
        isLoadingDivisions = false;
      });
    }
  }

  Future<void> _loadDesignations() async {
    setState(() {
      isLoadingDesignations = true;
    });
    try {
      final data = await AuthApi.getDesignations();
      setState(() {
        designations = data['recordsets'][0] ?? [];
      });
    } catch (e) {
      _showError('Error loading designations: $e');
    } finally {
      setState(() {
        isLoadingDesignations = false;
      });
    }
  }

  Future<void> _loadShifts() async {
    setState(() {
      isLoadingShifts = true;
    });
    try {
      final data = await AuthApi.getShifts();
      setState(() {
        shifts = data['recordsets'][0] ?? [];
      });
    } catch (e) {
      _showError('Error loading shifts: $e');
    } finally {
      setState(() {
        isLoadingShifts = false;
      });
    }
  }

  Future<void> _loadPremises() async {
    setState(() {
      isLoadingPremises = true;
    });
    try {
      print('🏢 Loading premises...');
      final data = await AuthApi.getAllPremises();

      if (data['recordsets'] != null && data['recordsets'].isNotEmpty) {
        final premisesList = data['recordsets'][0] ?? [];
        print('✅ Loaded ${premisesList.length} premises');

        setState(() {
          premises = premisesList;
        });
      } else {
        print('⚠️ No premises data found in response');
        setState(() {
          premises = [];
        });
      }
    } catch (e) {
      print('❌ Error loading premises: $e');
      setState(() {
        premises = [];
      });
    } finally {
      setState(() {
        isLoadingPremises = false;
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

      selectedDivisionId = null;
      selectedDesignationId = null;
      selectedWorkedAsDesignationId = null;
      selectedEmployeeIds.clear();
      selectedShiftId = null;
      startDate = null;
      endDate = null;
      employeeHasExistingRotation.clear();
      employeesWithExistingRotation.clear();
      isUpdateMode = false;
    });

    try {
      Map<String, dynamic>? data;
      Map<String, dynamic>? employee;

      try {
        data = await AuthApi.searchEmployeeByCode(code);

        if (data['recordsets'] != null &&
            data['recordsets'][0] != null &&
            data['recordsets'][0].isNotEmpty) {
          employee = data['recordsets'][0][0];
        }
      } catch (e) {
        print('⚠️ searchEmployeeByCode failed: $e');
      }

      if (employee == null) {
        try {
          data = await AuthApi.searchEmployee(code);

          if (data['recordsets'] != null &&
              data['recordsets'][0] != null &&
              data['recordsets'][0].isNotEmpty) {
            employee = data['recordsets'][0][0];
          }
        } catch (e) {
          print('⚠️ searchEmployee failed: $e');
        }
      }

      if (employee != null) {
        setState(() {
          searchedEmployee = employee;

          String empcd =
              employee!['empcd']?.toString() ??
              employee['EMPCD']?.toString() ??
              employee['Empcd']?.toString() ??
              '';

          String empno =
              employee['empno']?.toString() ??
              employee['EMPNO']?.toString() ??
              employee['Empno']?.toString() ??
              '';

          selectedEmployeeIds = [empcd.isNotEmpty ? empcd : empno];

          print('✅ Selected employee - empcd: $empcd, empno: $empno');
        });

        String? empno =
            employee['empno']?.toString() ??
            employee['EMPNO']?.toString() ??
            employee['Empno']?.toString();

        if (empno != null && empno.isNotEmpty) {
          _loadEmployeeImageForSearch(empno);
        }

        if (employee['division_id'] != null) {
          setState(() {
            selectedDivisionId = employee!['division_id'].toString();
          });
        } else if (employee['DIVISION_ID'] != null) {
          setState(() {
            selectedDivisionId = employee!['DIVISION_ID'].toString();
          });
        }

        String? designationId;
        if (employee['designation_id'] != null) {
          designationId = employee['designation_id'].toString();
        } else if (employee['DESIGNATION_ID'] != null) {
          designationId = employee['DESIGNATION_ID'].toString();
        }

        if (designationId != null) {
          setState(() {
            selectedDesignationId = designationId;
            selectedWorkedAsDesignationId = designationId;
          });
        }

        if (employee['shift_id'] != null) {
          setState(() {
            selectedShiftId = employee?['shift_id'].toString();
          });
        } else if (employee['SHIFT_ID'] != null) {
          setState(() {
            selectedShiftId = employee?['SHIFT_ID'].toString();
          });
        }

        await _checkExistingRotation();

        _showSuccess('Employee ${employee['empname']} loaded successfully');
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

  Widget _buildSearchedEmployeeInfo() {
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
                  searchedEmployee!['empname']?.toString() ?? 'Unknown',
                  style: GoogleFonts.poppins(
                    color: primaryDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Emp No: ${searchedEmployee!['empno']?.toString() ?? 'N/A'} | Emp CD: ${searchedEmployee!['empcd']?.toString() ?? 'N/A'}',
                  style: GoogleFonts.inter(color: textSecondary, fontSize: 11),
                ),
                Text(
                  '${searchedEmployee!['designation_name']?.toString() ?? ''} | ${searchedEmployee!['division_name']?.toString() ?? ''}',
                  style: GoogleFonts.inter(color: textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.close, color: primaryDark),
            onPressed: () {
              setState(() {
                searchedEmployee = null;
                _empSearchController.clear();
                selectedEmployeeIds.clear();
                _employeeImage = null;
                _isLoadingImage = false;
              });
            },
          ),
        ],
      ),
    );
  }

  Future<void> _checkExistingRotation() async {
    if (selectedEmployeeIds.isEmpty) {
      setState(() {
        employeeHasExistingRotation.clear();
        employeesWithExistingRotation.clear();
        isUpdateMode = false;
      });
      return;
    }

    setState(() {
      isCheckingExistingData = true;
      employeesWithExistingRotation.clear();
    });

    try {
      final int month = startDate?.month ?? DateTime.now().month;
      final int year = startDate?.year ?? DateTime.now().year;

      for (String empId in selectedEmployeeIds) {
        try {
          if (searchedEmployee != null) {
            String empcd = searchedEmployee!['empcd']?.toString() ?? '';

            if (empcd.isNotEmpty) {
              print(
                '🔍 Checking rotation with empcd: $empcd for month: $month, year: $year',
              );
              final data = await AuthApi.getEmpShiftRotation(empcd);

              if (data['recordsets'] != null &&
                  data['recordsets'].isNotEmpty &&
                  data['recordsets'][0] is List &&
                  (data['recordsets'][0] as List).isNotEmpty) {
                final rotations = data['recordsets'][0] as List;

                final hasRotation = rotations.any((rotation) {
                  final punchDate = rotation['PUNCHDATE']?.toString() ?? '';
                  if (punchDate.isNotEmpty) {
                    try {
                      final date = DateTime.parse(punchDate);
                      return date.month == month && date.year == year;
                    } catch (e) {
                      return false;
                    }
                  }
                  return false;
                });

                setState(() {
                  employeeHasExistingRotation[empId] = hasRotation;
                  if (hasRotation) {
                    employeesWithExistingRotation.add(empId);
                  }
                });

                print(
                  '✅ Found ${hasRotation ? 'existing' : 'no'} rotation for empcd: $empcd',
                );
              } else {
                setState(() {
                  employeeHasExistingRotation[empId] = false;
                });
                print('ℹ️ No rotation records found for empcd: $empcd');
              }
            } else {
              setState(() {
                employeeHasExistingRotation[empId] = false;
              });
            }
          }
        } catch (e) {
          print('Error checking rotation for $empId: $e');
          setState(() {
            employeeHasExistingRotation[empId] = false;
          });
        }
      }

      setState(() {
        isUpdateMode = employeesWithExistingRotation.isNotEmpty;
      });

      print(
        '📊 Rotation check: ${employeesWithExistingRotation.length}/${selectedEmployeeIds.length} have existing rotations',
      );
      if (employeesWithExistingRotation.isNotEmpty) {
        print(
          'Employees with existing rotations: $employeesWithExistingRotation',
        );
      }
    } catch (e) {
      print('Error checking existing rotation: $e');
    } finally {
      setState(() {
        isCheckingExistingData = false;
      });
    }
  }

  Future<void> _saveRotation() async {
    if (!_validateForm()) return;

    setState(() => isSubmitting = true);

    try {
      final int month = startDate!.month;
      final int year = startDate!.year;
      final formattedFromDate = _formatDateForAPI(startDate!);
      final formattedToDate = _formatDateForAPI(endDate!);
      final String remark = _remarkController.text.trim();

      String workedAsDesignationName = _getDesignationName(
        selectedWorkedAsDesignationId ?? selectedDesignationId,
      );
      final String finalWorkedAsId =
          selectedWorkedAsDesignationId ?? selectedDesignationId ?? '';

      // Step 1: Refresh existence check
      await _checkExistingRotation();

      List<String> toInsert = [];
      List<String> toUpdate = [
        ...selectedEmployeeIds,
      ]; // Everyone needs an update eventually

      for (String empId in selectedEmployeeIds) {
        if (employeeHasExistingRotation[empId] != true) {
          toInsert.add(empId);
        }
      }

      int successCount = 0;

      // Step 2: Bulk Insert missing records first
      if (toInsert.isNotEmpty) {
        print('📝 Missing records found. Inserting rows for: $toInsert');
        // We use the simpler insert logic here just to initialize the rows
        for (String id in toInsert) {
          await AuthApi.insertEmployeeRotation(
            empId: id,
            month: month,
            year: year,
          );
        }
        // Give SQL Server a moment to breathe
        await Future.delayed(const Duration(milliseconds: 500));
      }

      // Step 3: Now UPDATE everyone (Both old and newly inserted)
      // We join all IDs into a comma-separated string for the backend
      String empIdsString = selectedEmployeeIds.join(',');

      print('🔄 Updating all selected employees: $empIdsString');
      final response = await AuthApi.updateEmployeeRotation(
        empNo: empIdsString,
        shiftId: selectedShiftId!,
        premisesid: "9999",
        jobName: selectedJobName ?? selectedSONO!,
        sono: selectedSONO!,
        projectId: selectedProjectId!,
        wasDesignationId: finalWorkedAsId,
        wsDesignationName: workedAsDesignationName,
        fromDate: formattedFromDate,
        toDate: formattedToDate,
        remark: remark,
      );

      if (response['success'] == true || response['rowsAffected'] != null) {
        _showSuccess(
          '✅ Successfully processed ${selectedEmployeeIds.length} employee(s)',
        );
        _resetForm();
      } else {
        _showError('❌ Update failed. Please check backend logs.');
      }
    } catch (e) {
      print('❌ Error in _saveRotation: $e');
      _showError('System Error: $e');
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  String _getDivisionName(String? divisionId) {
    if (divisionId == null) return '';
    try {
      final division = divisions.firstWhere(
        (d) => d['DIVISION_ID']?.toString() == divisionId,
        orElse: () => {'name': ''},
      );
      return division['name']?.toString() ?? '';
    } catch (e) {
      return '';
    }
  }

  String _getShiftName(String? shiftId) {
    if (shiftId == null) return '';
    try {
      final shift = shifts.firstWhere(
        (s) => s['SHIFT_ID']?.toString() == shiftId,
        orElse: () => {'SHIFT_DESC': ''},
      );
      return shift['SHIFT_DESC']?.toString() ?? '';
    } catch (e) {
      return '';
    }
  }

  String _getDesignationName(String? designationId) {
    if (designationId == null || designationId.isEmpty) return '';

    try {
      final designation = designations.firstWhere(
        (d) => d['DESIGNATION_ID']?.toString() == designationId,
        orElse: () => {'NAME': ''},
      );
      return designation['NAME']?.toString() ?? '';
    } catch (e) {
      print('Error getting designation name for ID $designationId: $e');
      return '';
    }
  }

  String _getPremisesName(String? premisesId) {
    if (premisesId == null || premisesId.isEmpty) return '';

    try {
      final premise = premises.firstWhere(
        (p) => p['PREMISESID']?.toString() == premisesId,
        orElse: () => {'PREMISESNAME': 'Premises 9000'},
      );
      return premise['PREMISESNAME']?.toString() ?? 'Premises 9000';
    } catch (e) {
      return 'Premises 9000';
    }
  }

  bool _validateForm() {
    List<String> missingFields = [];
    if (selectedDivisionId == null) missingFields.add('division');
    if (selectedEmployeeIds.isEmpty) missingFields.add('employee');
    if (selectedShiftId == null) missingFields.add('shift');
    if (selectedProjectId == null) missingFields.add('project');
    if (selectedSONO == null) missingFields.add('SONO');
    if (startDate == null) missingFields.add('start date');
    if (endDate == null) missingFields.add('end date');

    if (startDate != null && endDate != null && startDate!.isAfter(endDate!)) {
      _showError('Start date cannot be after end date');
      return false;
    }

    if (missingFields.isNotEmpty) {
      _showError('Please fill in: ${missingFields.join(", ")}');
      return false;
    }
    return true;
  }

  String _formatDateForAPI(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void _resetForm() {
    setState(() {
      _empSearchController.clear();
      _remarkController.clear();
      _projectSearchController.clear();
      searchedEmployee = null;
      selectedDivisionId = null;
      selectedDesignationId = null;
      selectedWorkedAsDesignationId = null;
      selectedEmployeeIds.clear();
      selectedShiftId = null;
      selectedProjectId = null;
      selectedProjectName = null;
      selectedSONO = null;
      selectedJobName = null;
      projects = [];
      jobs = [];
      startDate = null;
      endDate = null;
      isUpdateMode = false;
      existingRotationData.clear();
      employeeHasExistingRotation.clear();
      employeesWithExistingRotation.clear();
    });
  }

  String toTitleCase(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map(
          (word) => word.isNotEmpty
              ? word[0].toUpperCase() + word.substring(1).toLowerCase()
              : word,
        )
        .join(' ');
  }

  String _getEmployeeName() {
    return widget.employeeData['empname']?.toString() ??
        widget.employeeData['EMPNAME']?.toString() ??
        widget.employeeData['EmpName']?.toString() ??
        widget.employeeData['employeeName']?.toString() ??
        widget.employeeData['name']?.toString() ??
        'Admin User';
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
                    hintText: 'Enter Employee Code (e.g., 618)',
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

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String? value,
    required List<dynamic> items,
    required bool isLoading,
    required Function(String?) onChanged,
    required String displayKey,
    required String valueKey,
    bool showIdInDisplay = false,
  }) {
    final uniqueItems = _removeDuplicates(items, valueKey);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: primaryDark, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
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
                Icon(icon, color: primaryDark, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: isLoading
                      ? DropdownButton(
                          isExpanded: true,
                          items: [],
                          onChanged: null,
                          hint: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              'Loading...',
                              style: GoogleFonts.inter(color: textSecondary),
                            ),
                          ),
                        )
                      : DropdownButton<String>(
                          value: value,
                          isExpanded: true,
                          underline: const SizedBox(),
                          style: GoogleFonts.inter(
                            color: neutralBlack,
                            fontSize: isMobile ? 14 : 16,
                            fontWeight: FontWeight.w600,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          dropdownColor: backgroundColor,
                          icon: Icon(Icons.arrow_drop_down, color: accentGold),
                          items: [
                            DropdownMenuItem<String>(
                              value: null,
                              child: Text(
                                'Select $label',
                                style: GoogleFonts.inter(color: textSecondary),
                              ),
                            ),
                            ...uniqueItems.map((item) {
                              final displayValue =
                                  item[displayKey]?.toString() ?? 'Unknown';
                              final itemValue =
                                  item[valueKey]?.toString() ?? '';

                              String displayText = displayValue;
                              if (showIdInDisplay && itemValue.isNotEmpty) {
                                displayText = '$displayValue (ID: $itemValue)';
                              }

                              return DropdownMenuItem<String>(
                                value: itemValue,
                                child: Text(
                                  displayText,
                                  style: GoogleFonts.inter(
                                    color: neutralBlack,
                                    fontSize: showIdInDisplay ? 12 : 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }),
                          ],
                          onChanged: onChanged,
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePickers() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          margin: EdgeInsets.only(bottom: elementSpacing),
          decoration: BoxDecoration(
            color: primaryDark.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: primaryDark.withOpacity(0.3)),
          ),
          child: Text(
            _getDateRestrictionsText(),
            style: GoogleFonts.inter(
              color: primaryDark,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        if (isMobile)
          Column(
            children: [
              _buildDatePickerCard(
                label: 'Start Date',
                selectedDate: startDate,
                onTap: () => _showDatePickerDialog(context, true),
              ),
              SizedBox(height: elementSpacing),
              _buildDatePickerCard(
                label: 'End Date',
                selectedDate: endDate,
                onTap: startDate == null
                    ? null
                    : () => _showDatePickerDialog(context, false),
                isEnabled: startDate != null,
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: _buildDatePickerCard(
                  label: 'Start Date',
                  selectedDate: startDate,
                  onTap: () => _showDatePickerDialog(context, true),
                ),
              ),
              SizedBox(width: elementSpacing),
              Expanded(
                child: _buildDatePickerCard(
                  label: 'End Date',
                  selectedDate: endDate,
                  onTap: startDate == null
                      ? null
                      : () => _showDatePickerDialog(context, false),
                  isEnabled: startDate != null,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildDatePickerCard({
    required String label,
    required DateTime? selectedDate,
    required VoidCallback? onTap,
    bool isEnabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.calendar_today, color: primaryDark, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: isMobile ? 14 : 16,
                color: isEnabled ? neutralBlack : textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: isEnabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(
                color: isEnabled ? borderColor : Colors.grey.shade200,
              ),
              borderRadius: BorderRadius.circular(12),
              color: isEnabled ? Colors.white : surfaceColor,
              boxShadow: isEnabled
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: primaryDark.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.calendar_today,
                    color: isEnabled ? primaryDark : textSecondary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    selectedDate != null
                        ? '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'
                        : 'Select $label',
                    style: GoogleFonts.inter(
                      color: isEnabled
                          ? (selectedDate != null
                                ? neutralBlack
                                : textSecondary)
                          : textSecondary,
                      fontSize: isMobile ? 14 : 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down,
                  color: isEnabled ? accentGold : textSecondary,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showDatePickerDialog(BuildContext context, bool isStartDate) async {
    final DateTime today = DateTime.now();
    DateTime firstDate;
    DateTime lastDate;
    List<DateTime?> initialValue;

    if (isStartDate) {
      firstDate = today;
      lastDate = DateTime(today.year + 1, today.month, today.day);
      initialValue = startDate != null ? [startDate] : [today];
    } else {
      if (startDate == null) {
        _showInfo('Please select start date first');
        return;
      }
      firstDate = startDate!;
      lastDate = DateTime(today.year + 1, today.month, today.day);
      initialValue = endDate != null ? [endDate] : [firstDate];
    }

    final config = CalendarDatePicker2WithActionButtonsConfig(
      calendarType: CalendarDatePicker2Type.single,
      selectedDayHighlightColor: primaryDark,
      firstDate: firstDate,
      lastDate: lastDate,
      centerAlignModePicker: true,
      controlsHeight: 50,
      dayTextStyle: const TextStyle(
        color: Colors.black87,
        fontWeight: FontWeight.w600,
      ),
      selectedDayTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
      disabledDayTextStyle: TextStyle(color: Colors.grey.shade400),
    );

    final values = await showCalendarDatePicker2Dialog(
      context: context,
      config: config,
      dialogSize: const Size(325, 400),
      borderRadius: BorderRadius.circular(15),
      value: initialValue,
      dialogBackgroundColor: Colors.white,
    );

    if (values != null && values.isNotEmpty) {
      setState(() {
        if (isStartDate) {
          startDate = values.first;
          if (endDate != null && endDate!.isBefore(startDate!)) {
            endDate = null;
          }
        } else {
          endDate = values.first;
        }
      });

      if (selectedEmployeeIds.isNotEmpty && startDate != null) {
        _checkExistingRotation();
      }
    }
  }

  Widget _buildModeIndicator() {
    final hasExistingRotations = employeesWithExistingRotation.isNotEmpty;
    final totalSelected = selectedEmployeeIds.length;
    final insertCount = totalSelected - employeesWithExistingRotation.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasExistingRotations
              ? accentGold.withOpacity(0.3)
              : (totalSelected > 0
                    ? primaryDark.withOpacity(0.3)
                    : Colors.grey.withOpacity(0.3)),
        ),
        gradient: LinearGradient(
          colors: hasExistingRotations
              ? [accentGold.withOpacity(0.1), accentGold.withOpacity(0.05)]
              : (totalSelected > 0
                    ? [
                        primaryDark.withOpacity(0.1),
                        primaryDark.withOpacity(0.05),
                      ]
                    : [
                        Colors.grey.withOpacity(0.1),
                        Colors.grey.withOpacity(0.05),
                      ]),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isCheckingExistingData
                      ? primaryDark.withOpacity(0.1)
                      : (hasExistingRotations
                            ? accentGold.withOpacity(0.1)
                            : primaryDark.withOpacity(0.1)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isCheckingExistingData
                      ? Icons.search
                      : (hasExistingRotations
                            ? (insertCount > 0 ? Icons.sync_alt : Icons.update)
                            : Icons.add_circle_outline),
                  color: isCheckingExistingData
                      ? primaryDark
                      : (hasExistingRotations ? accentGold : primaryDark),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isCheckingExistingData
                      ? 'CHECKING ROTATIONS...'
                      : (hasExistingRotations
                            ? (insertCount > 0 ? 'MIXED MODE' : 'UPDATE MODE')
                            : 'INSERT MODE'),
                  style: GoogleFonts.inter(
                    color: isCheckingExistingData
                        ? primaryDark
                        : (hasExistingRotations ? accentGold : primaryDark),
                    fontSize: isMobile ? 14 : 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (isCheckingExistingData)
            Text(
              'Checking $totalSelected employees for existing rotations...',
              style: GoogleFonts.inter(
                color: primaryDark.withOpacity(0.8),
                fontSize: isMobile ? 12 : 13,
              ),
            )
          else if (hasExistingRotations && insertCount > 0)
            Text(
              'Will UPDATE ${employeesWithExistingRotation.length} existing record(s) and INSERT $insertCount new record(s)',
              style: GoogleFonts.inter(
                color: accentGold.withOpacity(0.8),
                fontSize: isMobile ? 12 : 13,
                fontWeight: FontWeight.w500,
              ),
            )
          else if (hasExistingRotations)
            Text(
              'Will UPDATE all $totalSelected existing record(s)',
              style: GoogleFonts.inter(
                color: accentGold.withOpacity(0.8),
                fontSize: isMobile ? 12 : 13,
                fontWeight: FontWeight.w500,
              ),
            )
          else if (totalSelected > 0)
            Text(
              'Will INSERT $totalSelected new record(s) for selected month',
              style: GoogleFonts.inter(
                color: primaryDark.withOpacity(0.8),
                fontSize: isMobile ? 12 : 13,
                fontWeight: FontWeight.w500,
              ),
            )
          else
            Text(
              'Select employees to assign monthly rotation',
              style: GoogleFonts.inter(
                color: textSecondary,
                fontSize: isMobile ? 12 : 13,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    bool isButtonEnabled =
        selectedEmployeeIds.isNotEmpty &&
        selectedDivisionId != null &&
        selectedShiftId != null &&
        startDate != null &&
        endDate != null &&
        !isSubmitting;

    return Container(
      decoration: BoxDecoration(
        gradient: isButtonEnabled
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
          BoxShadow(
            color: (isButtonEnabled ? primaryDark : textSecondary).withOpacity(
              0.3,
            ),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isButtonEnabled ? _saveRotation : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: isMobile ? 16 : 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.update, size: isMobile ? 20 : 22),
            SizedBox(width: isMobile ? 8 : 12),
            Text(
              'UPDATE ROTATIONS',
              style: GoogleFonts.inter(
                fontSize: isMobile ? 14 : 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<dynamic> _removeDuplicates(List<dynamic> items, String valueKey) {
    final seen = <String>{};
    return items.where((item) {
      final value = item[valueKey]?.toString() ?? '';
      if (value.isEmpty || seen.contains(value)) {
        return false;
      }
      seen.add(value);
      return true;
    }).toList();
  }

  String _getDateRestrictionsText() {
    if (startDate == null) {
      return 'Select start date (from today onwards)';
    } else if (endDate == null) {
      return 'Select end date (after ${_formatDisplayDate(startDate!)})';
    } else {
      return 'Date range: ${_formatDisplayDate(startDate!)} to ${_formatDisplayDate(endDate!)}';
    }
  }

  String _formatDisplayDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showInfo(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter()),
        backgroundColor: primaryDark,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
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
      key: _scaffoldKey,
      backgroundColor: backgroundColor,

      appBar: AppBar(
        centerTitle: true,
        actions: [
          Padding(
            padding: EdgeInsets.all(5.0),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(08),
                  topLeft: Radius.circular(08),
                ),
              ),
              child: Image.asset(
                'assets/YateemLogo.png',
                height: 50,
                width: 50,
                fit: BoxFit.scaleDown,
              ),
            ),
          ),
        ],
        iconTheme: IconThemeData(color: Colors.white),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.rotate_left, size: 28, color: Colors.white),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Shift Rotation',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: isMobile ? 17 : 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (!isMobile)
                  Text(
                    'Admin Panel - ID: ${widget.employeeId}',
                    style: GoogleFonts.inter(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ],
        ),
        backgroundColor: primaryDark,
      ),

      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: Column(
        children: [
          Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(20),
              ),
              padding: EdgeInsets.all(cardPadding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildEmployeeSearchField(),
                    SizedBox(height: elementSpacing * 1.5),

                    if (selectedEmployeeIds.isNotEmpty) ...[
                      _buildDropdown(
                        label: 'Division',
                        icon: Icons.business,
                        value: selectedDivisionId,
                        items: divisions,
                        isLoading: isLoadingDivisions,
                        onChanged: (value) {
                          setState(() {
                            selectedDivisionId = value;
                          });
                          if (selectedEmployeeIds.isNotEmpty) {
                            _checkExistingRotation();
                          }
                        },
                        displayKey: 'name',
                        valueKey: 'DIVISION_ID',
                      ),
                      SizedBox(height: elementSpacing),

                      _buildDropdown(
                        label: 'Designation',
                        icon: Icons.badge,
                        value: selectedDesignationId,
                        items: designations,
                        isLoading: isLoadingDesignations,
                        onChanged: (value) {
                          setState(() {
                            selectedDesignationId = value;
                            if (selectedWorkedAsDesignationId == null) {
                              selectedWorkedAsDesignationId = value;
                            }
                          });
                        },
                        displayKey: 'NAME',
                        valueKey: 'DESIGNATION_ID',
                      ),
                      SizedBox(height: elementSpacing),

                      _buildDropdown(
                        label: 'Shift',
                        icon: Icons.schedule,
                        value: selectedShiftId,
                        items: shifts,
                        isLoading: isLoadingShifts,
                        onChanged: (value) =>
                            setState(() => selectedShiftId = value),
                        displayKey: 'SHIFT_DESC',
                        valueKey: 'SHIFT_ID',
                      ),
                      SizedBox(height: elementSpacing),

                      _buildProjectSearchField(),
                      SizedBox(height: elementSpacing),

                      _buildSONODropdown(),
                      SizedBox(height: elementSpacing),

                      _buildDropdown(
                        label: 'Worked as',
                        icon: Icons.work_outline,
                        value:
                            selectedWorkedAsDesignationId ??
                            selectedDesignationId,
                        items: designations,
                        isLoading: isLoadingDesignations,
                        onChanged: (value) => setState(
                          () => selectedWorkedAsDesignationId = value,
                        ),
                        displayKey: 'NAME',
                        valueKey: 'DESIGNATION_ID',
                      ),
                      SizedBox(height: elementSpacing),

                      _buildRemarkField(),
                      SizedBox(height: elementSpacing),

                      _buildDatePickers(),
                      SizedBox(height: elementSpacing * 1.5),

                      if (isUpdateMode) _buildModeIndicator(),
                      SizedBox(height: elementSpacing),

                      _buildSubmitButton(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isValidApiResponse(dynamic data) {
    if (data == null) return false;
    if (data is! Map<String, dynamic>) {
      print('⚠️ Response is not a Map: ${data.runtimeType}');
      return false;
    }
    if (data['recordsets'] == null) {
      print('⚠️ Response missing recordsets key');
      return false;
    }
    if (data['recordsets'] is! List) {
      print('⚠️ Recordsets is not a List: ${data['recordsets'].runtimeType}');
      return false;
    }
    return true;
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
            child: LoadingAnimationWidget.flickr(
              size: size * 0.5,
              leftDotColor: accentGold,
              rightDotColor: primaryDark,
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
    final empName = _getEmployeeName();
    return Center(
      child: Text(
        empName.isNotEmpty ? empName[0].toUpperCase() : 'A',
        style: GoogleFonts.poppins(
          color: primaryDark,
          fontSize: size * 0.4,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildFallbackContainer(double size, bool isCircle) {
    final empName = _getEmployeeName();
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
          empName.isNotEmpty ? empName[0].toUpperCase() : 'A',
          style: GoogleFonts.poppins(
            color: primaryDark,
            fontSize: size * 0.4,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Future<void> _loadEmployeeImageForSearch(String empno) async {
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

  Widget _buildRemarkField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.comment, color: primaryDark, size: 18),
            const SizedBox(width: 8),
            Text(
              'Remark',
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
          child: TextFormField(
            controller: _remarkController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Enter remark (optional)',
              hintStyle: GoogleFonts.inter(color: textSecondary),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
              prefixIcon: Padding(
                padding: const EdgeInsets.all(12),
                child: Icon(
                  Icons.comment_outlined,
                  color: primaryDark,
                  size: 20,
                ),
              ),
            ),
            style: GoogleFonts.inter(
              color: neutralBlack,
              fontSize: isMobile ? 14 : 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProjectSearchField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.folder, color: primaryDark, size: 18),
            const SizedBox(width: 8),
            Text(
              'Project',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: isMobile ? 14 : 16,
                color: neutralBlack,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: accentGold.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Type to search',
                style: GoogleFonts.inter(
                  color: accentGold,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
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
          child: Column(
            children: [
              TextFormField(
                controller: _projectSearchController,
                decoration: InputDecoration(
                  hintText: 'Type project code (e.g., m, s, mc, sj)',
                  hintStyle: GoogleFonts.inter(
                    color: textSecondary,
                    fontSize: 13,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(16),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Icon(Icons.search, color: primaryDark, size: 20),
                  ),
                  suffixIcon: _isSearchingProjects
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
                      : (_projectSearchController.text.isNotEmpty)
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: textSecondary,
                            size: 18,
                          ),
                          onPressed: () {
                            _projectSearchController.clear();
                            setState(() {
                              projects = [];
                              selectedProjectId = null;
                              selectedProjectName = null;
                              selectedSONO = null;
                              selectedJobName = null;
                              jobs = [];
                            });
                          },
                        )
                      : null,
                ),
                style: GoogleFonts.inter(
                  color: neutralBlack,
                  fontSize: isMobile ? 14 : 16,
                ),
                onChanged: (value) {
                  _searchProjects(value);
                },
              ),

              if (projects.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: borderColor.withOpacity(0.3)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: primaryDark, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        '${projects.length} project${projects.length != 1 ? 's' : ''} found',
                        style: GoogleFonts.inter(
                          color: primaryDark,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (projects.length > 15) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: accentGold.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            'Scroll for more',
                            style: GoogleFonts.inter(
                              color: accentGold,
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

              if (projects.isNotEmpty)
                Container(
                  constraints: BoxConstraints(maxHeight: isMobile ? 300 : 350),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: borderColor)),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: projects.length,
                    itemBuilder: (context, index) {
                      final project = projects[index];
                      final projectId = project['projectid']?.toString() ?? '';
                      final sampleJob = project['jobname']?.toString() ?? '';
                      final jobCount = project['count'] ?? 0;

                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              selectedProjectId = projectId;
                              selectedProjectName = projectId;
                              _projectSearchController.text = projectId;
                              projects = [];
                            });
                            _loadJobsForProject(projectId);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              border: index < projects.length - 1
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
                                    color: primaryDark.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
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
                                      Row(
                                        children: [
                                          Text(
                                            projectId,
                                            style: GoogleFonts.inter(
                                              color: neutralBlack,
                                              fontSize: isMobile ? 14 : 15,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: accentGold.withOpacity(
                                                0.1,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              '$jobCount job${jobCount != 1 ? 's' : ''}',
                                              style: GoogleFonts.inter(
                                                color: accentGold,
                                                fontSize: 9,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (sampleJob.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          'Sample: $sampleJob',
                                          style: GoogleFonts.inter(
                                            color: textSecondary,
                                            fontSize: 11,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: primaryDark.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.arrow_forward_ios,
                                    color: primaryDark,
                                    size: 12,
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

        if (selectedProjectId != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: primaryDark.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: primaryDark.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: primaryDark, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Selected: $selectedProjectId',
                    style: GoogleFonts.inter(
                      color: primaryDark,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 1,
                    height: 16,
                    color: primaryDark.withOpacity(0.3),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () {
                      setState(() {
                        selectedProjectId = null;
                        selectedProjectName = null;
                        selectedSONO = null;
                        selectedJobName = null;
                        jobs = [];
                        _projectSearchController.clear();
                        projects = [];
                      });
                    },
                    child: Icon(Icons.close, color: primaryDark, size: 16),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSONODropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.assignment, color: primaryDark, size: 18),
            const SizedBox(width: 8),
            Text(
              'SONO / Job',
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
            border: Border.all(
              color: selectedProjectId == null
                  ? Colors.grey.shade300
                  : borderColor,
            ),
            borderRadius: BorderRadius.circular(12),
            color: selectedProjectId == null ? surfaceColor : Colors.white,
            boxShadow: selectedProjectId != null
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  Icons.assignment,
                  color: selectedProjectId == null
                      ? textSecondary
                      : primaryDark,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: isLoadingJobs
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
                              const SizedBox(width: 12),
                              Text(
                                'Loading jobs...',
                                style: GoogleFonts.inter(color: textSecondary),
                              ),
                            ],
                          ),
                        )
                      : DropdownButton<String>(
                          value: selectedSONO,
                          isExpanded: true,
                          underline: const SizedBox(),
                          style: GoogleFonts.inter(
                            color: neutralBlack,
                            fontSize: isMobile ? 14 : 16,
                            fontWeight: FontWeight.w600,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          dropdownColor: backgroundColor,
                          icon: Icon(
                            Icons.arrow_drop_down,
                            color: selectedProjectId == null
                                ? textSecondary
                                : accentGold,
                          ),
                          hint: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              selectedProjectId == null
                                  ? 'Select a project first'
                                  : jobs.isEmpty
                                  ? 'No jobs available'
                                  : 'Select SONO',
                              style: GoogleFonts.inter(
                                color: selectedProjectId == null
                                    ? textSecondary
                                    : (jobs.isEmpty
                                          ? Colors.red.shade300
                                          : textSecondary),
                                fontSize: isMobile ? 13 : 14,
                              ),
                            ),
                          ),
                          items: jobs.map((job) {
                            final sono = job['sono']?.toString() ?? '';
                            final jobName = job['jobname']?.toString() ?? sono;

                            return DropdownMenuItem<String>(
                              value: sono,
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width * 0.6,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        jobName,
                                        style: GoogleFonts.inter(
                                          color: neutralBlack,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (sono.isNotEmpty && sono != jobName) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: primaryDark.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          'ID: $sono',
                                          style: GoogleFonts.inter(
                                            color: primaryDark,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: selectedProjectId == null || jobs.isEmpty
                              ? null
                              : (value) {
                                  setState(() {
                                    selectedSONO = value;

                                    final selectedJob = jobs.firstWhere(
                                      (job) => job['sono']?.toString() == value,
                                      orElse: () => {},
                                    );
                                    selectedJobName =
                                        selectedJob['jobname']?.toString() ??
                                        value;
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Colors.green.shade700,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Selected: $selectedJobName',
                      style: GoogleFonts.inter(
                        color: Colors.green.shade700,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (selectedSONO != selectedJobName) ...[
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        selectedSONO!,
                        style: GoogleFonts.inter(
                          color: Colors.green.shade800,
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
