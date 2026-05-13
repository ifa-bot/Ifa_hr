import 'package:flutter/material.dart';
import 'package:sidebarx/sidebarx.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

void main() {
  runApp(SidebarXExampleApp());
}

class SidebarXExampleApp extends StatefulWidget {
  SidebarXExampleApp({Key? key}) : super(key: key);

  @override
  State<SidebarXExampleApp> createState() => _SidebarXExampleAppState();
}

class _SidebarXExampleAppState extends State<SidebarXExampleApp> {
  final _controller = SidebarXController(selectedIndex: 0, extended: true);
  final _key = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SidebarX Example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: primaryColor,
        canvasColor: canvasColor,
        scaffoldBackgroundColor: scaffoldBackgroundColor,
        textTheme: const TextTheme(
          headlineSmall: TextStyle(
            color: Colors.white,
            fontSize: 46,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      home: Scaffold(
        key: _key,
        body: Row(
          children: [
            EnhancedSidebarX(controller: _controller),
            Expanded(
              child: Center(child: _ScreensExample(controller: _controller)),
            ),
          ],
        ),
      ),
    );
  }
}

class EnhancedSidebarX extends StatefulWidget {
  const EnhancedSidebarX({Key? key, required this.controller})
    : super(key: key);
  final SidebarXController controller;

  @override
  State<EnhancedSidebarX> createState() => _EnhancedSidebarXState();
}

class _EnhancedSidebarXState extends State<EnhancedSidebarX> {
  bool _isAdmin = true;
  String _empCode = 'EMP001';
  bool isLoadingMenu = false;
  bool isLoadingSubMenu = false;
  String loadingMenuCategory = '';
  List<Map<String, dynamic>> headerMenu = [];
  Map<String, List<Map<String, dynamic>>> subMenuMap = {};

  final double _contentPadding = 16.0;

  @override
  void initState() {
    super.initState();
    _loadHeaderMenu();
  }

  Future<void> _loadHeaderMenu() async {
    setState(() {
      isLoadingMenu = true;
    });

    // Simulate API call - Replace with actual API
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      headerMenu = [
        {
          'MODULEDISPLAYNAME': 'Dashboard',
          'MENUID': '1',
          'CATEGORY': 'Dashboard',
        },
        {
          'MODULEDISPLAYNAME': 'Employee Management',
          'MENUID': '2',
          'CATEGORY': 'Employee',
        },
        {
          'MODULEDISPLAYNAME': 'Leave Management',
          'MENUID': '3',
          'CATEGORY': 'Leave',
        },
        {
          'MODULEDISPLAYNAME': 'Attendance',
          'MENUID': '4',
          'CATEGORY': 'Attendance',
        },
      ];
      isLoadingMenu = false;
    });
  }

  Future<void> _loadSubMenu(String category) async {
    setState(() {
      isLoadingSubMenu = true;
      loadingMenuCategory = category;
    });

    // Simulate API call - Replace with actual API
    await Future.delayed(const Duration(milliseconds: 800));

    Map<String, List<Map<String, dynamic>>> mockSubMenus = {
      'Dashboard': [
        {'MODULEDISPLAYNAME': 'Overview', 'HAS_ACCESS': 'Yes'},
        {'MODULEDISPLAYNAME': 'Analytics', 'HAS_ACCESS': 'Yes'},
        {'MODULEDISPLAYNAME': 'Reports', 'HAS_ACCESS': 'No'},
      ],
      'Employee': [
        {'MODULEDISPLAYNAME': 'Employee List', 'HAS_ACCESS': 'Yes'},
        {'MODULEDISPLAYNAME': 'Add Employee', 'HAS_ACCESS': 'Yes'},
        {'MODULEDISPLAYNAME': 'Departments', 'HAS_ACCESS': 'Yes'},
        {'MODULEDISPLAYNAME': 'Designations', 'HAS_ACCESS': 'No'},
      ],
      'Leave': [
        {'MODULEDISPLAYNAME': 'Apply Leave', 'HAS_ACCESS': 'Yes'},
        {'MODULEDISPLAYNAME': 'Leave History', 'HAS_ACCESS': 'Yes'},
        {'MODULEDISPLAYNAME': 'Leave Balance', 'HAS_ACCESS': 'Yes'},
      ],
      'Attendance': [
        {'MODULEDISPLAYNAME': 'Check In/Out', 'HAS_ACCESS': 'Yes'},
        {'MODULEDISPLAYNAME': 'Attendance Report', 'HAS_ACCESS': 'Yes'},
      ],
    };

    setState(() {
      subMenuMap[category] = mockSubMenus[category] ?? [];
      isLoadingSubMenu = false;
      loadingMenuCategory = '';
    });
  }

  void _handleSubMenuClick(Map<String, dynamic> subItem) {
    debugPrint('Clicked: ${subItem['MODULEDISPLAYNAME']}');
    // Handle navigation or actions here
  }

  String _toTitleCase(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  String _normalizeCategory(dynamic category) {
    return category?.toString() ?? '';
  }

  IconData _getMenuIcon(String menuName) {
    switch (menuName.toLowerCase()) {
      case 'dashboard':
        return Icons.dashboard;
      case 'employee management':
        return Icons.people;
      case 'leave management':
        return Icons.beach_access;
      case 'attendance':
        return Icons.timer;
      default:
        return Icons.menu;
    }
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

    debugPrint('📋 Header Menu Items Count: ${headerMenu.length}');
    for (var i = 0; i < headerMenu.length; i++) {
      debugPrint(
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

        debugPrint('🏗️ Building menu: $menuName (CATEGORY: $menuCategory)');

        return Container(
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
                  debugPrint(
                    '🔍 Loading submenu for: $menuName (CATEGORY: $menuCategory)',
                  );
                  _loadSubMenu(menuCategory);
                }
              },
              children: [
                if (loadingMenuCategory == menuCategory && isLoadingSubMenu)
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

                    debugPrint(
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
        );
      },
    );
  }

  Widget build(BuildContext context) {
    return Container(
      width: 300, // Fixed width for sidebar
      decoration: BoxDecoration(
        color: canvasColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          // Header
          _buildEnhancedSidebarHeader(),
          const Divider(color: Colors.white24),
          // Navigation menu (your existing _buildEnhancedNavigationMenu)
          Expanded(child: _buildEnhancedNavigationMenu()),
          // Optional footer
          const Divider(color: Colors.white24),
          Padding(
            padding: const EdgeInsets.all(16),
            child: IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }
}

class _ScreensExample extends StatelessWidget {
  const _ScreensExample({Key? key, required this.controller}) : super(key: key);

  final SidebarXController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final pageTitle = _getTitleByIndex(controller.selectedIndex);
        switch (controller.selectedIndex) {
          case 0:
            return ListView.builder(
              padding: const EdgeInsets.only(top: 10),
              itemBuilder: (context, index) => Container(
                height: 100,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10, right: 10, left: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Theme.of(context).canvasColor,
                  boxShadow: const [BoxShadow()],
                ),
              ),
            );
          default:
            return Text(pageTitle, style: theme.textTheme.headlineSmall);
        }
      },
    );
  }
}

String _getTitleByIndex(int index) {
  switch (index) {
    case 0:
      return 'Home';
    case 1:
      return 'Search';
    case 2:
      return 'People';
    case 3:
      return 'Favorites';
    case 4:
      return 'Custom iconWidget';
    case 5:
      return 'Profile';
    case 6:
      return 'Settings';
    default:
      return 'Not found page';
  }
}

// Color definitions
const primaryColor = Color(0xFF685BFF);
const canvasColor = Color(0xFF2E2E48);
const scaffoldBackgroundColor = Color(0xFF464667);
const accentCanvasColor = Color(0xFF3E3E61);
const white = Colors.white;
final actionColor = const Color(0xFF5F5FA7).withOpacity(0.6);
final divider = Divider(color: white.withOpacity(0.3), height: 1);

// Additional color definitions for enhanced sidebar
const primaryDark = Color(0xFF2C3E50);
const primaryLight = Color(0xFF3498DB);
const accentGold = Color(0xFFF39C12);
const accentGoldLight = Color(0xFFF1C40F);
const textPrimary = Color(0xFF333333);
const textSecondary = Color(0xFF666666);
const borderColor = Color(0xFFE0E0E0);
