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
import 'package:yateem_app/resposives/shiftRotaionDesktop.dart';
import 'package:yateem_app/resposives/wages_allocation_search.dart';
import 'package:yateem_app/testFiles/deprtEmp.dart';

import '../api/auth_api.dart';
import '../screens/admin/schedule_rotation_page.dart';
import '../screens/employee/mySchedules.dart';
import 'employeeHomeTab.dart';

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

class EmployeeHomeDesktop extends StatefulWidget {
  final String employeeId;
  final Map<String, dynamic> employeeData;

  const EmployeeHomeDesktop({
    super.key,
    required this.employeeId,
    required this.employeeData,
  });

  @override
  State<EmployeeHomeDesktop> createState() => _EmployeeHomeDesktopState();
}

class _EmployeeHomeDesktopState extends State<EmployeeHomeDesktop>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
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

          Expanded(flex: _mainContentFlex, child: _buildEnhancedMainContent()),

          Container(
            width: _infoPanelWidth,
            decoration: BoxDecoration(
              color: surfaceColor,
              boxShadow: [
                BoxShadow(
                  color: primaryDark.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(-5, 0),
                ),
              ],
            ),
            child: _buildEnhancedEmployeeInfoPanel(),
          ),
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
    return Container(
      color: backgroundColor,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              margin: EdgeInsets.all(_contentPadding),
              padding: EdgeInsets.all(_contentPadding),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [primaryDark, primaryLight],
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: primaryDark.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back,',
                          style: GoogleFonts.inter(
                            color: Colors.white70,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          _empName,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: _headerFontSize,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: accentGold.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: accentGold.withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.work_outline,
                                color: accentGold,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _designation,
                                style: GoogleFonts.inter(
                                  color: accentGold,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(08),
                    ),
                    child: Image.asset(
                      'assets/YateemLogo.png',
                      height: 80,
                      width: 80,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: _contentPadding),
            sliver: SliverToBoxAdapter(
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
          ),

          SliverPadding(
            padding: EdgeInsets.only(
              left: _contentPadding,
              right: _contentPadding,
              top: 32,
            ),
            sliver: SliverToBoxAdapter(
              child: Row(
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
                    'Quick Actions',
                    style: GoogleFonts.poppins(
                      fontSize: _titleFontSize,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: _contentPadding,
              vertical: 20,
            ),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _gridCrossAxisCount,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: _gridChildAspectRatio,
              ),
              delegate: SliverChildListDelegate([
                _buildEnhancedQuickActionCard(
                  'Check In',
                  Icons.login,
                  successColor,
                  _showCheckInDialog,
                ),
                _buildEnhancedQuickActionCard(
                  'Check Out',
                  Icons.logout,
                  warningColor,
                  _showCheckOutDialog,
                ),
                _buildEnhancedQuickActionCard(
                  'My Schedule',
                  Icons.schedule,
                  accentGold,
                  () => _navigateToMySchedule(),
                ),
                _buildEnhancedQuickActionCard(
                  'Monthly Schedule',
                  Icons.calendar_month,
                  successColor,
                  () => _navigateToMonthlySchedule(),
                ),
                _buildEnhancedQuickActionCard(
                  'Shift Rotation',
                  Icons.rotate_left,
                  warningColor,
                  () => _navigateToShiftRotation(),
                ),
                _buildEnhancedQuickActionCard(
                  'Reports',
                  Icons.assessment,
                  primaryDark,
                  () => _showInfo('Reports coming soon'),
                ),
              ]),
            ),
          ),

          SliverPadding(
            padding: EdgeInsets.only(
              left: _contentPadding,
              right: _contentPadding,
              top: 16,
            ),
            sliver: SliverToBoxAdapter(
              child: Row(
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
                    'Recent Activity',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: EdgeInsets.only(
              left: _contentPadding,
              right: _contentPadding,
              top: 16,
              bottom: _contentPadding,
            ),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: primaryDark.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildEnhancedActivityItem(
                      'Schedule updated',
                      '2 hours ago',
                      Icons.update,
                      successColor,
                    ),
                    const Divider(height: 24),
                    _buildEnhancedActivityItem(
                      'Shift change request',
                      'Yesterday',
                      Icons.swap_horiz,
                      warningColor,
                    ),
                    const Divider(height: 24),
                    _buildEnhancedActivityItem(
                      'Profile viewed',
                      '2 days ago',
                      Icons.remove_red_eye,
                      accentGold,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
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
                            _buildPasswordField(
                              controller: passwordController,
                              label: 'New Password',
                              icon: Icons.lock_outline,
                              obscureText: _obscurePassword,
                              onToggleObscure: () {
                                if (isDialogMounted) {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                }
                              },
                              hint: 'Enter new password (min 6 characters)',
                            ),
                            const SizedBox(height: 16),

                            _buildPasswordField(
                              controller: confirmPasswordController,
                              label: 'Confirm Password',
                              icon: Icons.lock_outline,
                              obscureText: _obscureConfirmPassword,
                              onToggleObscure: () {
                                if (isDialogMounted) {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                }
                              },
                              hint: 'Confirm your new password',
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
                              _buildDropdownField(
                                label: 'Shift *',
                                icon: Icons.schedule,
                                value: selectedShiftId,
                                items: _buildShiftItems(localShiftList),
                                onChanged: (value) {
                                  if (isDialogMounted) {
                                    setState(() {
                                      selectedShiftId = value;
                                    });
                                  }
                                  print('Selected Shift ID: $value');
                                },
                                hint: 'Select Shift',
                              ),
                              const SizedBox(height: 16),

                              _buildTextField(
                                controller: userGroupCodeController,
                                label: 'User Group Code *',
                                icon: Icons.group,
                                hint:
                                    'Enter User Group Code (e.g., 1, 2, 3, 4)',
                                keyboardType: TextInputType.number,
                              ),
                              const SizedBox(height: 16),

                              _buildDropdownField(
                                label: 'Division *',
                                icon: Icons.business,
                                value: selectedDivisionId,
                                items: _buildDivisionItems(localDivisionList),
                                onChanged: (value) {
                                  if (isDialogMounted) {
                                    setState(() {
                                      selectedDivisionId = value;
                                    });
                                  }
                                  print('Selected Division ID: $value');
                                },
                                hint: 'Select Division',
                              ),
                              const SizedBox(height: 16),
                            ],

                            _buildTextField(
                              controller: geoFenceTypeController,
                              label: 'GeoFence Type *',
                              icon: Icons.location_on,
                              hint: 'Enter GeoFence Type (e.g., 1, 2, 3)',
                              keyboardType: TextInputType.number,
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
                                } else if (mounted) {
                                  _showError(
                                    'Failed to update profile. Please try again.',
                                  );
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
}
