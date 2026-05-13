// lib/screens/employee/employee_home_tablet.dart
// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../api/auth_api.dart';
import '../screens/admin/schedule_rotation_page.dart';
import '../screens/admin/shift_rotation.dart';
import '../screens/employee/mySchedules.dart';
import '../screens/login_page.dart';
import 'loginDesktop.dart';
import 'loginPageTab.dart';

class EmployeeHomeTablet extends StatefulWidget {
  final String employeeId;
  final Map<String, dynamic> employeeData;

  const EmployeeHomeTablet({
    super.key,
    required this.employeeId,
    required this.employeeData,
  });

  @override
  State<EmployeeHomeTablet> createState() => _EmployeeHomeTabletState();
}

class _EmployeeHomeTabletState extends State<EmployeeHomeTablet>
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
  String? loadingMenuCategory;
  Map<String, List<dynamic>> subMenuMap = {};

  Uint8List? _employeeImage;
  bool _isLoadingImage = false;
  bool _hasAttemptedImageLoad = false;

  bool isLoadingSubMenu = false;
  int? loadingMenuId;
  Timer? _loadingTimeoutTimer;
  bool isLoadingMenu = false;
  List<dynamic> headerMenu = [];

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

    _isAdmin = _empCode == '618';
  }

  @override
  void initState() {
    super.initState();
    _extractEmployeeData();

    try {
      _empcd = _getEmpcdFromEmployeeData();
      if (_empcd != null && _empcd!.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _loadHeaderMenu(_empcd!);
          if (!_hasAttemptedImageLoad) {
            _loadEmployeeImage();
          }
        });
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _fetchAndLoadEmpcd();
        });
      }
    } catch (e) {
      print('❌ Error in initState: $e');
    }
  }

  String? _getEmpcdFromEmployeeData() {
    return widget.employeeData['empcd']?.toString() ??
        widget.employeeData['EMPCD']?.toString() ??
        widget.employeeData['Empcd']?.toString();
  }

  Future<void> _fetchAndLoadEmpcd() async {
    try {
      final employeeDetails = await AuthApi.searchEmployee(widget.employeeId);
      if (employeeDetails['recordsets'] != null &&
          employeeDetails['recordsets'][0].isNotEmpty) {
        final employeeData = employeeDetails['recordsets'][0][0];
        _empcd =
            employeeData['empid']?.toString() ??
            employeeData['EMPID']?.toString();
        if (_empcd != null && _empcd!.isNotEmpty) {
          widget.employeeData['empid'] = _empcd;
          _loadHeaderMenu(_empcd!);
          if (!_hasAttemptedImageLoad) {
            _loadEmployeeImage();
          }
          return;
        }
      }
      _empcd = widget.employeeId;
      _loadHeaderMenu(_empcd!);
      if (!_hasAttemptedImageLoad) {
        _loadEmployeeImage();
      }
    } catch (e) {
      _empcd = widget.employeeId;
      _loadHeaderMenu(_empcd!);
      if (!_hasAttemptedImageLoad) {
        _loadEmployeeImage();
      }
    }
  }

  Future<void> _loadEmployeeImage() async {
    if (_hasAttemptedImageLoad) return;
    _hasAttemptedImageLoad = true;

    String? empno =
        widget.employeeData['empno']?.toString() ??
        widget.employeeData['EMPNO']?.toString() ??
        widget.employeeData['Empno']?.toString();

    if (empno == null || empno.isEmpty) {
      setState(() {
        _isLoadingImage = false;
      });
      return;
    }

    setState(() {
      _isLoadingImage = true;
    });

    final loadingTimer = Timer(const Duration(seconds: 5), () {
      if (mounted && _isLoadingImage) {
        setState(() {
          _isLoadingImage = false;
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
      final response = await dio.get(imageUrl);
      loadingTimer.cancel();

      if (!mounted) return;

      if (response.statusCode == 200) {
        if (response.data is Map) {
          final data = response.data as Map;

          // Check for image data in various possible locations
          Uint8List? imageBytes;

          if (data['ImageStream'] != null &&
              data['ImageStream']['data'] != null) {
            final imageData = data['ImageStream']['data'];
            if (imageData is List) {
              imageBytes = Uint8List.fromList(List<int>.from(imageData));
            }
          } else if (data['recordsets'] != null &&
              data['recordsets'] is List &&
              (data['recordsets'] as List).isNotEmpty) {
            final recordsets = data['recordsets'] as List;
            if (recordsets[0] is List && (recordsets[0] as List).isNotEmpty) {
              final employeeData = (recordsets[0] as List)[0] as Map;
              if (employeeData['ImageStream'] != null &&
                  employeeData['ImageStream']['data'] != null) {
                final imageData = employeeData['ImageStream']['data'];
                if (imageData is List) {
                  imageBytes = Uint8List.fromList(List<int>.from(imageData));
                }
              }
            }
          }

          if (imageBytes != null && imageBytes.isNotEmpty) {
            setState(() {
              _employeeImage = imageBytes;
              _isLoadingImage = false;
            });
            return;
          }
        }

        setState(() {
          _isLoadingImage = false;
        });
      } else {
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

  Future<void> _loadHeaderMenu(String empcd) async {
    setState(() {
      isLoadingMenu = true;
    });

    try {
      final data = await AuthApi.getHeaderMenu(empcd);
      if (data != null && data['recordsets'] != null) {
        setState(() {
          headerMenu = data['recordsets'][0] ?? [];
        });
      }
    } catch (e) {
      print('❌ Error loading header menu: $e');
    } finally {
      setState(() {
        isLoadingMenu = false;
      });
    }
  }

  // Future<void> _loadSubMenuWithRetry(int menuId) async {
  //   _menuRetryCount[menuId] = (_menuRetryCount[menuId] ?? 0) + 1;
  //   await _loadSubMenu(menuId);
  // }

  @override
  void dispose() {
    _loadingTimeoutTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: backgroundColor,
      endDrawer: _buildDrawer(), // Using endDrawer for tablet
      appBar: AppBar(
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
              child: Image.asset(
                'assets/YateemLogo.png',
                height: 45,
                width: 45,
                fit: BoxFit.scaleDown,
              ),
            ),
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: [
            Icon(
              _isAdmin ? Icons.admin_panel_settings : Icons.dashboard_rounded,
              size: 28,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isAdmin ? 'Admin Dashboard' : 'Employee Dashboard',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'ID: $_empId | $_empName',
                  style: GoogleFonts.inter(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: primaryDark,
        elevation: 4,
      ),
      body: Row(
        children: [
          // Left side - Employee Info Panel (fixed)
          Container(
            width: 280,
            decoration: BoxDecoration(
              color: surfaceColor,
              border: Border(right: BorderSide(color: borderColor, width: 1)),
            ),
            child: _buildEmployeeInfoPanel(),
          ),
          // Right side - Main Content
          Expanded(child: _buildMainContent()),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      width: 320,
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
        height: 180,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [primaryDark, secondaryDark],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              _buildImageWidget(70, isCircle: true),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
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
      ),
    );
  }

  Widget _buildEmployeeInfoPanel() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Profile Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: primaryDark.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildImageWidget(100, isCircle: true),
                const SizedBox(height: 12),
                Text(
                  _empName,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accentGold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _designation,
                    style: GoogleFonts.inter(
                      color: accentGold,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Quick Stats
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: primaryDark.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildStatRow(Icons.badge, 'Employee Code', _empCode),
                const Divider(height: 16),
                _buildStatRow(Icons.numbers, 'Employee Number', _empNumber),
                const Divider(height: 16),
                _buildStatRow(Icons.business, 'Division', _divisionName),
                const Divider(height: 16),
                _buildStatRow(Icons.local_mall, 'Department', _department),
                const Divider(height: 16),
                _buildStatRow(Icons.schedule, 'Shift', _shiftDesc),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: primaryDark.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: primaryDark, size: 16),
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
                  color: neutralBlack,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuList() {
    if (isLoadingMenu) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LoadingAnimationWidget.inkDrop(size: 50, color: primaryDark),
            const SizedBox(height: 16),
            Text(
              'Loading menu...',
              style: GoogleFonts.inter(color: textSecondary),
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
              style: GoogleFonts.inter(color: textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                if (_empcd != null) {
                  _loadHeaderMenu(_empcd!);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: primaryDark),
              child: const Text('Retry'),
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
        return _buildExpandableMenuTile(menuId, menuName);
      },
    );
  }

  Widget _buildExpandableMenuTile(int menuId, String menuName) {
    bool needsToLoadSubMenu = !subMenuMap.containsKey(menuId);
    bool isLoadingThisSubMenu = loadingMenuId == menuId && isLoadingSubMenu;

    return Card(
      color: surfaceColor,
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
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
          onExpansionChanged: (expanded) async {
            if (expanded && needsToLoadSubMenu && !isLoadingThisSubMenu) {
              // await _loadSubMenuWithRetry(menuId);
            }
          },
          children: [
            if (isLoadingThisSubMenu)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Center(
                  child: LoadingAnimationWidget.flickr(
                    size: 30,
                    leftDotColor: accentGold,
                    rightDotColor: primaryDark,
                  ),
                ),
              )
            else if (subMenuMap.containsKey(menuId) &&
                subMenuMap[menuId]!.isNotEmpty)
              ...subMenuMap[menuId]!.map((subItem) {
                return Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: primaryDark.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: _buildModuleIcon(
                          subItem['MODULECODE']?.toString() ?? '',
                        ),
                      ),
                    ),
                    title: Text(
                      _toTitleCase(
                        subItem['MODULEDISPLAYNAME']?.toString() ?? 'Unknown',
                      ),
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
                  ),
                );
              }).toList(),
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
          Navigator.pop(context);
          _showLogoutConfirmation();
        },
      ),
    );
  }

  Widget _buildMainContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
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
                Text(
                  'Welcome back,',
                  style: GoogleFonts.inter(color: Colors.white70, fontSize: 16),
                ),
                Text(
                  _empName,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your dashboard is ready',
                  style: GoogleFonts.inter(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Quick Actions Grid
          Text(
            'Quick Actions',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: primaryDark,
            ),
          ),
          const SizedBox(height: 16),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.2,
            children: [
              _buildQuickActionCard(
                Icons.schedule,
                'My Schedule',
                () => _navigateToMySchedule(),
              ),
              _buildQuickActionCard(
                Icons.calendar_month,
                'Monthly Schedule',
                () => _navigateToMonthlySchedule(),
              ),
              _buildQuickActionCard(
                Icons.rotate_left,
                'Shift Rotation',
                () => _navigateToShiftRotation(),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Recent Activity or Stats
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, color: primaryDark, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Information',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: primaryDark,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                _buildInfoMessage(
                  'Welcome to the Employee Dashboard',
                  'You can access your schedules and manage your work from here.',
                ),
                const SizedBox(height: 16),
                _buildInfoMessage(
                  'Need Help?',
                  'Contact your supervisor or HR department for assistance.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: primaryDark.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primaryDark.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: primaryDark, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: neutralBlack,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoMessage(String title, String message) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 40,
          decoration: BoxDecoration(
            color: accentGold,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: neutralBlack,
                ),
              ),
              Text(
                message,
                style: GoogleFonts.inter(fontSize: 12, color: textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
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
        builder: (context) => Shift_Rotation(
          employeeId: widget.employeeId,
          employeeData: widget.employeeData,
        ),
      ),
    );
  }

  void _handleSubMenuClick(Map<String, dynamic> subMenuItem) {
    final moduleName =
        subMenuItem['MODULEDISPLAYNAME']?.toString() ?? 'Unknown Module';

    if (moduleName.toLowerCase().contains('my schedule')) {
      _navigateToMySchedule();
    } else if (moduleName.toLowerCase().contains('monthly schedule')) {
      _navigateToMonthlySchedule();
    } else if (moduleName.toLowerCase().contains('shift rotation')) {
      _navigateToShiftRotation();
    } else {
      _showInfo('Module $moduleName coming soon');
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

  Widget _buildMenuIcon(int menuId) {
    return Icon(Icons.menu_book, color: primaryDark, size: 22);
  }

  Widget _buildModuleIcon(String moduleCode) {
    return Icon(Icons.list, color: primaryDark, size: 18);
  }

  Widget _buildImageWidget(double size, {required bool isCircle}) {
    if (_isLoadingImage) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isCircle ? size / 2 : 12),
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
          borderRadius: BorderRadius.circular(isCircle ? size / 2 : 12),
          border: Border.all(color: accentGold, width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isCircle ? size / 2 : 12),
          child: Image.memory(_employeeImage!, fit: BoxFit.cover),
        ),
      );
    }

    return _buildFallbackContainer(size, isCircle);
  }

  Widget _buildFallbackContainer(double size, bool isCircle) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isCircle ? size / 2 : 12),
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
            width: 400,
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
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: GoogleFonts.inter(fontSize: 12, color: textSecondary),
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

  void _showLogoutConfirmation() {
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
  }

  void _performLogout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPageResponsive()),
      (Route<dynamic> route) => false,
    );
  }

  void _showInfo(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: primaryDark,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

// First, create or use your existing LoginPageResponsive
class LoginPageResponsive extends StatelessWidget {
  const LoginPageResponsive({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return const LoginPage();
        } else if (constraints.maxWidth >= 600 && constraints.maxWidth < 1200) {
          return const LoginPageTablet();
        } else {
          return const LoginPageDesktop();
        }
      },
    );
  }
}
