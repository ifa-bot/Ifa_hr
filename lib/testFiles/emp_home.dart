// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yateem_app/resposives/employeeHomeTab.dart';
import 'package:yateem_app/resposives/employee_profile.dart';
import 'package:yateem_app/resposives/shiftRotaionDesktop.dart';
import 'package:yateem_app/resposives/wages_allocation_search.dart';
import 'package:yateem_app/testFiles/deprtEmp.dart';
import 'package:yateem_app/testFiles/emp_rate_all.dart';

import '../api/auth_api.dart';
import '../screens/admin/schedule_rotation_page.dart';
import '../screens/employee/mySchedules.dart';

class MenuRouter {
  static void navigate(
    BuildContext context,
    Map<String, dynamic> item,
    String employeeId,
    dynamic employeeData,
  ) {
    final menuId = item['MENUID']?.toString();

    final Map<String, Widget Function()> routes = {
      '1018': () =>
          MyScheduleScreen(employeeId: employeeId, employeeData: employeeData),

      '2028': () => EnterpriseStaffApp(),

      // '2038': () => ShiftRotationResponsive(
      //   employeeId: employeeId,
      //   employeeData: employeeData,
      // ),
      '2048': () => ShiftRotationResponsive(
        employeeId: employeeId,
        employeeData: employeeData,
      ),
      '2038': () => EmployeeRateManagementPage(
        // Add this new route
        // empcd:
        //     employeeData['empcd']?.toString() ??
        //     employeeData['EMPCD']?.toString() ??
        //     '',
        // empName:
        //     employeeData['empname']?.toString() ??
        //     employeeData['EMPNAME']?.toString() ??
        //     'Employee',
      ),
      '2058': () => WagesInitialPopup(),
    };

    if (routes.containsKey(menuId)) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => routes[menuId]!()),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("No route for MENUID: $menuId")));
    }
  }
}

class EmployeeHomeNewTest extends StatefulWidget {
  final String employeeId;
  final Map<String, dynamic> employeeData;

  const EmployeeHomeNewTest({
    super.key,
    required this.employeeId,
    required this.employeeData,
  });

  @override
  State<EmployeeHomeNewTest> createState() => _EmployeeHomeNewTestState();
}

class _EmployeeHomeNewTestState extends State<EmployeeHomeNewTest>
    with
        AutomaticKeepAliveClientMixin,
        WidgetsBindingObserver,
        TickerProviderStateMixin {
  final Color primaryDark = const Color(0xFF1E2A5A);
  final Color primaryLight = const Color(0xFF3A4A7A);
  final Color accentGold = const Color(0xFFD4AF37);
  final Color accentGoldLight = const Color(0xFFE5C87C);
  final Color neutralBlack = const Color(0xFF1E1E2C);
  final Color backgroundColor = const Color(0xFFF8F9FC);
  final Color surfaceColor = Colors.white;
  final Color borderColor = const Color(0xFFE9ECF5);
  final Color textPrimary = const Color(0xFF2C3E50);
  final Color textSecondary = const Color(0xFF7F8C8D);
  final Color successColor = const Color(0xFF27AE60);
  final Color warningColor = const Color(0xFFF39C12);
  final Color dangerColor = const Color(0xFFE74C3C);

  Uint8List? _employeeImage;
  bool _isLoadingImage = false;
  bool _hasAttemptedImageLoad = false;
  int _imageRetryCount = 0;
  final int _maxImageRetries = 3;

  bool isLoadingSubMenu = false;

  Timer? _loadingTimeoutTimer;
  bool isLoadingMenu = false;
  List<dynamic> headerMenu = [];
  String? loadingMenuCategory;
  Map<String, List<dynamic>> subMenuMap = {};
  final Set<String> _loadingSubMenus = {};
  String _normalizeCategory(dynamic value) {
    return value?.toString().trim() ?? '';
  }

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

  late double _infoPanelWidth;
  late int _mainContentFlex;
  late int _gridCrossAxisCount;
  late double _gridChildAspectRatio;
  late double _contentPadding;
  late double _headerFontSize;
  late double _titleFontSize;
  late TabController _tabController;
  @override
  bool get wantKeepAlive => true;

  void _extractEmployeeData() {
    print('📊 Desktop - Extracting employee data');

    _empId =
        widget.employeeData['empid']?.toString() ??
        widget.employeeData['EMPID']?.toString() ??
        widget.employeeData['employeeId']?.toString() ??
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

    print('✅ Desktop - Extracted data:');
    print('   - Name: $_empName');
    print('   - empcd: $_empCode');
    print('   - empno: $_empNumber');
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _extractEmployeeData();

    // Initialize TabController with TickerProviderStateMixin
    _tabController = TabController(length: 5, vsync: this);

    print(
      '📊 Desktop - Available employeeData keys: ${widget.employeeData.keys.toList()}',
    );
    print('📊 Desktop - empcd: $_empCode, empno: $_empNumber');

    if ((_empCode.isNotEmpty) || (_empNumber.isNotEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadHeaderMenu();
        _loadEmployeeImage();
      });
    } else {
      print('⚠️ No empcd or empno found for menu loading');
      setState(() {
        headerMenu = [];
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateResponsiveValues();
  }

  void _updateResponsiveValues() {
    final screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth >= 1600) {
      _infoPanelWidth = 360;
      _mainContentFlex = 4;
      _gridCrossAxisCount = 4;
      _gridChildAspectRatio = 1.1;
      _contentPadding = 40;
      _headerFontSize = 36;
      _titleFontSize = 20;
    } else if (screenWidth >= 1200) {
      _infoPanelWidth = 320;
      _mainContentFlex = 3;
      _gridCrossAxisCount = 4;
      _gridChildAspectRatio = 1.0;
      _contentPadding = 32;
      _headerFontSize = 32;
      _titleFontSize = 18;
    } else {
      _infoPanelWidth = 280;
      _mainContentFlex = 2;
      _gridCrossAxisCount = 3;
      _gridChildAspectRatio = 0.9;
      _contentPadding = 24;
      _headerFontSize = 28;
      _titleFontSize = 16;
    }
  }

  @override
  void dispose() {
    _tabController.dispose(); // Dispose the tab controller
    WidgetsBinding.instance.removeObserver(this);
    _loadingTimeoutTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadEmployeeImage() async {
    if (_hasAttemptedImageLoad && _employeeImage != null) return;
    _hasAttemptedImageLoad = true;

    String? empno =
        widget.employeeData['empno']?.toString() ??
        widget.employeeData['EMPNO']?.toString() ??
        widget.employeeData['empcd']?.toString();

    if (empno == null || empno.isEmpty) {
      print('⚠️ No empno found for image loading');
      return;
    }

    print('🔄 Loading image for empno: $empno');
    setState(() {
      _isLoadingImage = true;
    });

    final loadingTimer = Timer(const Duration(seconds: 8), () {
      if (mounted && _isLoadingImage) {
        setState(() {
          _isLoadingImage = false;
        });
        _retryImageLoad();
      }
    });

    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          responseType: ResponseType.json,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      final response = await dio.get(
        'https://ifayacapi.theworkpc.com/api/reports/searchEmployee/$empno',
      );

      loadingTimer.cancel();

      if (!mounted) return;

      if (response.statusCode == 200 && response.data != null) {
        Uint8List? imageBytes;

        if (response.data is Map) {
          final data = response.data as Map;

          if (data['ImageStream'] != null) {
            final imageStream = data['ImageStream'];
            if (imageStream is Map && imageStream['data'] != null) {
              final imageData = imageStream['data'];
              if (imageData is List) {
                imageBytes = Uint8List.fromList(List<int>.from(imageData));
              }
            }
          }

          if (imageBytes == null && data['recordsets'] != null) {
            final recordsets = data['recordsets'] as List;
            if (recordsets.isNotEmpty && recordsets[0] is List) {
              final firstRecord = recordsets[0] as List;
              if (firstRecord.isNotEmpty) {
                final employeeData = firstRecord[0] as Map;
                if (employeeData['ImageStream'] != null) {
                  final imageStream = employeeData['ImageStream'];
                  if (imageStream is Map && imageStream['data'] != null) {
                    final imageData = imageStream['data'];
                    if (imageData is List) {
                      imageBytes = Uint8List.fromList(
                        List<int>.from(imageData),
                      );
                    }
                  }
                }
              }
            }
          }
        }

        if (imageBytes != null && imageBytes.isNotEmpty) {
          setState(() {
            _employeeImage = imageBytes;
            _isLoadingImage = false;
            _imageRetryCount = 0;
          });
        } else {
          setState(() {
            _isLoadingImage = false;
          });
        }
      } else {
        setState(() {
          _isLoadingImage = false;
        });
        _retryImageLoad();
      }
    } on DioException {
      loadingTimer.cancel();
      setState(() {
        _isLoadingImage = false;
      });
      _retryImageLoad();
    } catch (e) {
      loadingTimer.cancel();
      setState(() {
        _isLoadingImage = false;
      });
      _retryImageLoad();
    }
  }

  void _retryImageLoad() {
    if (_imageRetryCount < _maxImageRetries && mounted) {
      _imageRetryCount++;
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          _hasAttemptedImageLoad = false;
          _loadEmployeeImage();
        }
      });
    }
  }

  Future<void> _loadHeaderMenu() async {
    if (!mounted) return;
    setState(() => isLoadingMenu = true);

    try {
      final empcd =
          widget.employeeData['empcd']?.toString() ??
          widget.employeeData['EMPCD']?.toString();
      final empno =
          widget.employeeData['empno']?.toString() ??
          widget.employeeData['EMPNO']?.toString();

      print('📡 Attempting to load header menu');
      print('   - empcd: $empcd');
      print('   - empno: $empno');

      Map<String, dynamic>? data;
      String usedIdentifier = '';
      bool foundData = false;

      if (empno != null && empno.isNotEmpty && !foundData) {
        print('📡 Trying with empno: $empno');
        try {
          data = await AuthApi.getHeaderMenu(empno);
          usedIdentifier = empno;

          if (data != null &&
              data['recordsets'] != null &&
              data['recordsets'] is List &&
              data['recordsets'].isNotEmpty &&
              (data['recordsets'][0] as List).isNotEmpty) {
            print('✅ Menu data found with empno: $empno');
            foundData = true;
          } else {
            print('⚠️ No menu data with empno: $empno');
            data = null;
          }
        } catch (e) {
          print('❌ Error with empno: $e');
          data = null;
        }
      }

      if (!foundData && empcd != null && empcd.isNotEmpty) {
        print('📡 Trying with empcd: $empcd');
        try {
          data = await AuthApi.getHeaderMenu(empcd);
          usedIdentifier = empcd;

          if (data != null &&
              data['recordsets'] != null &&
              data['recordsets'] is List &&
              data['recordsets'].isNotEmpty &&
              (data['recordsets'][0] as List).isNotEmpty) {
            print('✅ Menu data found with empcd: $empcd');
            foundData = true;
          } else {
            print('⚠️ No menu data with empcd: $empcd');
            data = null;
          }
        } catch (e) {
          print('❌ Error with empcd: $e');
          data = null;
        }
      }

      if (data != null && mounted) {
        List<dynamic> menuItems = [];

        if (data['recordsets'] != null &&
            data['recordsets'] is List &&
            data['recordsets'].isNotEmpty) {
          final firstRecordset = data['recordsets'][0];
          if (firstRecordset is List) {
            menuItems = firstRecordset;
            print(
              '✅ Found ${menuItems.length} menu items using $usedIdentifier',
            );
          }
        } else if (data['recordset'] != null && data['recordset'] is List) {
          menuItems = data['recordset'] as List;
          print('✅ Found ${menuItems.length} menu items using $usedIdentifier');
        }

        setState(() {
          headerMenu = menuItems;
        });
      } else {
        print('⚠️ No menu data found for user');
        setState(() {
          headerMenu = [];
        });
      }
    } catch (e) {
      print('❌ Error loading header menu: $e');
      setState(() {
        headerMenu = [];
      });
    } finally {
      if (mounted) {
        setState(() => isLoadingMenu = false);
      }
    }
  }

  Future<void> _loadSubMenu(String category) async {
    final normalizedCategory = _normalizeCategory(category);
    if (normalizedCategory.isEmpty ||
        _loadingSubMenus.contains(normalizedCategory) ||
        !mounted) {
      return;
    }

    setState(() {
      isLoadingSubMenu = true;
      loadingMenuCategory = normalizedCategory;
    });

    _loadingSubMenus.add(normalizedCategory);
    _loadingTimeoutTimer?.cancel();
    _loadingTimeoutTimer = Timer(const Duration(seconds: 15), () {
      if (mounted && isLoadingSubMenu) {
        setState(() {
          isLoadingSubMenu = false;
          loadingMenuCategory = null;
        });
        _loadingSubMenus.remove(normalizedCategory);
      }
    });

    try {
      final empcd =
          widget.employeeData['empcd']?.toString() ??
          widget.employeeData['EMPCD']?.toString();
      final empno =
          widget.employeeData['empno']?.toString() ??
          widget.employeeData['EMPNO']?.toString();

      print('📡 Loading submenu for category: $normalizedCategory');
      print('   - empcd: $empcd');
      print('   - empno: $empno');

      Map<String, dynamic>? data;
      String usedIdentifier = '';
      bool foundData = false;

      if (empno != null && empno.isNotEmpty && !foundData) {
        print(
          '📡 Trying submenu with empno: $empno, category: $normalizedCategory',
        );
        try {
          data = await AuthApi.getSubMenu(empno, normalizedCategory);
          usedIdentifier = empno;

          if (data != null &&
              data['recordsets'] != null &&
              data['recordsets'] is List &&
              data['recordsets'].isNotEmpty &&
              (data['recordsets'][0] as List).isNotEmpty) {
            print('✅ Submenu found with empno: $empno');
            foundData = true;
          } else {
            data = null;
          }
        } catch (e) {
          print('❌ Error with empno: $e');
          data = null;
        }
      }

      if (!foundData && empcd != null && empcd.isNotEmpty) {
        print(
          '📡 Trying submenu with empcd: $empcd, category: $normalizedCategory',
        );
        try {
          data = await AuthApi.getSubMenu(empcd, normalizedCategory);
          usedIdentifier = empcd;

          if (data != null &&
              data['recordsets'] != null &&
              data['recordsets'] is List &&
              data['recordsets'].isNotEmpty &&
              (data['recordsets'][0] as List).isNotEmpty) {
            print('✅ Submenu found with empcd: $empcd');
            foundData = true;
          } else {
            data = null;
          }
        } catch (e) {
          print('❌ Error with empcd: $e');
          data = null;
        }
      }

      _loadingTimeoutTimer?.cancel();

      if (data != null && mounted && foundData) {
        List<dynamic> subMenuItems = [];

        if (data['recordsets'] != null &&
            data['recordsets'] is List &&
            data['recordsets'].isNotEmpty) {
          final firstRecordset = data['recordsets'][0];
          if (firstRecordset is List) {
            subMenuItems = firstRecordset;
          }
        } else if (data['recordset'] != null && data['recordset'] is List) {
          subMenuItems = data['recordset'] as List;
        }

        print(
          '📋 Loaded ${subMenuItems.length} submenu items for category: '
          '$normalizedCategory using $usedIdentifier',
        );

        setState(() {
          subMenuMap[normalizedCategory] = subMenuItems;
        });
      } else {
        print('⚠️ No submenu data found for category: $normalizedCategory');
        setState(() {
          subMenuMap[normalizedCategory] = [];
        });
      }
    } catch (e) {
      print('❌ Error loading submenu: $e');
      setState(() {
        subMenuMap[normalizedCategory] = [];
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoadingSubMenu = false;
          loadingMenuCategory = null;
        });
      }
      _loadingSubMenus.remove(normalizedCategory);
    }
  }

  @override
  Widget build(BuildContext context) {
    final custWidth = MediaQuery.of(context).size.width;
    super.build(context);
    _updateResponsiveValues();

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Row(
        children: [
          Container(
            width: custWidth / 3.8,
            decoration: BoxDecoration(
              color: surfaceColor,
              boxShadow: [
                BoxShadow(
                  color: primaryDark.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(5, 0),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildEnhancedSidebarHeader(),
                Expanded(child: _buildEnhancedNavigationMenu()),
                _buildEnhancedSidebarFooter(),
              ],
            ),
          ),

          // Container(),
          Expanded(flex: _mainContentFlex, child: _buildEnhancedMainContent()),
        ],
      ),
    );
  }

  Widget _buildEnhancedSidebarHeader() {
    return Container(
      padding: EdgeInsets.all(_contentPadding * 0.6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryDark, primaryLight],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Hero(
                tag: 'companyLogo',
                child: Image.asset(
                  'assets/YateemLogo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.white,
                    child: Icon(Icons.business, color: primaryDark),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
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
                      'YATEEM AIR CONDITIONING',
                      style: GoogleFonts.poppins(
                        color: accentGoldLight,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentGold.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _isAdmin ? Icons.admin_panel_settings : Icons.person,
                  color: accentGold,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isAdmin ? 'Administrator' : 'Employee',
                      style: GoogleFonts.inter(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      'ID: $_empCode',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedNavigationMenu() {
    if (isLoadingMenu) {
      return Center(
        child: LoadingAnimationWidget.staggeredDotsWave(
          size: 60,
          color: primaryDark,
        ),
      );
    }

    if (headerMenu.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.menu_open,
              size: 64,
              color: textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No menu items available for this user',
              style: GoogleFonts.inter(color: textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              'Employee Code: $_empCode',
              style: GoogleFonts.inter(color: textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                _loadHeaderMenu();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryDark,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
    }

    print('📋 Header Menu Items Count: ${headerMenu.length}');
    for (var i = 0; i < headerMenu.length; i++) {
      print(
        '  Menu ${i + 1}: ${headerMenu[i]['MODULEDISPLAYNAME']} '
        '(MENUID: ${headerMenu[i]['MENUID']}, CATEGORY: ${headerMenu[i]['CATEGORY']})',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: headerMenu.length,
      itemBuilder: (context, index) {
        final menuItem = headerMenu[index];
        final menuName = _toTitleCase(
          menuItem['MODULEDISPLAYNAME']?.toString() ?? 'Menu',
        );
        final menuCategory = _normalizeCategory(menuItem['CATEGORY']);

        print('🏗️ Building menu: $menuName (CATEGORY: $menuCategory)');

        return AnimationConfiguration.staggeredList(
          position: index,
          duration: const Duration(milliseconds: 500),
          child: SlideAnimation(
            verticalOffset: 50,
            child: FadeInAnimation(
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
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
                child: Theme(
                  data: Theme.of(context).copyWith(
                    dividerColor: Colors.transparent,
                    splashColor: accentGold.withOpacity(0.1),
                  ),
                  child: ExpansionTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryDark.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getMenuIcon(menuName),
                        color: primaryDark,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      menuName,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                    iconColor: accentGold,
                    collapsedIconColor: textSecondary,
                    onExpansionChanged: (expanded) {
                      if (expanded &&
                          menuCategory.isNotEmpty &&
                          !subMenuMap.containsKey(menuCategory)) {
                        print(
                          '🔍 Loading submenu for: $menuName (CATEGORY: $menuCategory)',
                        );
                        _loadSubMenu(menuCategory);
                      }
                    },
                    children: [
                      if (loadingMenuCategory == menuCategory &&
                          isLoadingSubMenu)
                        Container(
                          height: 100,
                          alignment: Alignment.center,
                          child: LoadingAnimationWidget.fourRotatingDots(
                            size: 40,
                            color: accentGold,
                          ),
                        )
                      else if (subMenuMap.containsKey(menuCategory) &&
                          subMenuMap[menuCategory]!.isNotEmpty)
                        ...subMenuMap[menuCategory]!.map((subItem) {
                          final subMenuName = _toTitleCase(
                            subItem['MODULEDISPLAYNAME']?.toString() ?? 'Item',
                          );
                          final hasAccess =
                              subItem['HAS_ACCESS']?.toString() ?? 'Yes';

                          print(
                            '  📌 Submenu: $subMenuName (Access: $hasAccess)',
                          );

                          if (hasAccess == 'No') {
                            return const SizedBox.shrink();
                          }

                          return ListTile(
                            leading: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: accentGold,
                                shape: BoxShape.circle,
                              ),
                            ),
                            title: Text(
                              subMenuName,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                            onTap: () => _handleSubMenuClick(
                              Map<String, dynamic>.from(subItem),
                            ),
                            dense: true,
                            trailing: Icon(
                              Icons.arrow_forward_ios,
                              size: 12,
                              color: textSecondary,
                            ),
                          );
                        }).toList()
                      else if (!isLoadingSubMenu &&
                          subMenuMap.containsKey(menuCategory) &&
                          subMenuMap[menuCategory]!.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'No items available for this menu',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEnhancedSidebarFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: borderColor, width: 1)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _showLogoutConfirmation,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: dangerColor.withOpacity(0.1),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: dangerColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.logout, color: dangerColor, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Logout',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: dangerColor,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: dangerColor, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedMainContent() {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _fetchEmployeeDataForHeader(),
      builder: (context, snapshot) {
        final employeeData = snapshot.data;

        return Container(
          color: backgroundColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section with Employee Info
              Container(
                margin: EdgeInsets.all(_contentPadding),
                padding: EdgeInsets.all(_contentPadding),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [primaryDark, primaryLight],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: primaryDark.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Image with Edit Option
                    Stack(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: accentGold, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: accentGold.withOpacity(0.3),
                                blurRadius: 15,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: _isLoadingImage
                                ? Center(
                                    child:
                                        LoadingAnimationWidget.staggeredDotsWave(
                                          size: 40,
                                          color: accentGold,
                                        ),
                                  )
                                : (_employeeImage != null
                                      ? Image.memory(
                                          _employeeImage!,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  _buildProfileFallback(),
                                        )
                                      : _buildProfileFallback()),
                          ),
                        ),
                        // Edit Profile Button
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () {
                              _showEmployeeProfilePopup();
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: primaryDark,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                              ),
                              child: const Icon(
                                Icons.edit,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                        // Status Indicator
                        Positioned(
                          bottom: 0,
                          left: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: employeeData?['EmpStatus'] == 'Active'
                                  ? successColor
                                  : dangerColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: Icon(
                              employeeData?['EmpStatus'] == 'Active'
                                  ? Icons.check
                                  : Icons.close,
                              color: Colors.white,
                              size: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 24),
                    // Employee Details
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            employeeData?['empname']?.toString() ?? _empName,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: _headerFontSize * 0.7,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: accentGold.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: accentGold.withOpacity(0.5),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              employeeData?['designationDs']?.toString() ??
                                  _designation,
                              style: GoogleFonts.inter(
                                color: accentGold,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(
                                Icons.business_center,
                                color: Colors.white70,
                                size: 14,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                employeeData?['deptds']?.toString() ??
                                    _department,
                                style: GoogleFonts.inter(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(width: 20),
                              Icon(
                                Icons.schedule,
                                color: Colors.white70,
                                size: 14,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _shiftDesc,
                                style: GoogleFonts.inter(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Check In/Out Buttons and Contact Info
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.email_outlined,
                                color: accentGold,
                                size: 14,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                employeeData?['email']?.toString().isNotEmpty ==
                                        true
                                    ? employeeData!['email'].toString()
                                    : _email.isNotEmpty
                                    ? _email
                                    : 'No email',
                                style: GoogleFonts.inter(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Icon(
                                Icons.phone_outlined,
                                color: accentGold,
                                size: 14,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                employeeData?['mobileno']
                                            ?.toString()
                                            .isNotEmpty ==
                                        true
                                    ? employeeData!['mobileno'].toString()
                                    : _mobile.isNotEmpty
                                    ? _mobile
                                    : 'No phone',
                                style: GoogleFonts.inter(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Icon(
                                Icons.badge_outlined,
                                color: accentGold,
                                size: 14,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'ID: ${employeeData?['empcd']?.toString() ?? _empCode}',
                                style: GoogleFonts.inter(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Row(
                        //   children: [
                        //     ElevatedButton.icon(
                        //       onPressed: _showCheckInDialog,
                        //       icon: const Icon(Icons.login, size: 18),
                        //       label: const Text('CHECK IN'),
                        //       style: ElevatedButton.styleFrom(
                        //         backgroundColor: successColor,
                        //         foregroundColor: Colors.white,
                        //         padding: const EdgeInsets.symmetric(
                        //           horizontal: 20,
                        //           vertical: 12,
                        //         ),
                        //         shape: RoundedRectangleBorder(
                        //           borderRadius: BorderRadius.circular(12),
                        //         ),
                        //       ),
                        //     ),
                        //     const SizedBox(width: 12),
                        //     ElevatedButton.icon(
                        //       onPressed: _showCheckOutDialog,
                        //       icon: const Icon(Icons.logout, size: 18),
                        //       label: const Text('CHECK OUT'),
                        //       style: ElevatedButton.styleFrom(
                        //         backgroundColor: warningColor,
                        //         foregroundColor: Colors.white,
                        //         padding: const EdgeInsets.symmetric(
                        //           horizontal: 20,
                        //           vertical: 12,
                        //         ),
                        //         shape: RoundedRectangleBorder(
                        //           borderRadius: BorderRadius.circular(12),
                        //         ),
                        //       ),
                        //     ),
                        //   ],
                        // ),
                      ],
                    ),
                  ],
                ),
              ),

              // Stats Cards Row
              Padding(
                padding: EdgeInsets.symmetric(horizontal: _contentPadding),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Present Days',
                        '22',
                        Icons.check_circle,
                        successColor,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildStatCard(
                        'Leave Balance',
                        '12',
                        Icons.beach_access,
                        warningColor,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildStatCard(
                        'Overtime',
                        '8 hrs',
                        Icons.timer,
                        accentGold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Tabs Section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: _contentPadding),
                child: _buildTabs(),
              ),

              const SizedBox(height: 20),

              // Tab Content
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: _contentPadding),
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildDashboardContent(),
                      _buildTimeTrackingContent(),
                      _buildFinanceContent(),
                      _buildProjectHistoryContent(),
                      _buildDocumentsContent(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabs() {
    final tabs = [
      "Dashboard",
      "Time Tracking",
      "Finance",
      "Project History",
      "Documents",
      // "User Info", // REMOVED - no longer needed
    ];

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicator: BoxDecoration(
          color: primaryDark,
          borderRadius: BorderRadius.circular(8),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: textSecondary,
        labelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 13),
        tabs: tabs
            .map(
              (e) => Tab(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(e),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  // In your main dashboard or wherever you have tabs

  Widget _buildTabContent() {
    switch (_tabController.index) {
      case 0:
        return _buildDashboardContent();
      case 1:
        return _buildTimeTrackingContent();
      case 2:
        return _buildFinanceContent();
      case 3:
        return _buildProjectHistoryContent();
      case 4:
        return _buildDocumentsContent();
      case 5:
      // Return the Employee Profile Tab as Popup Window
      // return EmployeeProfileWithTabs(
      //   empcd: _empCode,
      //   empId: _empId,
      //   empName: _empName,
      // );
      default:
        return _buildDashboardContent();
    }
  }

  // Dashboard Content
  Widget _buildDashboardContent() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Quick Actions Row
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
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
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 16),
                  child: Row(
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
                        "Quick Actions",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionItem(
                        'My Schedule',
                        Icons.schedule,
                        accentGold,
                        _navigateToMySchedule,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickActionItem(
                        'Monthly Schedule',
                        Icons.calendar_month,
                        successColor,
                        _navigateToMonthlySchedule,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickActionItem(
                        'Shift Rotation',
                        Icons.rotate_left,
                        warningColor,
                        _navigateToShiftRotation,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickActionItem(
                        'Reports',
                        Icons.assessment,
                        primaryDark,
                        () => _showInfo('Reports coming soon'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Stats Cards Row
          Row(
            children: [
              Expanded(
                child: _buildInfoCard(
                  "TIME TRACKED",
                  "191",
                  Icons.timer,
                  successColor,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildInfoCard(
                  "DAY OFF",
                  "6",
                  Icons.beach_access,
                  warningColor,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildInfoCard(
                  "SICK LEAVE",
                  "2",
                  Icons.local_hospital,
                  dangerColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Activity and Requests Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildActivityList()),
              const SizedBox(width: 20),
              Expanded(child: _buildRequestsList()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityList() {
    // Sample activity data - replace with real data from your API
    final activities = [
      {"title": "Practice Dashboard", "task": "Task #12340", "time": "5.4h"},
      {"title": "Code Review", "task": "Task #12341", "time": "2.1h"},
      {"title": "Team Meeting", "task": "Task #12342", "time": "1.5h"},
      {"title": "Documentation", "task": "Task #12343", "time": "3.2h"},
      {"title": "Bug Fixing", "task": "Task #12344", "time": "4.0h"},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12, left: 8),
            child: Text(
              "Recent Activities",
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
          ),
          ...activities
              .map(
                (activity) => ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accentGold.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.access_time, color: accentGold, size: 18),
                  ),
                  title: Text(
                    activity["title"]!,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    activity["task"]!,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: textSecondary,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: successColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      activity["time"]!,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: successColor,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  Widget _buildRequestsList() {
    // Sample requests data - replace with real data from your API
    final requests = [
      {"type": "Sick Leave", "dates": "24 May - 30 May", "status": "Approved"},
      {
        "type": "Annual Leave",
        "dates": "10 June - 20 June",
        "status": "Pending",
      },
      {"type": "Work From Home", "dates": "05 June", "status": "Approved"},
      {"type": "Emergency Leave", "dates": "01 June", "status": "Rejected"},
      {"type": "Training", "dates": "15 June - 16 June", "status": "Pending"},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12, left: 8),
            child: Text(
              "Leave Requests",
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
          ),
          ...requests
              .map(
                (request) => ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (request["status"] == "Approved")
                          ? successColor.withOpacity(0.1)
                          : (request["status"] == "Pending")
                          ? warningColor.withOpacity(0.1)
                          : dangerColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.favorite,
                      color: (request["status"] == "Approved")
                          ? successColor
                          : (request["status"] == "Pending")
                          ? warningColor
                          : dangerColor,
                      size: 18,
                    ),
                  ),
                  title: Text(
                    request["type"]!,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    request["dates"]!,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: textSecondary,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: (request["status"] == "Approved")
                          ? successColor.withOpacity(0.1)
                          : (request["status"] == "Pending")
                          ? warningColor.withOpacity(0.1)
                          : dangerColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      request["status"]!,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: (request["status"] == "Approved")
                            ? successColor
                            : (request["status"] == "Pending")
                            ? warningColor
                            : dangerColor,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  // Placeholder methods for other tabs - customize these with your data
  Widget _buildTimeTrackingContent() {
    return Center(
      child: Text(
        "Time Tracking Content",
        style: GoogleFonts.inter(color: textSecondary),
      ),
    );
  }

  Widget _buildFinanceContent() {
    return Center(
      child: Text(
        "Finance Content",
        style: GoogleFonts.inter(color: textSecondary),
      ),
    );
  }

  Widget _buildProjectHistoryContent() {
    return Center(
      child: Text(
        "Project History Content",
        style: GoogleFonts.inter(color: textSecondary),
      ),
    );
  }

  Widget _buildDocumentsContent() {
    return Center(
      child: Text(
        "Documents Content",
        style: GoogleFonts.inter(color: textSecondary),
      ),
    );
  }

  Widget _buildUserInfoContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(24),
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
                  height: 28,
                  decoration: BoxDecoration(
                    color: accentGold,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  "Personal Information",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Two column layout for better readability
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _buildUserInfoRow("Employee ID", _empId),
                      _buildUserInfoRow("Employee Code", _empCode),
                      _buildUserInfoRow("Employee Number", _empNumber),
                      _buildUserInfoRow("Division", _divisionName),
                    ],
                  ),
                ),
                const SizedBox(width: 40),
                Expanded(
                  child: Column(
                    children: [
                      _buildUserInfoRow("Department", _department),
                      _buildUserInfoRow("Designation", _designation),
                      _buildUserInfoRow("Shift", _shiftDesc),
                      _buildUserInfoRow("Status", "Active"),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 24),
            Row(
              children: [
                Container(
                  width: 4,
                  height: 28,
                  decoration: BoxDecoration(
                    color: accentGold,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  "Contact Information",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _buildUserInfoRow(
                        "Email",
                        _email.isEmpty ? "N/A" : _email,
                      ),
                      _buildUserInfoRow(
                        "Mobile",
                        _mobile.isEmpty ? "N/A" : _mobile,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 40),
                Expanded(
                  child: Column(
                    children: [
                      _buildUserInfoRow("Emergency Contact", "Not provided"),
                      _buildUserInfoRow("Emergency Phone", "Not provided"),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: _showEditProfileDialog,
                  icon: Icon(Icons.edit, size: 18, color: primaryDark),
                  label: Text(
                    'Edit Profile',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: primaryDark,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    side: BorderSide(color: primaryDark),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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

  Widget _buildUserInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileFallback() {
    return Container(
      color: primaryDark,
      child: Center(
        child: Text(
          _empName.isNotEmpty ? _empName[0].toUpperCase() : 'E',
          style: GoogleFonts.poppins(
            color: accentGold,
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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

  Widget _buildEnhancedQuickActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedActivityItem(
    String title,
    String time,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                time,
                style: GoogleFonts.inter(fontSize: 12, color: textSecondary),
              ),
            ],
          ),
        ),
        Icon(Icons.more_horiz, color: textSecondary, size: 20),
      ],
    );
  }

  Widget _buildEnhancedEmployeeInfoPanel() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _showCheckInDialog,
                    icon: const Icon(Icons.login, size: 18),
                    label: Text(
                      'CHECK IN',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: successColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _showCheckOutDialog,
                    icon: const Icon(Icons.logout, size: 18),
                    label: Text(
                      'CHECK OUT',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: warningColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: primaryDark.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Stack(
                  children: [
                    _buildImageWidget(120, isCircle: true),

                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _showEditProfileDialog,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: primaryDark,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: const Icon(
                            Icons.edit,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),

                    Positioned(
                      bottom: 0,
                      left: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: successColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Text(
                  _empName,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: accentGold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    _designation,
                    style: GoogleFonts.inter(
                      color: accentGold,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildSocialIcon(Icons.email_outlined, _email),
                    const SizedBox(width: 12),
                    _buildSocialIcon(Icons.phone_outlined, _mobile),
                  ],
                ),

                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _showEditProfileDialog,
                  icon: Icon(Icons.edit, size: 16, color: primaryDark),
                  label: Text(
                    'Edit Profile',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: primaryDark,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: primaryDark.withOpacity(0.3)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                ),

                const Divider(height: 32),

                _buildInfoSection('Personal Information', [
                  _buildInfoRow(Icons.badge, 'Employee ID', _empId),
                  _buildInfoRow(Icons.code, 'Employee Code', _empCode),
                  _buildInfoRow(Icons.numbers, 'Employee Number', _empNumber),
                ]),

                const SizedBox(height: 16),

                _buildInfoSection('Work Information', [
                  _buildInfoRow(Icons.business, 'Division', _divisionName),
                  _buildInfoRow(Icons.local_mall, 'Department', _department),
                  _buildInfoRow(Icons.schedule, 'Shift', _shiftDesc),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildSocialIcon(IconData icon, String value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: textSecondary, size: 20),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primaryDark.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 16, color: primaryDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(fontSize: 11, color: textSecondary),
                ),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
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
            borderRadius: isCircle ? null : BorderRadius.circular(20),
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
          borderRadius: isCircle ? null : BorderRadius.circular(20),
          border: Border.all(color: accentGold, width: 3),
          boxShadow: [
            BoxShadow(
              color: accentGold.withOpacity(0.3),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isCircle ? size / 2 : 12),
          child: Image.memory(
            _employeeImage!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildFallbackImage(size, isCircle);
            },
          ),
        ),
      );
    }

    return _buildFallbackImage(size, isCircle);
  }

  Widget _buildFallbackImage(double size, bool isCircle) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryDark, primaryLight],
        ),
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(20),
        border: Border.all(color: accentGold, width: 3),
      ),
      child: Center(
        child: Text(
          _empName.isNotEmpty ? _empName[0].toUpperCase() : 'E',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: size * 0.4,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  IconData _getMenuIcon(String menuName) {
    final name = menuName.toLowerCase();
    if (name.contains('schedule') || name.contains('calendar')) {
      return Icons.calendar_month;
    } else if (name.contains('report')) {
      return Icons.assessment;
    } else if (name.contains('employee')) {
      return Icons.people;
    } else if (name.contains('setting')) {
      return Icons.settings;
    } else if (name.contains('profile')) {
      return Icons.person;
    } else {
      return Icons.menu_book;
    }
  }

  void _navigateToMySchedule() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MyScheduleScreen(
          employeeId: widget.employeeId,
          employeeData: widget.employeeData,
        ),
      ),
    );
  }

  void _navigateToMonthlySchedule() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ScheduleRotation(employeeId: widget.employeeId),
      ),
    );
  }

  void _navigateToShiftRotation() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ShiftRotationResponsive(
          employeeId: widget.employeeId,
          employeeData: widget.employeeData,
        ),
      ),
    );
  }

  void _handleSubMenuClick(Map<String, dynamic> subMenuItem) {
    final menuId = subMenuItem['MENUID']?.toString();
    final moduleName = subMenuItem['MODULEDISPLAYNAME']?.toString() ?? '';
    final hasAccess = subMenuItem['HAS_ACCESS']?.toString() ?? 'Yes';

    print(
      '🎯 Submenu clicked: $moduleName (MENUID: $menuId, Access: $hasAccess)',
    );

    if (hasAccess == 'No') {
      _showInfo('You do not have access to this module');
      return;
    }

    MenuRouter.navigate(
      context,
      subMenuItem,
      widget.employeeId,
      widget.employeeData,
    );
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

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.logout, color: dangerColor),
            const SizedBox(width: 12),
            Text('Logout', style: GoogleFonts.poppins()),
          ],
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(color: textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginPageResponsive(),
                ),
                (Route<dynamic> route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: dangerColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('Logout', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  void _showInfo(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: GoogleFonts.inter())),
          ],
        ),
        backgroundColor: primaryDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showCheckInDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.login, color: successColor),
            const SizedBox(width: 12),
            Text('Check In', style: GoogleFonts.poppins()),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to check in?',
              style: GoogleFonts.inter(fontSize: 14),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.access_time, color: textSecondary, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Time: ${DateFormat('hh:mm:ss a').format(DateTime.now())}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today, color: textSecondary, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Date: ${DateFormat('dd MMM yyyy').format(DateTime.now())}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(color: textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSuccessMessage('Check-In Successful');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: successColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('Check In', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  void _showCheckOutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.logout, color: warningColor),
            const SizedBox(width: 12),
            Text('Check Out', style: GoogleFonts.poppins()),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to check out?',
              style: GoogleFonts.inter(fontSize: 14),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.access_time, color: textSecondary, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Time: ${DateFormat('hh:mm:ss a').format(DateTime.now())}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(color: textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSuccessMessage('Check-Out Successful');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: warningColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('Check Out', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  void _showSuccessMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(message, style: GoogleFonts.inter())),
            ],
          ),
          backgroundColor: successColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showEditProfileDialog() {
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final geoFenceTypeController = TextEditingController();
    final userGroupCodeController = TextEditingController();

    int? selectedShiftId;
    int? selectedDivisionId;

    bool _obscurePassword = true;
    bool _obscureConfirmPassword = true;
    bool _isLoadingData = true;

    List<Map<String, dynamic>> localShiftList = [];
    List<Map<String, dynamic>> localDivisionList = [];

    bool isDialogMounted = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              try {
                final shiftsResponse = await AuthApi.getShifts();
                if (shiftsResponse['recordsets'] != null &&
                    shiftsResponse['recordsets'][0] != null) {
                  if (isDialogMounted) {
                    setState(() {
                      localShiftList = List<Map<String, dynamic>>.from(
                        shiftsResponse['recordsets'][0],
                      );
                      if (localShiftList.isNotEmpty &&
                          selectedShiftId == null) {
                        final firstShift = localShiftList[0];
                        final shiftId = firstShift['SHIFT_ID'];
                        if (shiftId != null) {
                          selectedShiftId = shiftId is int
                              ? shiftId
                              : int.tryParse(shiftId.toString());
                        }
                      }
                    });
                  }
                }

                final divisionsResponse = await AuthApi.getDivisionMaster();
                if (divisionsResponse['recordsets'] != null &&
                    divisionsResponse['recordsets'][0] != null) {
                  if (isDialogMounted) {
                    setState(() {
                      localDivisionList = List<Map<String, dynamic>>.from(
                        divisionsResponse['recordsets'][0],
                      );
                      if (localDivisionList.isNotEmpty &&
                          selectedDivisionId == null) {
                        final firstDivision = localDivisionList[0];
                        final divisionId = firstDivision['DIVISION_ID'];
                        if (divisionId != null) {
                          selectedDivisionId = divisionId is int
                              ? divisionId
                              : int.tryParse(divisionId.toString());
                        }
                      }
                    });
                  }
                }

                if (isDialogMounted) {
                  setState(() {
                    _isLoadingData = false;
                  });
                }
              } catch (e) {
                print('Error loading dropdown data: $e');
                if (isDialogMounted) {
                  setState(() {
                    _isLoadingData = false;
                  });
                }
              }
            });

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              child: Container(
                width: 550,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.9,
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: primaryDark.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.lock_outline,
                            color: primaryDark,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Update Profile Settings',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () {
                            isDialogMounted = false;
                            if (mounted && Navigator.canPop(context)) {
                              Navigator.pop(context);
                            }
                          },
                          icon: Icon(Icons.close, color: textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: accentGold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: accentGold.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: accentGold, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Update your profile settings. Fields marked with * are required.',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            // Password Field
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderColor),
                                color: Colors.white,
                              ),
                              child: TextFormField(
                                controller: passwordController,
                                obscureText: _obscurePassword,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: textPrimary,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'New Password',
                                  labelStyle: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: textSecondary,
                                  ),
                                  hintText:
                                      'Enter new password (min 6 characters)',
                                  hintStyle: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: textSecondary.withOpacity(0.5),
                                  ),
                                  prefixIcon: Icon(
                                    Icons.lock_outline,
                                    size: 20,
                                    color: primaryDark,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      size: 20,
                                      color: textSecondary,
                                    ),
                                    onPressed: () {
                                      if (isDialogMounted) {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      }
                                    },
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Confirm Password Field
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderColor),
                                color: Colors.white,
                              ),
                              child: TextFormField(
                                controller: confirmPasswordController,
                                obscureText: _obscureConfirmPassword,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: textPrimary,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'Confirm Password',
                                  labelStyle: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: textSecondary,
                                  ),
                                  hintText: 'Confirm your new password',
                                  hintStyle: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: textSecondary.withOpacity(0.5),
                                  ),
                                  prefixIcon: Icon(
                                    Icons.lock_outline,
                                    size: 20,
                                    color: primaryDark,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscureConfirmPassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      size: 20,
                                      color: textSecondary,
                                    ),
                                    onPressed: () {
                                      if (isDialogMounted) {
                                        setState(() {
                                          _obscureConfirmPassword =
                                              !_obscureConfirmPassword;
                                        });
                                      }
                                    },
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            if (_isLoadingData)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 20,
                                ),
                                child: Center(
                                  child:
                                      LoadingAnimationWidget.staggeredDotsWave(
                                        size: 30,
                                        color: primaryDark,
                                      ),
                                ),
                              )
                            else ...[
                              // Shift Dropdown
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: borderColor),
                                  color: Colors.white,
                                ),
                                child: DropdownButtonFormField<int>(
                                  value: selectedShiftId,
                                  decoration: InputDecoration(
                                    labelText: 'Shift *',
                                    labelStyle: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: textSecondary,
                                    ),
                                    hintText: 'Select Shift',
                                    hintStyle: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: textSecondary.withOpacity(0.5),
                                    ),
                                    prefixIcon: Icon(
                                      Icons.schedule,
                                      size: 20,
                                      color: primaryDark,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 14,
                                    ),
                                  ),
                                  items: _buildShiftItems(localShiftList),
                                  onChanged: (value) {
                                    if (isDialogMounted) {
                                      setState(() {
                                        selectedShiftId = value;
                                      });
                                    }
                                    print('Selected Shift ID: $value');
                                  },
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: textPrimary,
                                  ),
                                  dropdownColor: Colors.white,
                                  icon: Icon(
                                    Icons.arrow_drop_down,
                                    color: primaryDark,
                                  ),
                                  isExpanded: true,
                                ),
                              ),
                              const SizedBox(height: 16),

                              // User Group Code Field
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: borderColor),
                                  color: Colors.white,
                                ),
                                child: TextFormField(
                                  controller: userGroupCodeController,
                                  keyboardType: TextInputType.number,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: textPrimary,
                                  ),
                                  decoration: InputDecoration(
                                    labelText: 'User Group Code *',
                                    labelStyle: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: textSecondary,
                                    ),
                                    hintText:
                                        'Enter User Group Code (e.g., 1, 2, 3, 4)',
                                    hintStyle: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: textSecondary.withOpacity(0.5),
                                    ),
                                    prefixIcon: Icon(
                                      Icons.group,
                                      size: 20,
                                      color: primaryDark,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 14,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Division Dropdown
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: borderColor),
                                  color: Colors.white,
                                ),
                                child: DropdownButtonFormField<int>(
                                  value: selectedDivisionId,
                                  decoration: InputDecoration(
                                    labelText: 'Division *',
                                    labelStyle: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: textSecondary,
                                    ),
                                    hintText: 'Select Division',
                                    hintStyle: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: textSecondary.withOpacity(0.5),
                                    ),
                                    prefixIcon: Icon(
                                      Icons.business,
                                      size: 20,
                                      color: primaryDark,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 14,
                                    ),
                                  ),
                                  items: _buildDivisionItems(localDivisionList),
                                  onChanged: (value) {
                                    if (isDialogMounted) {
                                      setState(() {
                                        selectedDivisionId = value;
                                      });
                                    }
                                    print('Selected Division ID: $value');
                                  },
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: textPrimary,
                                  ),
                                  dropdownColor: Colors.white,
                                  icon: Icon(
                                    Icons.arrow_drop_down,
                                    color: primaryDark,
                                  ),
                                  isExpanded: true,
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // GeoFence Type Field
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderColor),
                                color: Colors.white,
                              ),
                              child: TextFormField(
                                controller: geoFenceTypeController,
                                keyboardType: TextInputType.number,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: textPrimary,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'GeoFence Type *',
                                  labelStyle: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: textSecondary,
                                  ),
                                  hintText:
                                      'Enter GeoFence Type (e.g., 1, 2, 3)',
                                  hintStyle: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: textSecondary.withOpacity(0.5),
                                  ),
                                  prefixIcon: Icon(
                                    Icons.location_on,
                                    size: 20,
                                    color: primaryDark,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              isDialogMounted = false;
                              if (mounted && Navigator.canPop(context)) {
                                Navigator.pop(context);
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: BorderSide(color: borderColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.inter(
                                color: textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              // Validation
                              if (passwordController.text.isEmpty) {
                                _showError('Please enter a password');
                                return;
                              }

                              if (passwordController.text.length < 6) {
                                _showError(
                                  'Password must be at least 6 characters',
                                );
                                return;
                              }

                              if (passwordController.text !=
                                  confirmPasswordController.text) {
                                _showError('Passwords do not match');
                                return;
                              }

                              if (selectedShiftId == null) {
                                _showError('Please select a shift');
                                return;
                              }

                              if (userGroupCodeController.text.isEmpty) {
                                _showError('Please enter user group code');
                                return;
                              }

                              int userGroupCode;
                              try {
                                userGroupCode = int.parse(
                                  userGroupCodeController.text,
                                );
                              } catch (e) {
                                _showError('User Group Code must be a number');
                                return;
                              }

                              if (selectedDivisionId == null) {
                                _showError('Please select a division');
                                return;
                              }

                              if (geoFenceTypeController.text.isEmpty) {
                                _showError('Please enter GeoFence Type');
                                return;
                              }

                              int geoFenceTypeValue;
                              try {
                                geoFenceTypeValue = int.parse(
                                  geoFenceTypeController.text,
                                );
                              } catch (e) {
                                _showError('GeoFence Type must be a number');
                                return;
                              }

                              isDialogMounted = false;
                              if (mounted && Navigator.canPop(context)) {
                                Navigator.pop(context);
                              }

                              final loadingContext = _showLoadingDialog();

                              try {
                                await AuthApi.updateEmployeeProfile(
                                  empcd: _empCode,
                                  password: passwordController.text,
                                  shiftId: selectedShiftId!,
                                  userGroupCode: userGroupCode,
                                  divisionId: selectedDivisionId!,
                                  geoFenceType: geoFenceTypeValue,
                                );

                                if (loadingContext != null &&
                                    mounted &&
                                    Navigator.canPop(loadingContext)) {
                                  Navigator.pop(loadingContext);
                                }

                                if (mounted) {
                                  _showSuccessMessage(
                                    'Profile updated successfully!',
                                  );
                                  passwordController.clear();
                                  confirmPasswordController.clear();
                                }
                              } catch (e) {
                                if (loadingContext != null &&
                                    mounted &&
                                    Navigator.canPop(loadingContext)) {
                                  Navigator.pop(loadingContext);
                                }
                                if (mounted) {
                                  _showError(
                                    'Error updating profile. Please try again.',
                                  );
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryDark,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Update Profile',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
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

  List<DropdownMenuItem<int>> _buildShiftItems(
    List<Map<String, dynamic>> shiftList,
  ) {
    final items = <DropdownMenuItem<int>>[];

    items.add(
      DropdownMenuItem<int>(
        value: null,
        child: Text(
          'Select Shift',
          style: GoogleFonts.inter(fontSize: 14, color: textSecondary),
        ),
      ),
    );

    for (var shift in shiftList) {
      final shiftId = shift['SHIFT_ID'];
      final shiftName = shift['SHIFT_DESC'] ?? 'Unknown';

      if (shiftId != null) {
        final id = shiftId is int ? shiftId : int.tryParse(shiftId.toString());
        if (id != null) {
          items.add(
            DropdownMenuItem<int>(
              value: id,
              child: Text(
                shiftName,
                style: GoogleFonts.inter(fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          );
        }
      }
    }

    return items;
  }

  List<DropdownMenuItem<int>> _buildDivisionItems(
    List<Map<String, dynamic>> divisionList,
  ) {
    final items = <DropdownMenuItem<int>>[];

    items.add(
      DropdownMenuItem<int>(
        value: null,
        child: Text(
          'Select Division',
          style: GoogleFonts.inter(fontSize: 14, color: textSecondary),
        ),
      ),
    );

    for (var division in divisionList) {
      final divisionId = division['DIVISION_ID'];
      final divisionName = division['name'];

      if (divisionId != null && divisionName != null) {
        final id = divisionId is int
            ? divisionId
            : int.tryParse(divisionId.toString());
        if (id != null) {
          items.add(
            DropdownMenuItem<int>(
              value: id,
              child: Text(
                divisionName,
                style: GoogleFonts.inter(fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          );
        }
      }
    }

    return items;
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    VoidCallback? onToggleObscure,
    String? hint,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        color: Colors.white,
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        style: GoogleFonts.inter(fontSize: 14, color: textPrimary),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.inter(fontSize: 12, color: textSecondary),
          hintText: hint,
          hintStyle: GoogleFonts.inter(
            fontSize: 12,
            color: textSecondary.withOpacity(0.5),
          ),
          prefixIcon: Icon(icon, size: 20, color: primaryDark),
          suffixIcon: onToggleObscure != null
              ? IconButton(
                  icon: Icon(
                    obscureText ? Icons.visibility_off : Icons.visibility,
                    size: 20,
                    color: textSecondary,
                  ),
                  onPressed: onToggleObscure,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        color: Colors.white,
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        style: GoogleFonts.inter(fontSize: 14, color: textPrimary),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.inter(fontSize: 12, color: textSecondary),
          hintText: hint,
          hintStyle: GoogleFonts.inter(
            fontSize: 12,
            color: textSecondary.withOpacity(0.5),
          ),
          prefixIcon: Icon(icon, size: 20, color: primaryDark),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required IconData icon,
    int? value,
    required List<DropdownMenuItem<int>> items,
    required void Function(int?) onChanged,
    String? hint,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        color: Colors.white,
      ),
      child: DropdownButtonFormField<int>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.inter(fontSize: 12, color: textSecondary),
          hintText: hint,
          hintStyle: GoogleFonts.inter(
            fontSize: 12,
            color: textSecondary.withOpacity(0.5),
          ),
          prefixIcon: Icon(icon, size: 20, color: primaryDark),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        items: items,
        onChanged: onChanged,
        style: GoogleFonts.inter(fontSize: 14, color: textPrimary),
        dropdownColor: Colors.white,
        icon: Icon(Icons.arrow_drop_down, color: primaryDark),
        isExpanded: true,
        isDense: true,
      ),
    );
  }

  BuildContext? _showLoadingDialog() {
    BuildContext? dialogContext;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        dialogContext = context;
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LoadingAnimationWidget.staggeredDotsWave(
                size: 50,
                color: primaryDark,
              ),
              const SizedBox(height: 16),
              Text(
                'Updating profile...',
                style: GoogleFonts.inter(fontSize: 14, color: textSecondary),
              ),
            ],
          ),
        );
      },
    );
    return dialogContext;
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(message, style: GoogleFonts.inter())),
            ],
          ),
          backgroundColor: dangerColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Widget _buildQuickActionItem(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEmployeeProfilePopup() async {
    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LoadingAnimationWidget.staggeredDotsWave(
                size: 50,
                color: primaryDark,
              ),
              // const SizedBox(height: 16),
              // Text(
              //   'Loading...',
              //   style: GoogleFonts.inter(
              //     color: textSecondary,
              //     decoration: TextDecoration.none,
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );

    try {
      // Get empno from search API
      final searchResponse = await AuthApi.searchEmployeeNew(empcd: _empCode);
      final empno = searchResponse['recordsets'][0][0]['empno'].toString();

      // Close loading
      Navigator.pop(context);

      // Show profile popup
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Dialog(
          insetPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height * 0.9,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(30)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: EmployeeProfilePopup(
                empcd: _empCode,
                empId: empno, // Use empno as empId
                empName: _empName,
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      // Close loading and show error
      Navigator.pop(context);
      _showError('Failed to load employee data');
    }
  }

  Future<Map<String, dynamic>?> _fetchEmployeeDataForHeader() async {
    try {
      // First get empno from search
      final searchResponse = await AuthApi.searchEmployeeNew(empcd: _empCode);
      final empno = searchResponse['recordsets'][0][0]['empno'].toString();

      // Then get full employee data
      final response = await AuthApi.getAllEmployees();
      if (response['recordsets'] != null && response['recordsets'][0] != null) {
        final employees = List<Map<String, dynamic>>.from(
          response['recordsets'][0],
        );
        final employee = employees.firstWhere(
          (emp) => emp['empid']?.toString() == empno,
          orElse: () => {},
        );
        return employee;
      }
    } catch (e) {
      print('Error fetching employee data: $e');
    }
    return null;
  }
}
