// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../api/auth_api.dart';
import '../admin/designation_search_page.dart';
import '../admin/premises_job_page.dart';
import '../admin/premises_management_page.dart';
import '../admin/schedule_rotation_page.dart';
import '../admin/shift_rotation.dart';
import '../login_page.dart';
import 'mySchedules.dart';

class EmployeeHome extends StatefulWidget {
  final String employeeId;
  final Map<String, dynamic> employeeData;

  const EmployeeHome({
    super.key,
    required this.employeeId,
    required this.employeeData,
  });

  @override
  State<EmployeeHome> createState() => _EmployeeHomeState();
}

class _EmployeeHomeState extends State<EmployeeHome>
    with AutomaticKeepAliveClientMixin {
  final Color primaryDark = const Color(0xFF251973);
  final Color secondaryDark = const Color(0xFF241C59);
  final Color accentGold = const Color(0xFFBFA584);
  final Color neutralBlack = const Color(0xFF0D0D0D);
  final Color backgroundColor = Colors.white;
  final Color surfaceColor = const Color(0xFFF5F4FA);
  final Color lightSurface = const Color(0xFFFAF9FF);
  final Color borderColor = const Color(0xFFE8E6F0);
  final Color textSecondary = const Color(0xFF5D5B7A);

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Uint8List? _employeeImage;
  bool _isLoadingImage = false;
  String? _imageError;
  bool _hasAttemptedImageLoad = false;

  bool isLoadingSubMenu = false;
  int? loadingMenuId;
  Timer? _loadingTimeoutTimer;
  bool isLoadingMenu = false;
  List<dynamic> headerMenu = [];
  Map<int, List<dynamic>> subMenuMap = {};

  String? _empcd;

  bool _isAdmin = false;

  late String _empId;
  late String _empName;
  late String _designation;
  late String _department;
  late String _empCode;
  late String _empNumber;
  late String _divisionName;
  late String _shiftDesc;
  late String _email;
  late String _mobile;

  @override
  bool get wantKeepAlive => true;

  void _extractEmployeeData() {
    print('📊 All keys in employeeData: ${widget.employeeData.keys.toList()}');

    _empId =
        widget.employeeData['empid']?.toString() ??
        widget.employeeData['EMPID']?.toString() ??
        widget.employeeData['employeeId']?.toString() ??
        widget.employeeData['empcd']?.toString() ??
        widget.employeeData['empno']?.toString() ??
        widget.employeeId;

    _empName =
        widget.employeeData['empname']?.toString() ??
        widget.employeeData['EMPNAME']?.toString() ??
        widget.employeeData['employeeName']?.toString() ??
        'Employee';

    _designation =
        widget.employeeData['designation_name']?.toString() ??
        widget.employeeData['DESIGNATION_NAME']?.toString() ??
        widget.employeeData['designationDs']?.toString() ??
        'N/A';

    _department =
        widget.employeeData['department_name']?.toString() ??
        widget.employeeData['DEPARTMENT_NAME']?.toString() ??
        widget.employeeData['deptds']?.toString() ??
        'N/A';

    _divisionName =
        widget.employeeData['division_name']?.toString() ??
        widget.employeeData['DIVISION_NAME']?.toString() ??
        'N/A';

    _empCode =
        widget.employeeData['empcd']?.toString() ??
        widget.employeeData['EMPCD']?.toString() ??
        'N/A';

    _empNumber =
        widget.employeeData['empno']?.toString() ??
        widget.employeeData['EMPNO']?.toString() ??
        'N/A';

    _shiftDesc =
        widget.employeeData['shift_desc']?.toString() ??
        widget.employeeData['SHIFT_DESC']?.toString() ??
        'N/A';

    _email =
        widget.employeeData['email']?.toString() ??
        widget.employeeData['EMAIL']?.toString() ??
        '';

    _mobile =
        widget.employeeData['mobileno']?.toString() ??
        widget.employeeData['MOBILENO']?.toString() ??
        '';

    _isAdmin = _empCode == '618';

    print('✅ Extracted Employee Data:');
    print('  - empId: $_empId');
    print('  - empName: $_empName');
    print('  - designation: $_designation');
    print('  - department: $_department');
    print('  - division: $_divisionName');
    print('  - empCode: $_empCode');
    print('  - empNumber: $_empNumber');
    print('  - shift: $_shiftDesc');
    print('  - isAdmin: $_isAdmin');
  }

  @override
  void initState() {
    super.initState();

    print('🔵 EmployeeHome initState started');
    print('Employee ID: ${widget.employeeId}');
    print('Employee Data: ${widget.employeeData}');

    _extractEmployeeData();

    try {
      _empcd = _getEmpcdFromEmployeeData();
      print('Empcd from data: $_empcd');

      if (_empcd != null && _empcd!.isNotEmpty) {
        print('✅ Using empcd: $_empcd');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _loadHeaderMenu(_empcd!);
          if (!_hasAttemptedImageLoad) {
            _loadEmployeeImage();
          }
        });
      } else {
        print('⚠️ empcd not found');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _fetchAndLoadEmpcd();
        });
      }

      print('🔵 EmployeeHome initState completed');
    } catch (e, stack) {
      print('❌ Error in initState: $e');
      print('Stack trace: $stack');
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

        if (employeeData['empno'] != null) {
          widget.employeeData['empno'] = employeeData['empno'].toString();
        }

        if (_empcd != null && _empcd!.isNotEmpty) {
          print('✅ Found empid from API: $_empcd');
          widget.employeeData['empid'] = _empcd;
          _loadHeaderMenu(_empcd!);
          if (!_hasAttemptedImageLoad) {
            _loadEmployeeImage();
          }
          return;
        }
      }

      print('⚠️ Could not find empid, using employeeId as fallback');
      _empcd = widget.employeeId;
      _loadHeaderMenu(_empcd!);
      if (!_hasAttemptedImageLoad) {
        _loadEmployeeImage();
      }
    } catch (e) {
      print('❌ Error fetching empid: $e');
      _empcd = widget.employeeId;
      _loadHeaderMenu(_empcd!);
      if (!_hasAttemptedImageLoad) {
        _loadEmployeeImage();
      }
    }
  }

  Future<void> _loadEmployeeImage() async {
    if (_hasAttemptedImageLoad) {
      print('⏭️ Image already attempted, skipping');
      return;
    }

    _hasAttemptedImageLoad = true;

    String? empno =
        widget.employeeData['empno']?.toString() ??
        widget.employeeData['EMPNO']?.toString() ??
        widget.employeeData['Empno']?.toString();

    if (empno == null || empno.isEmpty) {
      print('⚠️ No empno found for image loading');
      setState(() {
        _imageError = 'No employee number available';
        _isLoadingImage = false;
      });
      return;
    }

    print('🔄 Loading image for empno: $empno');

    if (!mounted) return;

    setState(() {
      _isLoadingImage = true;
      _imageError = null;
    });

    final loadingTimer = Timer(const Duration(seconds: 5), () {
      if (mounted && _isLoadingImage) {
        setState(() {
          _isLoadingImage = false;
          _imageError = 'Image loading timeout';
        });
      }
    });

    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          responseType: ResponseType.json,
        ),
      );

      final imageUrl =
          'https://ifayacapi.theworkpc.com/api/reports/searchEmployee/$empno';
      print('📡 Fetching image from: $imageUrl');

      final response = await dio.get(imageUrl);

      loadingTimer.cancel();

      if (!mounted) return;

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response data type: ${response.data.runtimeType}');

      if (response.statusCode == 200) {
        // Debug the response structure
        print(
          '📥 Response keys: ${response.data is Map ? (response.data as Map).keys : 'Not a Map'}',
        );

        if (response.data is Map) {
          final data = response.data as Map;

          // Check for direct image data first
          if (data['ImageStream'] != null) {
            print('✅ Found ImageStream in response');
            final imageStream = data['ImageStream'];

            if (imageStream is Map && imageStream['data'] != null) {
              print('✅ Found image data in ImageStream');
              final imageData = imageStream['data'];

              if (imageData is List) {
                print('✅ Image data is List with length: ${imageData.length}');
                final Uint8List bytes = Uint8List.fromList(
                  List<int>.from(imageData),
                );

                if (bytes.isNotEmpty) {
                  setState(() {
                    _employeeImage = bytes;
                    _isLoadingImage = false;
                    _imageError = null;
                  });
                  print(
                    '✅ Image loaded successfully, size: ${bytes.length} bytes',
                  );
                  return;
                }
              } else {
                print('⚠️ Image data is not a List: ${imageData.runtimeType}');
              }
            }
          }

          // Check recordsets structure
          if (data['recordsets'] != null &&
              data['recordsets'] is List &&
              (data['recordsets'] as List).isNotEmpty) {
            final recordsets = data['recordsets'] as List;
            print('📥 recordsets length: ${recordsets.length}');

            if (recordsets[0] is List && (recordsets[0] as List).isNotEmpty) {
              final employeeData = (recordsets[0] as List)[0] as Map;
              print('📥 Employee data keys: ${employeeData.keys}');

              if (employeeData['ImageStream'] != null) {
                final imageStream = employeeData['ImageStream'];

                if (imageStream is Map && imageStream['data'] != null) {
                  final imageData = imageStream['data'];

                  if (imageData is List) {
                    print(
                      '✅ Found image in recordsets, length: ${imageData.length}',
                    );
                    final Uint8List bytes = Uint8List.fromList(
                      List<int>.from(imageData),
                    );

                    if (bytes.isNotEmpty) {
                      setState(() {
                        _employeeImage = bytes;
                        _isLoadingImage = false;
                        _imageError = null;
                      });
                      print('✅ Image loaded successfully from recordsets');
                      return;
                    }
                  }
                }
              }
            }
          }
        }

        print('⚠️ No image data found in response');
        setState(() {
          _isLoadingImage = false;
          _imageError = 'No image data in response';
        });
      } else {
        print('❌ HTTP Error: ${response.statusCode}');
        setState(() {
          _isLoadingImage = false;
          _imageError = 'HTTP Error: ${response.statusCode}';
        });
      }
    } on DioException catch (e) {
      loadingTimer.cancel();
      print('❌ DioException: ${e.message}');
      print('❌ DioException type: ${e.type}');

      String errorMessage;
      if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'Connection timeout';
      } else if (e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'Receive timeout';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'No internet connection';
      } else {
        errorMessage = 'Network error: ${e.message}';
      }

      if (mounted) {
        setState(() {
          _isLoadingImage = false;
          _imageError = errorMessage;
        });
      }
    } catch (e, stack) {
      loadingTimer.cancel();
      print('❌ Unexpected error: $e');
      print('❌ Stack trace: $stack');

      if (mounted) {
        setState(() {
          _isLoadingImage = false;
          _imageError = 'Unexpected error: $e';
        });
      }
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

  // Future<void> _loadSubMenuWithRetry(int menuId) async {
  //   _menuRetryCount[menuId] = (_menuRetryCount[menuId] ?? 0) + 1;
  //
  //   await _loadSubMenu(menuId);
  //
  //   if (subMenuMap[menuId]?.isEmpty == true && _menuRetryCount[menuId]! < _maxRetries) {
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Failed to load menu. Tap to retry.', style: GoogleFonts.inter()),
  //           backgroundColor: accentGold,
  //           duration: const Duration(seconds: 3),
  //           action: SnackBarAction(
  //             label: 'RETRY',
  //             textColor: Colors.white,
  //             onPressed: () => _loadSubMenuWithRetry(menuId),
  //           ),
  //         ),
  //       );
  //     }
  //   }
  // }

  // Future<void> _loadSubMenu(int mainMenuId) async {
  //
  //   if (_loadingSubMenus.contains(mainMenuId)) {
  //     print('⚠️ Submenu $mainMenuId already loading');
  //     return;
  //   }
  //
  //   setState(() {
  //     isLoadingSubMenu = true;
  //     loadingMenuId = mainMenuId;
  //   });
  //
  //   _loadingTimeoutTimer?.cancel();
  //   _loadingTimeoutTimer = Timer(const Duration(seconds: 15), () {
  //     if (mounted && isLoadingSubMenu) {
  //       setState(() {
  //         isLoadingSubMenu = false;
  //         loadingMenuId = null;
  //         subMenuMap[mainMenuId] = [];
  //       });
  //       _showError('Loading menu timed out. Please try again.');
  //     }
  //   });
  //
  //   _loadingSubMenus.add(mainMenuId);
  //
  //   try {
  //     if (_empcd == null || _empcd!.isEmpty) {
  //       _empcd = _getEmpcdFromEmployeeData() ?? widget.employeeId;
  //     }
  //
  //     print('🔄 Loading submenu for menu ID: $mainMenuId');
  //
  //     // final data = await AuthApi.getSubMenu(empno, normalizedCategory).timeout(
  //     //   const Duration(seconds: 10),
  //     //   onTimeout: () {
  //     //     print('⏰ Submenu $mainMenuId timeout');
  //     //     return {
  //     //       'recordsets': [[]],
  //     //       'message': 'Timeout',
  //     //     };
  //     //   },
  //     // );
  //
  //     _loadingTimeoutTimer?.cancel();
  //
  //     // if (!_isValidApiResponse(data)) {
  //     //   print('⚠️ Invalid API response for submenu $mainMenuId');
  //     //   if (mounted) {
  //     //     setState(() {
  //     //       subMenuMap[mainMenuId] = [];
  //     //       isLoadingSubMenu = false;
  //     //       loadingMenuId = null;
  //     //     });
  //     //   }
  //     //   return;
  //     // }
  //
  //     final subMenuItems = data!['recordsets'][0] ?? [];
  //     print('✅ Loaded ${subMenuItems.length} submenu items for menu $mainMenuId');
  //
  //     if (mounted) {
  //       setState(() {
  //         subMenuMap[mainMenuId] = subMenuItems;
  //         isLoadingSubMenu = false;
  //         loadingMenuId = null;
  //       });
  //     }
  //   } catch (e) {
  //     print('❌ Error loading submenu for $mainMenuId: $e');
  //     _loadingTimeoutTimer?.cancel();
  //     if (mounted) {
  //       setState(() {
  //         subMenuMap[mainMenuId] = [];
  //         isLoadingSubMenu = false;
  //         loadingMenuId = null;
  //       });
  //       _showError('Failed to load menu items');
  //     }
  //   } finally {
  //     _loadingSubMenus.remove(mainMenuId);
  //   }
  // }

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

  @override
  void dispose() {
    _loadingTimeoutTimer?.cancel();
    super.dispose();
  }

  bool get isMobile => MediaQuery.of(context).size.width < 600;
  bool get isTablet =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1200;
  bool get isDesktop => MediaQuery.of(context).size.width >= 1200;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: backgroundColor,
      drawer: _buildDrawer(),
      appBar: AppBar(
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.all(5.0),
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
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isAdmin ? Icons.admin_panel_settings : Icons.dashboard_rounded,
              size: 28,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isAdmin ? 'Admin Dashboard' : 'Employee Dashboard',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: isMobile ? 17 : 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (!isMobile)
                  Text(
                    'ID: $_empId',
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
      body: _buildMainContent(),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: backgroundColor,
      child: Column(
        children: [
          _buildDrawerHeader(),
          Expanded(child: _buildMenuList()),
          _buildLogoutSection(),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader() {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        _showEmployeeDetails(context);
      },
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [primaryDark, secondaryDark],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.all(18.0),
              child: Row(
                children: [
                  _buildImageWidget(73, isCircle: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _empName,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_designation != 'N/A')
                          Text(
                            _designation,
                            style: GoogleFonts.inter(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 12,
                            ),
                          ),
                        Text(
                          'ID: $_empId',
                          style: GoogleFonts.inter(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 11,
                          ),
                        ),
                      ],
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

  Widget _buildMenuList() {
    if (isLoadingMenu) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LoadingAnimationWidget.inkDrop(size: 60, color: primaryDark),
            const SizedBox(height: 16),
            Text(
              'Loading menu...',
              style: GoogleFonts.inter(color: textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              'Using empcd: ${_empcd ?? "Not found"}',
              style: GoogleFonts.inter(color: textSecondary, fontSize: 12),
            ),
          ],
        ),
      );
    }

    if (headerMenu.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.menu_open, size: 48, color: textSecondary),
            const SizedBox(height: 16),
            Text(
              'No menu items available',
              style: GoogleFonts.inter(color: textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'empcd used: ${_empcd ?? "Not found"}',
              style: GoogleFonts.inter(color: textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                if (_empcd != null) {
                  _loadHeaderMenu(_empcd!);
                } else {
                  _fetchAndLoadEmpcd();
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: primaryDark),
              child: const Text('Retry Loading Menu'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: headerMenu.length,
      itemBuilder: (context, index) {
        final menuItem = headerMenu[index];
        final menuId = menuItem['MENUID'] as int;
        final menuName = _toTitleCase(
          menuItem['MODULEDISPLAYNAME']?.toString() ?? 'Unknown Menu',
        );
        final hasSubMenu =
            subMenuMap.containsKey(menuId) && subMenuMap[menuId]!.isNotEmpty;
        return _buildExpandableMenuTile(
          menuId: menuId,
          menuName: menuName,
          hasSubMenu: hasSubMenu,
        );
      },
    );
  }

  Widget _buildExpandableMenuTile({
    required int menuId,
    required String menuName,
    required bool hasSubMenu,
  }) {
    bool needsToLoadSubMenu = !subMenuMap.containsKey(menuId);
    bool isLoadingThisSubMenu = loadingMenuId == menuId && isLoadingSubMenu;

    return Card(
      color: surfaceColor,
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: primaryDark.withOpacity(0.1),
          highlightColor: primaryDark.withOpacity(0.05),
        ),
        child: ExpansionTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: primaryDark.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(child: _buildMenuIcon(menuId)),
          ),
          title: Text(
            menuName,
            style: GoogleFonts.lato(
              color: neutralBlack,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          trailing: isLoadingThisSubMenu
              ? null
              : Icon(Icons.keyboard_arrow_down, color: accentGold, size: 24),
          initiallyExpanded: false,
          onExpansionChanged: (expanded) async {
            if (expanded && needsToLoadSubMenu && !isLoadingThisSubMenu) {
              print('📱 Expanding menu $menuId, loading submenu...');
              // await _loadSubMenuWithRetry(menuId);
            }
          },
          children: [
            if (isLoadingThisSubMenu)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: Center(
                  child: Column(
                    children: [
                      SizedBox(
                        width: 30,
                        height: 30,
                        child: LoadingAnimationWidget.flickr(
                          size: 30,
                          leftDotColor: accentGold,
                          rightDotColor: primaryDark,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Loading menu items...',
                        style: GoogleFonts.inter(
                          color: textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (subMenuMap.containsKey(menuId) &&
                subMenuMap[menuId]!.isNotEmpty)
              ...subMenuMap[menuId]!.map((subItem) {
                final subMenuName = _toTitleCase(
                  subItem['MODULEDISPLAYNAME']?.toString() ?? 'Unknown Submenu',
                );

                final moduleCode = subItem['MODULECODE']?.toString();

                return Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.transparent,
                  ),
                  child: Card(
                    elevation: 03,
                    color: Colors.white,
                    child: ListTile(
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: primaryDark.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: _buildModuleIcon(moduleCode ?? ''),
                        ),
                      ),
                      title: Text(
                        _toTitleCase(subMenuName),
                        style: GoogleFonts.poppins(
                          color: neutralBlack,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _handleSubMenuClick(subItem);
                      },
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                    ),
                  ),
                );
              }).toList()
            else if (!isLoadingThisSubMenu &&
                subMenuMap.containsKey(menuId) &&
                subMenuMap[menuId]!.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.info_outline, color: textSecondary, size: 24),
                      const SizedBox(height: 8),
                      Text(
                        'No items available',
                        style: GoogleFonts.inter(
                          color: textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: accentGold.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.logout, color: accentGold, size: 22),
        ),
        title: Text(
          'Logout',
          style: GoogleFonts.poppins(
            color: accentGold,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        onTap: () {
          Navigator.of(context).pop();
          Future.delayed(const Duration(milliseconds: 300), () {
            _showLogoutConfirmation();
          });
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
    );
  }

  void _handleSubMenuClick(Map<String, dynamic> subMenuItem) {
    final moduleName =
        subMenuItem['MODULEDISPLAYNAME']?.toString() ?? 'Unknown Module';
    final moduleCode = subMenuItem['MODULECODE']?.toString() ?? '';
    final menuId = subMenuItem['MENUID']?.toString() ?? '';

    print('📋 SubMenu Clicked:');
    print('  Name: $moduleName');
    print('  Code: $moduleCode');
    print('  Menu ID: $menuId');

    if (moduleName.toLowerCase().contains('my schedule') ||
        moduleName.toLowerCase().contains('myschedule') ||
        moduleName.toLowerCase().contains('my shedule')) {
      print('✅ Navigating to My Schedule');
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MyScheduleScreen(
            employeeId: widget.employeeId,
            employeeData: widget.employeeData,
          ),
        ),
      );
      return;
    }

    if (moduleName.toLowerCase().contains('my attendance')) {
      print('✅ Navigating to My Attendance');
      _showInfo('My Attendance module coming soon');
      return;
    }

    switch (menuId) {
      case '2028':
        if (moduleName.toLowerCase().contains('schedule')) {
          print('✅ Navigating to Schedule All');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  ScheduleRotation(employeeId: widget.employeeId),
            ),
          );
        } else {
          _showUnderDevelopment(moduleName);
        }
        break;

      case '2038':
        if (moduleName.toLowerCase().contains('schedule selected')) {
          print('✅ Navigating to Schedule Selected');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Shift_Rotation(
                employeeId: widget.employeeId,
                employeeData: widget.employeeData,
              ),
            ),
          );
        } else {
          _showUnderDevelopment(moduleName);
        }
        break;

      case '2048':
        if (moduleName.toLowerCase().contains('update schedule')) {
          print('✅ Navigating to Update Schedule');
        } else {
          _showUnderDevelopment(moduleName);
        }
        break;

      case '2058':
        print('✅ Navigating to Wages Allocation');
        break;

      case '2068':
        print('✅ Navigating to Allocation Summary');
        break;

      default:
        _handleDefaultSubMenuClick(subMenuItem);
    }
  }

  String _toTitleCase(String text) {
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

  Widget _buildMainContent() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        children: [
          Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(isMobile ? 20 : 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [primaryDark, secondaryDark],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildImageWidget(70, isCircle: false),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome,',
                              style: GoogleFonts.inter(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              _empName,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: isMobile ? 18 : 22,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (_designation != 'N/A')
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: accentGold.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _designation,
                                  style: GoogleFonts.inter(
                                    color: accentGold,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            if (_imageError != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '⚠️ $_imageError',
                                  style: GoogleFonts.inter(
                                    color: Colors.orangeAccent,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 16 : 20),
              child: Column(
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
                        child: Icon(
                          Icons.person_outline,
                          color: primaryDark,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Employee Information',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: primaryDark,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Basic Details',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: primaryDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildDetailRow('Employee ID', _empId),
                        _buildDetailRow('Employee Code', _empCode),
                        _buildDetailRow('Employee Number', _empNumber),
                        _buildDetailRow('Division', _divisionName),
                      ],
                    ),
                  ),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Work Details',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: primaryDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildDetailRow('Designation', _designation),
                        _buildDetailRow('Department', _department),
                        _buildDetailRow('Shift', _shiftDesc),
                      ],
                    ),
                  ),

                  if (_email.isNotEmpty || _mobile.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Contact Details',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: primaryDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (_email.isNotEmpty)
                            _buildDetailRow('Email', _email),
                          if (_mobile.isNotEmpty)
                            _buildDetailRow('Mobile', _mobile),
                        ],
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: neutralBlack,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEmployeeDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
            ),
            child: SingleChildScrollView(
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
                        child: Icon(Icons.person, color: primaryDark, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Employee Details',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: primaryDark,
                            ),
                          ),
                          Text(
                            _empName,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  _buildDetailRow('Employee ID', _empId),
                  _buildDetailRow('Employee Code', _empCode),
                  _buildDetailRow('Employee Number', _empNumber),
                  _buildDetailRow('Division', _divisionName),
                  _buildDetailRow('Designation', _designation),
                  _buildDetailRow('Department', _department),
                  _buildDetailRow('Shift', _shiftDesc),
                  if (_email.isNotEmpty) _buildDetailRow('Email', _email),
                  if (_mobile.isNotEmpty) _buildDetailRow('Mobile', _mobile),

                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryDark,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        'Close',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showLogoutConfirmation() {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
    Future.delayed(const Duration(milliseconds: 300), () {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(
              'Logout Confirmation',
              style: GoogleFonts.poppins(
                color: neutralBlack,
                fontWeight: FontWeight.w600,
              ),
            ),
            content: Text(
              'Are you sure you want to logout?',
              style: GoogleFonts.inter(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.inter(color: textSecondary),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _performLogout();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentGold,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Logout',
                  style: GoogleFonts.inter(color: Colors.white),
                ),
              ),
            ],
          );
        },
      );
    });
  }

  void _performLogout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (Route<dynamic> route) => false,
    );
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

  Widget _buildMenuIcon(int menuId) {
    switch (menuId) {
      case 1:
        return Icon(Icons.rotate_left, color: primaryDark, size: 22);
      case 2:
        return Icon(Icons.people, color: primaryDark, size: 22);
      case 3:
        return Icon(Icons.business, color: primaryDark, size: 22);
      case 4:
        return Icon(Icons.badge, color: primaryDark, size: 22);
      default:
        return ImageIcon(
          AssetImage('assets/app.png'),
          color: primaryDark,
          size: 22,
        );
    }
  }

  Widget _buildModuleIcon(String moduleCode) {
    switch (moduleCode) {
      case '181':
        return Icon(Icons.rotate_left, color: primaryDark, size: 20);
      case '182':
        return Icon(Icons.people, color: primaryDark, size: 20);
      case '183':
        return Icon(Icons.business, color: primaryDark, size: 20);
      case '184':
        return Icon(Icons.badge, color: primaryDark, size: 20);
      default:
        return ImageIcon(
          AssetImage('assets/list.png'),
          color: primaryDark.withValues(alpha: 0.8),
          size: 20,
        );
    }
  }

  void _handleDefaultSubMenuClick(Map<String, dynamic> subMenuItem) {
    final moduleName =
        subMenuItem['MODULEDISPLAYNAME']?.toString() ?? 'Unknown Module';
    final moduleCode = subMenuItem['MODULECODE']?.toString() ?? '';

    if (moduleName.toLowerCase().contains('my schedule') ||
        moduleName.toLowerCase().contains('myschedule') ||
        moduleName.toLowerCase().contains('my shedule')) {
      print('✅ Detected My Schedule module');
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MyScheduleScreen(
            employeeId: widget.employeeId,
            employeeData: widget.employeeData,
          ),
        ),
      );
      return;
    }

    if (moduleName.toLowerCase().contains('my attendance')) {
      print('✅ Detected My Attendance module');
      _showInfo('My Attendance module coming soon');
      return;
    }

    if (moduleName.toLowerCase().contains('monthly') &&
        moduleName.toLowerCase().contains('schedule')) {
      print(
        '✅ Detected Monthly Schedule module, navigating to ScheduleRotation',
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ScheduleRotation(employeeId: widget.employeeId),
        ),
      );
      return;
    }

    if (moduleName.toLowerCase().contains('schedule') ||
        moduleName.toLowerCase().contains('rotation') ||
        subMenuItem['MODULENAME']?.toString().toLowerCase().contains(
              'schedule',
            ) ==
            true ||
        subMenuItem['MODULENAME']?.toString().toLowerCase().contains(
              'rotation',
            ) ==
            true) {
      print(
        '✅ Detected schedule/rotation module, navigating to ScheduleRotation',
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ScheduleRotation(employeeId: widget.employeeId),
        ),
      );
      return;
    }

    switch (moduleCode) {
      case '181':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ScheduleRotation(employeeId: widget.employeeId),
          ),
        );
        break;

      case '182':
        if (moduleName.toLowerCase().contains('premises') ||
            subMenuItem['MODULENAME']?.toString().toLowerCase().contains(
                  'premises',
                ) ==
                true) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => PremisesJobsScreen()),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DesignationSearchScreen()),
          );
        }
        break;

      case '183':
        if (moduleName.toLowerCase().contains('manage') ||
            subMenuItem['MODULENAME']?.toString().toLowerCase().contains(
                  'manage',
                ) ==
                true) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => PremisesManagementScreen()),
          );
        } else {
          _showUnderDevelopment(moduleName);
        }
        break;

      case '184':
        if (moduleName.toLowerCase().contains('department') ||
            moduleName.toLowerCase().contains('division') ||
            subMenuItem['MODULENAME']?.toString().toLowerCase().contains(
                  'department',
                ) ==
                true) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DesignationSearchScreen()),
          );
        } else {
          _showUnderDevelopment(moduleName);
        }
        break;

      default:
        _showInfo('Module $moduleName is not implemented yet');
    }
  }

  void _showUnderDevelopment(String moduleName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.build, color: accentGold),
              const SizedBox(width: 10),
              Text(
                'Under Development',
                style: GoogleFonts.poppins(color: neutralBlack),
              ),
            ],
          ),
          content: Text(
            'The $moduleName module is currently under development and will be available soon.',
            style: GoogleFonts.inter(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK', style: GoogleFonts.inter(color: primaryDark)),
            ),
          ],
        );
      },
    );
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
              print('❌ Image memory error: $error');
              return _buildFallbackText(size);
            },
          ),
        ),
      );
    }

    if (_imageError != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isCircle ? size / 2 : 15),
          border: Border.all(color: Colors.red, width: 2),
        ),
        child: Center(
          child: Icon(Icons.error_outline, color: Colors.red, size: size * 0.4),
        ),
      );
    }

    return _buildFallbackContainer(size, isCircle);
  }

  Widget _buildFallbackText(double size) {
    return Center(
      child: Text(
        _empName.isNotEmpty ? _empName[0].toUpperCase() : 'E',
        style: GoogleFonts.poppins(
          color: primaryDark,
          fontSize: size * 0.4,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildFallbackContainer(double size, bool isCircle) {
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
          _empName.isNotEmpty ? _empName[0].toUpperCase() : 'E',
          style: GoogleFonts.poppins(
            color: primaryDark,
            fontSize: size * 0.4,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
