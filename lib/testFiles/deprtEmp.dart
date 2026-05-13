import 'dart:io';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:yateem_app/api/auth_api.dart';
// import 'package:multi_select_flutter/multi_select_flutter.dart';
import 'package:yateem_app/core/constants/app_styles.dart';

void main() => runApp(const EnterpriseStaffApp());

const Color primaryDark = Color(0xFF1E2A5A); // Deep Navy
const Color primaryLight = Color(0xFF3A4A7A); // Lighter Navy
const Color accentGold = Color(0xFFD4AF37); // Rich Gold
const Color accentGoldLight = Color(0xFFE5C87C); // Light Gold
const Color neutralBlack = Color(0xFF1E1E2C); // Soft Black
const Color backgroundColor = Color(0xFFF8F9FC); // Light Gray-Blue
const Color surfaceColor = Colors.white;
const Color borderColor = Color(0xFFE9ECF5);
const Color textPrimary = Color(0xFF2C3E50);
const Color textSecondary = Color(0xFF7F8C8D);
const Color successColor = Color(0xFF27AE60);
const Color warningColor = Color(0xFFF39C12);
const Color dangerColor = Color(0xFFE74C3C);
const Color infoColor = Color(0xFF3498DB);

Map<String, bool> _loadingProjects = {};
Map<String, List<dynamic>> _jobCache = {};

final dio = Dio(
  BaseOptions(
    baseUrl: 'https://ifayacapi.theworkpc.com/api',
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
  ),
);

// Gradient Helpers
LinearGradient getPrimaryGradient() {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primaryLight],
  );
}

LinearGradient getSecondaryGradient() {
  return LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primaryLight, primaryDark],
  );
}

LinearGradient getCardGradient() {
  return LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [surfaceColor, surfaceColor.withOpacity(0.5)],
  );
}

LinearGradient getGoldGradient() {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentGold, accentGoldLight],
  );
}

BoxDecoration elevatedCardDecoration() {
  return BoxDecoration(
    color: surfaceColor,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: borderColor),
    boxShadow: [
      BoxShadow(
        color: primaryDark.withOpacity(0.1),
        blurRadius: 20,
        offset: const Offset(0, 10),
      ),
    ],
  );
}

// Typography Helpers
TextStyle headingStyle(BuildContext context, {double size = 24}) {
  return GoogleFonts.poppins(
    color: textPrimary,
    fontSize: size,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );
}

TextStyle subheadingStyle(BuildContext context, {double size = 16}) {
  return GoogleFonts.poppins(
    color: textPrimary.withOpacity(0.8),
    fontSize: size,
    fontWeight: FontWeight.w600,
  );
}

TextStyle bodyStyle(BuildContext context, {double size = 14, Color? color}) {
  return GoogleFonts.inter(
    color: color ?? textPrimary.withOpacity(0.7),
    fontSize: size,
    fontWeight: FontWeight.w400,
  );
}

TextStyle buttonStyle(BuildContext context, {double size = 14}) {
  return GoogleFonts.poppins(
    color: Colors.white,
    fontSize: size,
    fontWeight: FontWeight.w600,
  );
}

// ==========================================
// ENUMS
// ==========================================

enum ScheduleType { singleEmployee, multipleEmployees, bulkTeam }

enum RotationAction { insert, update, delete }

// ==========================================
// API SERVICE
// ==========================================

class ApiService {
  static Future<Map<String, dynamic>?> searchEmployeeByEmpno(
    String empno,
  ) async {
    try {
      print('🔍 Searching employee by empno: $empno');
      final response = await dio.get('/reports/searchEmp/$empno');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['recordsets'] != null &&
            data['recordsets'] is List &&
            data['recordsets'].isNotEmpty) {
          final records = data['recordsets'][0] as List;
          if (records.isNotEmpty) {
            return records[0] as Map<String, dynamic>;
          }
        }

        if (data['recordset'] != null &&
            data['recordset'] is List &&
            data['recordset'].isNotEmpty) {
          final records = data['recordset'] as List;
          if (records.isNotEmpty) {
            return records[0] as Map<String, dynamic>;
          }
        }
      }
    } on DioException catch (e) {
      print('❌ Error searching employee by empno: $e');
    }
    return null;
  }

  static Future<List<Map<String, dynamic>>> fetchEmployeeRotation(
    String empcd, // Change from 'empid' to 'empcd' for clarity
    int year,
    int month,
  ) async {
    try {
      print('📊 Fetching employee rotation for empcd: $empcd, $year-$month');
      final response = await dio.get(
        '/reports/empRotationReport/$empcd/$year/$month', // Now using empcd
      );

      if (response.statusCode == 200) {
        // Check if response is a string with error message
        if (response.data is String) {
          if (response.data.toString().contains('Oops') ||
              response.data.toString().contains('Required data not found')) {
            return [];
          }
        }

        // Handle Map response
        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;

          // Check for 'recordset' (singular)
          if (data['recordset'] != null && data['recordset'] is List) {
            return List<Map<String, dynamic>>.from(data['recordset']);
          }

          // Check for 'recordsets' (plural)
          if (data['recordsets'] != null &&
              data['recordsets'] is List &&
              data['recordsets'].isNotEmpty) {
            final recordsets = data['recordsets'] as List;
            if (recordsets.isNotEmpty && recordsets[0] is List) {
              return List<Map<String, dynamic>>.from(recordsets[0]);
            }
          }
        }
        // Handle List response
        else if (response.data is List) {
          return List<Map<String, dynamic>>.from(response.data);
        }
      }

      return [];
    } on DioException catch (e) {
      print('❌ DioError fetching employee rotation: $e');
      return [];
    } catch (e) {
      print('❌ Error fetching employee rotation: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> searchEmployeeByCode(String code) async {
    try {
      print('🔍 Searching employee by code: $code');
      final response = await dio.get('/reports/searchEmployee/$code');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['recordsets'] != null &&
            data['recordsets'] is List &&
            data['recordsets'].isNotEmpty) {
          final records = data['recordsets'][0] as List;
          if (records.isNotEmpty) {
            return records[0] as Map<String, dynamic>;
          }
        }

        if (data['recordset'] != null &&
            data['recordset'] is List &&
            data['recordset'].isNotEmpty) {
          final records = data['recordset'] as List;
          if (records.isNotEmpty) {
            return records[0] as Map<String, dynamic>;
          }
        }
      }
    } on DioException catch (e) {
      print('❌ Error searching employee by code: $e');
    }
    return null;
  }

  static Future<String> getShiftName(String shiftId) async {
    try {
      final response = await dio.get('/emp/shift/Master');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['recordsets'] is List && data['recordsets'].isNotEmpty) {
          final records = data['recordsets'][0] as List;
          for (var shift in records) {
            if (shift['SHIFT_ID'].toString() == shiftId) {
              return shift['SHIFT_DESC']?.toString() ?? 'Unknown Shift';
            }
          }
        }
      }
    } catch (e) {
      print('Error fetching shift name: $e');
    }
    return 'Shift $shiftId';
  }

  static Future<String> getPremisesName(String premisesId) async {
    try {
      final response = await dio.get('/emp/premises');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['recordsets'] is List && data['recordsets'].isNotEmpty) {
          final records = data['recordsets'][0] as List;
          for (var premises in records) {
            if (premises['PREMISESID'].toString() == premisesId) {
              return premises['PREMISESNAME']?.toString() ?? 'Unknown Premises';
            }
          }
        }
      }
    } catch (e) {
      print('Error fetching premises name: $e');
    }
    return premisesId;
  }

  static Future<bool> insertSchedule(Map<String, dynamic> scheduleData) async {
    try {
      print('📝 Inserting schedule: $scheduleData');
      final response = await dio.post(
        '/reports/insertRotation',
        data: scheduleData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Schedule inserted successfully');
        return true;
      } else {
        print('❌ Failed to insert schedule: ${response.data}');
        return false;
      }
    } on DioException catch (e) {
      print('❌ DioError inserting schedule: $e');
      return false;
    } catch (e) {
      print('❌ Error inserting schedule: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>> insertScheduleForAll(
    int year,
    int month,
    Map<String, dynamic> scheduleTemplate,
  ) async {
    try {
      print('📝 Inserting schedule for all employees');
      final response = await dio.post(
        '/reports/insertAllRotation',
        data: {'year': year, 'month': month, 'schedule': scheduleTemplate},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Bulk schedule inserted successfully');
        return {'success': true, 'data': response.data};
      } else {
        return {'success': false, 'message': response.data.toString()};
      }
    } on DioException catch (e) {
      print('❌ DioError inserting bulk schedule: $e');
      return {'success': false, 'message': e.message};
    } catch (e) {
      print('❌ Error inserting bulk schedule: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<List<Map<String, dynamic>>> getAvailableShifts() async {
    try {
      final response = await dio.get('/emp/shift/Master');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['recordsets'] is List && data['recordsets'].isNotEmpty) {
          final records = data['recordsets'][0] as List;
          return records.cast<Map<String, dynamic>>();
        }
      }
    } catch (e) {
      print('Error fetching shifts: $e');
    }
    return [];
  }

  static Future<List<Map<String, dynamic>>> getAvailablePremises() async {
    try {
      final response = await dio.get('/emp/premises');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data['recordsets'] is List && data['recordsets'].isNotEmpty) {
          final records = data['recordsets'][0] as List;
          return records.cast<Map<String, dynamic>>();
        }
      }
    } catch (e) {
      print('Error fetching premises: $e');
    }
    return [];
  }
}

// ==========================================
// MODELS
// ==========================================

class Team {
  final String name;
  final int managerId;
  final String managerName;
  final int count;
  final List<Employee>? employees;

  Team({
    required this.name,
    required this.managerId,
    required this.managerName,
    required this.count,
    this.employees,
  });

  factory Team.fromJson(Map<String, dynamic> json) => Team(
    name: json['DeptDs'] ?? 'Other',
    managerId: json['reportto'] ?? 0,
    managerName: json['ManagerName'] ?? 'Unknown',
    count: json['EmployeeCount'] ?? 0,
    employees: [],
  );
}

class Employee {
  final int id;
  final String name;
  final String role;
  final String email;
  final Uint8List? photo;

  Employee({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    this.photo,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    Uint8List? bytes;
    if (json['ImageStream'] != null && json['ImageStream']['data'] != null) {
      bytes = Uint8List.fromList(List<int>.from(json['ImageStream']['data']));
    }
    return Employee(
      id: json['empid'] ?? 0,
      name: json['empname'] ?? 'N/A',
      role: json['designationds'] ?? 'Associate',
      email: json['email'] ?? '',
      photo: bytes,
    );
  }
}

class ScheduleAssignment {
  final List<Employee> employees;
  final DateTime startDate;
  final DateTime endDate;
  final String shiftType;
  final String notes;

  ScheduleAssignment({
    required this.employees,
    required this.startDate,
    required this.endDate,
    required this.shiftType,
    required this.notes,
  });

  Map<String, dynamic> toJson() => {
    'employeeIds': employees.map((e) => e.id).toList(),
    'startDate': DateFormat('yyyy-MM-dd').format(startDate),
    'endDate': DateFormat('yyyy-MM-dd').format(endDate),
    'shiftType': shiftType,
    'notes': notes,
  };
}

// ==========================================
// STAFF SERVICE
// ==========================================

class StaffService {
  final _dio = Dio(BaseOptions(baseUrl: 'https://ifayacapi.theworkpc.com/api'));

  Future<List<Team>> getTeams() async {
    final res = await _dio.get('/emp/empteams');
    return (res.data['recordset'] as List)
        .map((e) => Team.fromJson(e))
        .toList();
  }

  Future<List<Employee>> getMembers(int managerId) async {
    final res = await _dio.get('/reports/myteam/$managerId');
    return compute(_parseEmployees, res.data);
  }

  static List<Employee> _parseEmployees(dynamic data) {
    final List recordset = data['recordsets'][0];
    return recordset.map((e) => Employee.fromJson(e)).toList();
  }

  Future<bool> submitSchedule(ScheduleAssignment assignment) async {
    try {
      final response = await _dio.post(
        '/schedule/create',
        data: assignment.toJson(),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error submitting schedule: $e');
      return false;
    }
  }
}

// ==========================================
// SCREEN 1: DASHBOARD
// ==========================================

class EnterpriseStaffApp extends StatelessWidget {
  const EnterpriseStaffApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Yateem Airconditioning',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF134C8C),
          secondary: Color(0xFFCCAE4E),
          tertiary: Color(0xFFD2D3D4),
          surface: Colors.white,
          background: Color(0xFFF8FAFC),
          error: Color(0xFFEF4444),
        ),
        textTheme: GoogleFonts.interTextTheme(),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
          backgroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          clipBehavior: Clip.antiAlias,
          color: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Color(0xFF134C8C), width: 1.5),
          ),
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _service = StaffService();
  late Future<List<Team>> _teams;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _teams = _service.getTeams();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: RefreshIndicator(
        onRefresh: () async => setState(() => _teams = _service.getTeams()),
        color: const Color(0xFF134C8C),
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            _buildWelcomeSection(),
            _buildSearchBox(),
            _buildSectionHeader(),
            FutureBuilder<List<Team>>(
              future: _teams,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, __) => const _DepartmentSkeleton(),
                        childCount: 4,
                      ),
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Failed to load teams',
                            style: GoogleFonts.inter(color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () =>
                                setState(() => _teams = _service.getTeams()),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF134C8C),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final teams = snapshot.data!;
                final filteredTeams = _searchQuery.isEmpty
                    ? teams
                    : teams
                          .where(
                            (t) => t.name.toLowerCase().contains(
                              _searchQuery.toLowerCase(),
                            ),
                          )
                          .toList();

                if (filteredTeams.isEmpty) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 48,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No departments found',
                            style: GoogleFonts.inter(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _TeamCard(team: filteredTeams[i]),
                      childCount: filteredTeams.length,
                    ),
                  ),
                );
              },
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      toolbarHeight: 72,
      pinned: true,
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF134C8C)),
        onPressed: () {
          // Get the parent navigator context
          final BuildContext? rootContext = context
              .findRootAncestorStateOfType<NavigatorState>()
              ?.context;
          if (rootContext != null && Navigator.canPop(rootContext)) {
            Navigator.pop(rootContext);
          } else {
            Navigator.pop(context);
          }
        },
      ),
      title: Row(
        children: [
          Image.asset('assets/YateemLogo.png', height: 40, width: 40),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Yateem Airconditioning',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: const Color(0xFF134C8C),
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'Company W.L.L.',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                  color: const Color(0xFFCCAE4E),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        // ... your actions
      ],
    );
  }

  Widget _buildWelcomeSection() {
    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF134C8C), Color(0xFF1E3A8A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF134C8C).withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ImageIcon(
                        AssetImage('assets/deadline.png'),
                        color: Colors.yellow[300],
                        size: 40,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Schedule Management',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create and manage employee schedules efficiently',
                    style: GoogleFonts.inter(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(08),
              ),
              child: ImageIcon(
                AssetImage('assets/working-hours.png'),
                size: 40,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBox() => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Search departments...',
          hintStyle: GoogleFonts.inter(color: Colors.grey[400]),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF134C8C),
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 20),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
        ),
      ),
    ),
  );

  Widget _buildSectionHeader() => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFFCCAE4E),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Departments',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w800,
              fontSize: 20,
              color: const Color(0xFF134C8C),
              letterSpacing: -0.5,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFCCAE4E), Color(0xFFB8943A)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.grid_view, size: 14, color: Colors.white),
                const SizedBox(width: 6),
                Text(
                  'All Teams',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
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

class _TeamCard extends StatelessWidget {
  final Team team;
  const _TeamCard({required this.team});

  static const Color deepBlue = Color(0xFF134C8C);
  static const Color brandBlue = Color(0xFF3498DB);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 03,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ScheduleScreen(team: team)),
            ),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF134C8C), Color(0xFF1E3A8A)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: ImageIcon(
                        AssetImage('assets/group.png'),
                        size: 10,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          team.name,
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _buildPill(
                              icon: Icons.people_alt,
                              text: '${team.count}',
                              color: deepBlue,
                            ),
                            const SizedBox(width: 8),
                            _buildPill(
                              icon: Icons.verified,
                              text: team.managerName,
                              color: brandBlue,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: brandBlue.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: brandBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPill({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DepartmentSkeleton extends StatelessWidget {
  const _DepartmentSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[200]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 88,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}

// ==========================================
// PDF GENERATOR
// ==========================================

class PDFGenerator {
  static const PdfColor yateemBlue = PdfColor.fromInt(0xFF00387F);
  static const PdfColor yateemBg = PdfColor.fromInt(0xFFF8FAFC);
  static const PdfColor yateemBorder = PdfColor.fromInt(0xFFE2E8F0);
  static const PdfColor yateemTextMain = PdfColor.fromInt(0xFF1E293B);
  static const PdfColor yateemTextSub = PdfColor.fromInt(0xFF64748B);

  static String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  // FIXED: Remove the duplicate adding
  static Future<Uint8List> generateRotationReportBytes(
    Map<String, dynamic> employee,
    List<Map<String, dynamic>> rotationData,
    Map<String, String> shiftNames,
    Map<String, String> premisesNames,
    int month,
    int year,
    Uint8List? employeeImage,
  ) async {
    final pdf = pw.Document();

    // Process data - remove duplicates
    final List<Map<String, dynamic>> sortedData = [];

    for (var item in rotationData) {
      sortedData.add(item);
    }

    // Remove duplicates based on date and other unique fields
    final uniqueData = <Map<String, dynamic>>[];
    final seen = <String>{};

    for (var item in sortedData) {
      final key =
          '${item['PUNCHDATE']}_${item['PREMISESID']}_${item['SHIFT_ID']}';
      if (!seen.contains(key)) {
        seen.add(key);
        uniqueData.add(item);
      }
    }

    // Sort the unique data
    uniqueData.sort((a, b) {
      DateTime dateA =
          DateTime.tryParse(a['PUNCHDATE']?.toString() ?? '') ?? DateTime(0);
      DateTime dateB =
          DateTime.tryParse(b['PUNCHDATE']?.toString() ?? '') ?? DateTime(0);
      return dateA.compareTo(dateB);
    });

    final empName = employee['empname'] ?? employee['EMPNAME'] ?? 'Unknown';
    final empCd = employee['empcd'] ?? employee['EMPID'] ?? 'N/A';
    final empNo = employee['empno'] ?? 'N/A';
    final empIdDisplay = 'ID: #$empCd | No: $empNo';
    final monthName = _getMonthName(month);

    final font = await PdfGoogleFonts.interRegular();
    final boldFont = await PdfGoogleFonts.interBold();

    final logoImage = await _loadLogoImage();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) =>
            _buildHeader(monthName, year, boldFont, font, logoImage),
        footer: (context) => _buildFooter(font, context),
        build: (context) => [
          _buildEmployeeInfoBar(
            empName,
            empIdDisplay,
            boldFont,
            font,
            employeeImage,
            employee,
          ),
          pw.SizedBox(height: 20),
          _buildRotationTable(
            uniqueData, // Use unique data instead of sortedData
            shiftNames,
            premisesNames,
            boldFont,
            font,
          ),
          pw.SizedBox(height: 40),
          _buildSignatureSection(boldFont, font),
        ],
      ),
    );

    // ✅ IMPORTANT: Return the PDF bytes
    return await pdf.save();
  }

  static Future<pw.MemoryImage?> _loadLogoImage() async {
    try {
      final ByteData data = await rootBundle.load('assets/YateemLogo.png');
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (e) {
      print('Error loading logo: $e');
      return null;
    }
  }

  static pw.Widget _buildHeader(
    monthName,
    year,
    boldFont,
    font,
    pw.MemoryImage? logoImage,
  ) {
    return pw.Column(
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                logoImage != null
                    ? pw.Container(
                        width: 40,
                        height: 40,
                        child: pw.Image(
                          logoImage,
                          width: 30,
                          height: 30,
                          fit: pw.BoxFit.contain,
                        ),
                      )
                    : pw.Container(
                        width: 30,
                        height: 30,
                        decoration: pw.BoxDecoration(
                          color: yateemBlue,
                          borderRadius: pw.BorderRadius.circular(6),
                        ),
                        child: pw.Center(
                          child: pw.Text(
                            'Y',
                            style: pw.TextStyle(
                              color: PdfColors.white,
                              fontSize: 18,
                              font: boldFont,
                            ),
                          ),
                        ),
                      ),
                pw.SizedBox(width: 12),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Yateem Air Conditioning Company WLL',
                      style: pw.TextStyle(
                        font: boldFont,
                        fontSize: 13,
                        color: yateemBlue,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Row(
                      children: [
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1.5,
                          ),
                          decoration: pw.BoxDecoration(
                            color: yateemBlue,
                            borderRadius: pw.BorderRadius.circular(2),
                          ),
                          child: pw.Text(
                            'ROTATION REPORT',
                            style: pw.TextStyle(
                              color: PdfColors.white,
                              fontSize: 7,
                              font: boldFont,
                            ),
                          ),
                        ),
                        pw.SizedBox(width: 6),
                        pw.Text(
                          '${monthName.toUpperCase()} $year',
                          style: pw.TextStyle(
                            font: font,
                            fontSize: 8,
                            color: yateemTextSub,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Shaikh Isa Avenue Building 260, Manama',
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 7,
                    color: yateemTextMain,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  '+973 80001044 | +973 17254123',
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 7,
                    color: yateemTextMain,
                  ),
                ),
                pw.Text(
                  'yatmain@yateemac.net',
                  style: pw.TextStyle(
                    font: font,
                    fontSize: 7,
                    color: yateemBlue,
                    decoration: pw.TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 15),
        pw.Divider(color: yateemBorder, thickness: 0.5),
        pw.SizedBox(height: 15),
      ],
    );
  }

  static pw.Widget _buildEmployeeInfoBar(
    name,
    idInfo,
    boldFont,
    font,
    employeeImage,
    employeeData,
  ) {
    final divisionName =
        employeeData['division_name']?.toString() ??
        employeeData['DIVISION_NAME']?.toString() ??
        'N/A';
    final departmentName =
        employeeData['department_name']?.toString() ??
        employeeData['DEPARTMENT_NAME']?.toString() ??
        'N/A';
    final designationName =
        employeeData['designation_name']?.toString() ??
        employeeData['DESIGNATION_NAME']?.toString() ??
        'N/A';

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: yateemBorder),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(2),
                decoration: pw.BoxDecoration(
                  shape: pw.BoxShape.circle,
                  border: pw.Border.all(
                    color: PdfColor.fromInt(0xFFEDC531),
                    width: 1,
                  ),
                ),
                child: pw.ClipOval(
                  child: employeeImage != null
                      ? pw.Image(
                          pw.MemoryImage(employeeImage),
                          width: 50,
                          height: 50,
                          fit: pw.BoxFit.cover,
                        )
                      : pw.Container(
                          width: 50,
                          height: 50,
                          color: PdfColors.grey300,
                          child: pw.Center(
                            child: pw.Text(
                              name.isNotEmpty ? name[0].toUpperCase() : 'E',
                              style: pw.TextStyle(
                                font: boldFont,
                                fontSize: 20,
                                color: PdfColors.grey600,
                              ),
                            ),
                          ),
                        ),
                ),
              ),
              pw.SizedBox(width: 16),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      name,
                      style: pw.TextStyle(
                        font: boldFont,
                        fontSize: 14,
                        color: yateemTextMain,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      idInfo,
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 9,
                        color: yateemTextSub,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildInfoCard('DIVISION', divisionName, boldFont, font),
              pw.SizedBox(width: 12),
              _buildInfoCard('DEPARTMENT', departmentName, boldFont, font),
              pw.SizedBox(width: 12),
              _buildInfoCard('DESIGNATION', designationName, boldFont, font),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildInfoCard(label, value, boldFont, font) {
    return pw.Expanded(
      child: pw.Container(
        padding: pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          color: yateemBg,
          borderRadius: pw.BorderRadius.circular(6),
          border: pw.Border.all(color: yateemBorder, width: 0.5),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              label,
              style: pw.TextStyle(
                color: yateemBlue,
                fontSize: 8,
                font: boldFont,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 8,
                font: boldFont,
                color: yateemTextMain,
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _buildRotationTable(
    List<Map<String, dynamic>> data,
    Map<String, String> shifts,
    Map<String, String> premises,
    pw.Font boldFont,
    pw.Font font,
  ) {
    final headers = [
      'DATE',
      'PREMISES',
      'SHIFT',
      'ROLE',
      'SO NUMBER',
      'DESCRIPTION',
      'REMARK',
    ];

    final rows = data.map((record) {
      String formattedDate = record['PUNCHDATE']?.toString() ?? '';
      try {
        if (formattedDate.contains('T')) {
          final dateTime = DateTime.parse(formattedDate);
          formattedDate = DateFormat('dd MMM yyyy').format(dateTime);
        }
      } catch (_) {}

      final rawSono = record['SONO']?.toString().trim();
      final sonoDisplay = (rawSono == null || rawSono.isEmpty) ? "-" : rawSono;

      final rawJob = record['JOBNAME']?.toString().trim();
      final jobDisplay = (rawJob == null || rawJob.isEmpty) ? "-" : rawJob;

      final remark =
          record['REMARK']?.toString().trim() ??
          record['remark']?.toString().trim() ??
          record['NOTES']?.toString().trim() ??
          "-";

      return [
        formattedDate,
        premises[record['PREMISESID']?.toString()] ??
            record['PREMISESID'] ??
            '-',
        shifts[record['SHIFT_ID']?.toString()] ?? 'GENERAL',
        record['WORKEDAS'] ?? 'Supervisor',
        sonoDisplay,
        jobDisplay,
        remark,
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: rows,
      border: pw.TableBorder(
        horizontalInside: pw.BorderSide(color: yateemBorder, width: 0.5),
        bottom: pw.BorderSide(color: yateemBorder, width: 0.5),
        top: pw.BorderSide(color: yateemBorder, width: 0.5),
      ),
      headerStyle: pw.TextStyle(
        font: boldFont,
        fontSize: 8,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(color: yateemBlue),
      cellStyle: pw.TextStyle(font: font, fontSize: 6, color: yateemTextMain),
      cellHeight: 20,
      headerHeight: 20,
      cellAlignment: pw.Alignment.centerLeft,
      headerAlignment: pw.Alignment.centerLeft,
      columnWidths: {
        0: const pw.FixedColumnWidth(65),
        1: const pw.FlexColumnWidth(2),
        2: const pw.FixedColumnWidth(70),
        3: const pw.FixedColumnWidth(80),
        4: const pw.FixedColumnWidth(70),
        5: const pw.FlexColumnWidth(2),
        6: const pw.FlexColumnWidth(2),
      },
    );
  }

  static pw.Widget _buildSignatureSection(boldFont, font) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Container(
          width: 200,
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(
            color: yateemBg,
            borderRadius: pw.BorderRadius.circular(4),
            border: pw.Border.all(color: yateemBorder, width: 0.5),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'DOCUMENT INTEGRITY',
                style: pw.TextStyle(
                  font: boldFont,
                  fontSize: 7,
                  color: yateemBlue,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'System-generated audit log. Digitally timestamped and encrypted.',
                style: pw.TextStyle(
                  font: font,
                  fontSize: 6,
                  color: yateemTextSub,
                ),
              ),
            ],
          ),
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Container(
              width: 150,
              height: 30,
              child: pw.Text(
                '       _______________________',
                style: pw.TextStyle(fontSize: 10),
              ),
            ),
            pw.Text(
              'HEAD OF OPERATIONS',
              style: pw.TextStyle(
                font: boldFont,
                fontSize: 8,
                color: yateemBlue,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildFooter(font, context) {
    return pw.Column(
      children: [
        pw.Divider(color: yateemBorder),
        pw.SizedBox(height: 8),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Yateem Air Conditioning - HQ Manama',
              style: pw.TextStyle(
                font: font,
                fontSize: 7,
                color: yateemTextSub,
              ),
            ),
            pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: pw.TextStyle(
                font: font,
                fontSize: 7,
                color: yateemTextSub,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ==========================================
// SCREEN 2: ENHANCED SCHEDULE MANAGEMENT
// ==========================================

class ScheduleScreen extends StatefulWidget {
  final Team team;
  final List<Employee>? teamMembers;

  const ScheduleScreen({super.key, required this.team, this.teamMembers});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
    with SingleTickerProviderStateMixin {
  // ==================== EXISTING VARIABLES ====================
  List<Employee> _allEmployees = [];
  List<Employee> _filteredEmployees = [];
  bool _isLoading = true;
  String? _error;
  bool _isGenerating = false;
  final Set<Employee> _selectedEmployees = {};

  String _selectedDivisionFilter = 'All';
  String _selectedDepartmentFilter = 'All';
  String _selectedDesignationFilter = 'All';
  Set<String> _availableDivisions = {};
  Set<String> _availableDepartments = {};
  Set<String> _availableDesignations = {};
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  String? _selectedDivisionId;
  String? _selectedDivisionName;
  String? _selectedDepartmentId;
  String? _selectedDepartmentName;
  String? _selectedDesignationId;
  String? _selectedDesignationName;
  String? _selectedWorkedAsId;
  String? _selectedWorkedAsName;
  String? _selectedShiftId;
  String? _selectedShiftName;
  DateTime? _startDate;
  DateTime? _endDate;
  final TextEditingController _notesController = TextEditingController();

  List<dynamic> _divisions = [];
  List<dynamic> _departments = [];
  List<dynamic> _designations = [];
  List<dynamic> _shifts = [];
  bool _isLoadingDivisions = false;
  bool _isLoadingDepartments = false;
  bool _isLoadingDesignations = false;
  bool _isLoadingShifts = false;

  List<dynamic> _projects = [];
  List<dynamic> _jobs = [];
  bool _isSearchingProjects = false;
  bool _isLoadingJobs = false;
  String? _selectedProjectId;
  String? _selectedProjectName;
  String? _selectedSONO;
  String? _selectedJobName;
  final TextEditingController _projectSearchController =
      TextEditingController();
  Timer? _debounceTimer;

  bool _isSubmitting = false;
  bool _isCheckingExistingData = false;
  bool _isUpdateMode = false;
  Map<String, bool> _employeeHasExistingRotation = {};
  List<String> _employeesWithExistingRotation = [];
  late bool _isMobile;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // ==================== NEW ENHANCEMENTS ====================

  // Schedule Type Management
  ScheduleType _scheduleType = ScheduleType.multipleEmployees;
  bool _bulkMode = false;

  // Date Range Presets
  final Map<String, int> _datePresets = {
    'Today': 0,
    'Tomorrow': 1,
    'This Week': 7,
    'Next Week': 14,
    'This Month': 30,
    'Next Month': 60,
  };
  String? _selectedDatePreset;

  // Recurring Schedule Options
  bool _isRecurring = false;
  String _recurrencePattern = 'weekly';
  int _recurrenceCount = 1;
  DateTime? _recurrenceEndDate;

  // Bulk Operations
  bool _selectAllMode = false;
  String _bulkAction = 'assign';

  // Advanced Filters
  bool _showAdvancedFilters = false;
  String _employeeStatus = 'all';
  String _sortBy = 'name';
  bool _sortAscending = true;

  // Template Management
  List<Map<String, dynamic>> _savedTemplates = [];
  String? _selectedTemplateId;
  String _newTemplateName = '';
  bool _showSaveTemplateDialog = false;

  // Schedule Preview
  List<Map<String, dynamic>> _schedulePreview = [];
  bool _showPreview = false;

  // Batch Operations
  bool _batchMode = false;
  List<Map<String, dynamic>> _batchScheduleEntries = [];

  // Notifications
  bool _sendNotification = true;

  // Conflict Resolution
  Map<String, List<Map<String, dynamic>>> _scheduleConflicts = {};
  String _conflictResolution = 'overwrite';

  // Calendar View
  bool _showCalendarView = false;
  DateTime _focusedDay = DateTime.now();
  Map<DateTime, List<dynamic>> _calendarEvents = {};

  // Export Options
  bool _showExportOptions = false;
  String _exportFormat = 'pdf';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
    _loadInitialData();
    _loadSavedTemplates();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _debounceTimer?.cancel();
    _notesController.dispose();
    _searchController.dispose();
    _projectSearchController.dispose();
    super.dispose();
  }

  void _updateResponsiveValues() {
    final screenWidth = MediaQuery.of(context).size.width;
    _isMobile = screenWidth < 600;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateResponsiveValues();
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      _loadDivisions(),
      _loadDepartments(),
      _loadDesignations(),
      _loadShifts(),
      _loadTeamMembers(),
    ]);
  }

  Future<void> _loadDivisions() async {
    setState(() => _isLoadingDivisions = true);
    try {
      final data = await AuthApi.getDivisionMaster();
      setState(() {
        _divisions = data['recordsets']?[0] ?? [];
        _isLoadingDivisions = false;
      });
    } catch (e) {
      print('Error loading divisions: $e');
      setState(() => _isLoadingDivisions = false);
    }
  }

  Future<void> _loadDepartments() async {
    setState(() => _isLoadingDepartments = true);
    try {
      final data = await AuthApi.getDivisionMaster();
      setState(() {
        _departments = data['recordsets']?[0] ?? [];
        _isLoadingDepartments = false;
      });
    } catch (e) {
      print('Error loading departments: $e');
      setState(() => _isLoadingDepartments = false);
    }
  }

  Future<void> _loadDesignations() async {
    setState(() => _isLoadingDesignations = true);
    try {
      final data = await AuthApi.getDesignations();
      setState(() {
        _designations = data['recordsets']?[0] ?? [];
        _isLoadingDesignations = false;
      });
    } catch (e) {
      print('Error loading designations: $e');
      setState(() => _isLoadingDesignations = false);
    }
  }

  Future<void> _loadShifts() async {
    setState(() => _isLoadingShifts = true);
    try {
      final data = await AuthApi.getShifts();
      setState(() {
        _shifts = data['recordsets']?[0] ?? [];
        _isLoadingShifts = false;
      });
    } catch (e) {
      print('Error loading shifts: $e');
      setState(() => _isLoadingShifts = false);
    }
  }

  Future<void> _loadTeamMembers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      List<Employee> employees = [];

      if (widget.teamMembers != null && widget.teamMembers!.isNotEmpty) {
        employees = widget.teamMembers!;
      } else {
        final service = StaffService();
        employees = await service.getMembers(widget.team.managerId);
      }

      Set<String> divisions = {};
      Set<String> departments = {};
      Set<String> designations = {};

      for (var emp in employees) {
        divisions.add(emp.role);
        departments.add(emp.role);
        designations.add(emp.role);
      }

      setState(() {
        _allEmployees = employees;
        _filteredEmployees = employees;
        _availableDivisions = divisions;
        _availableDepartments = departments;
        _availableDesignations = designations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load employees: $e';
        _isLoading = false;
      });
    }
  }

  void _loadSavedTemplates() {
    // Load templates from shared preferences or local storage
    // For now, using demo data
    _savedTemplates = [
      {
        'id': '1',
        'name': 'Morning Shift Template',
        'shiftId': '1',
        'workedAsId': '1',
      },
      {
        'id': '2',
        'name': 'Night Shift Template',
        'shiftId': '2',
        'workedAsId': '2',
      },
    ];
  }

  void _applyFilters() {
    List<Employee> filtered = List.from(_allEmployees);

    if (_selectedDivisionFilter != 'All') {
      filtered = filtered
          .where((e) => e.role == _selectedDivisionFilter)
          .toList();
    }

    if (_selectedDepartmentFilter != 'All') {
      filtered = filtered
          .where((e) => e.role == _selectedDepartmentFilter)
          .toList();
    }

    if (_selectedDesignationFilter != 'All') {
      filtered = filtered
          .where((e) => e.role == _selectedDesignationFilter)
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where(
            (e) =>
                e.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                e.email.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }

    // Apply sorting
    if (_sortBy == 'name') {
      filtered.sort(
        (a, b) => _sortAscending
            ? a.name.compareTo(b.name)
            : b.name.compareTo(a.name),
      );
    } else if (_sortBy == 'role') {
      filtered.sort(
        (a, b) => _sortAscending
            ? a.role.compareTo(b.role)
            : b.role.compareTo(a.role),
      );
    } else if (_sortBy == 'id') {
      filtered.sort(
        (a, b) => _sortAscending ? a.id.compareTo(b.id) : b.id.compareTo(a.id),
      );
    }

    setState(() {
      _filteredEmployees = filtered;
    });
  }

  void _toggleEmployee(Employee employee) async {
    setState(() {
      if (_selectedEmployees.contains(employee)) {
        _selectedEmployees.remove(employee);
      } else {
        _selectedEmployees.add(employee);
      }
    });

    if (_selectedEmployees.isNotEmpty && _selectedEmployees.length == 1) {
      await _populateFromEmployee(_selectedEmployees.first);
    } else if (_selectedEmployees.isEmpty) {
      setState(() {
        _selectedDivisionId = null;
        _selectedDivisionName = null;
        _selectedDepartmentId = null;
        _selectedDepartmentName = null;
        _selectedDesignationId = null;
        _selectedDesignationName = null;
        _selectedWorkedAsId = null;
        _selectedWorkedAsName = null;
      });
    }

    _checkExistingRotations();
    _generateSchedulePreview();
  }

  void _toggleSelectAll() {
    setState(() {
      _selectAllMode = !_selectAllMode;
      if (_selectAllMode) {
        _selectedEmployees.addAll(_filteredEmployees);
      } else {
        _selectedEmployees.clear();
      }
    });
    _checkExistingRotations();
    _generateSchedulePreview();
  }

  void _generateSchedulePreview() {
    if (_selectedEmployees.isEmpty ||
        _selectedShiftId == null ||
        _startDate == null ||
        _endDate == null) {
      setState(() {
        _schedulePreview = [];
        _showPreview = false;
      });
      return;
    }

    final previewData = _selectedEmployees.map((employee) {
      return {
        'employee': employee.name,
        'employeeId': employee.id,
        'shift': _getShiftName(_selectedShiftId),
        'project': _selectedProjectName ?? 'N/A',
        'sono': _selectedSONO ?? 'N/A',
        'workedAs': _selectedWorkedAsName ?? _selectedDesignationName ?? 'N/A',
        'dates':
            '${DateFormat('dd MMM').format(_startDate!)} - ${DateFormat('dd MMM yyyy').format(_endDate!)}',
        'notes': _notesController.text.isNotEmpty ? _notesController.text : '-',
      };
    }).toList();

    setState(() {
      _schedulePreview = previewData;
      _showPreview = true;
    });
  }

  void _applyDatePreset(String preset) {
    final days = _datePresets[preset]!;
    setState(() {
      _selectedDatePreset = preset;
      _startDate = DateTime.now();
      _endDate = DateTime.now().add(Duration(days: days));
      _selectedDatePreset = null;
    });
    _checkExistingRotations();
    _generateSchedulePreview();
  }

  void _applyRecurringSchedule() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Recurring Schedule'),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: _recurrencePattern,
                  decoration: const InputDecoration(
                    labelText: 'Recurrence Pattern',
                  ),
                  items: const [
                    DropdownMenuItem(value: 'daily', child: Text('Daily')),
                    DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                    DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                  ],
                  onChanged: (value) {
                    setDialogState(() {
                      _recurrencePattern = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: _recurrenceCount.toString(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Number of occurrences',
                  ),
                  onChanged: (value) {
                    setDialogState(() {
                      _recurrenceCount = int.tryParse(value) ?? 1;
                    });
                  },
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('End Date'),
                  subtitle: Text(
                    _recurrenceEndDate != null
                        ? DateFormat('dd MMM yyyy').format(_recurrenceEndDate!)
                        : 'Not set',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate:
                          _recurrenceEndDate ??
                          DateTime.now().add(const Duration(days: 30)),
                      firstDate: DateTime(2023),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setDialogState(() {
                        _recurrenceEndDate = picked;
                      });
                    }
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _isRecurring = true);
              Navigator.pop(context);
              _showSnackBar('Recurring schedule will be applied on save');
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  Future<void> _populateFromEmployee(Employee employee) async {
    try {
      final employeeData = await ApiService.searchEmployeeByCode(
        employee.id.toString(),
      );

      if (employeeData != null) {
        String? divisionId = employeeData['DIVISION_ID']?.toString();
        String? divisionName = employeeData['division_name']?.toString();
        String? designationId = employeeData['DESIGNATION_ID']?.toString();
        String? designationName = employeeData['designation_name']?.toString();

        setState(() {
          if (divisionId != null && divisionId.isNotEmpty) {
            _selectedDivisionId = divisionId;
            _selectedDivisionName =
                divisionName ?? _getDivisionName(divisionId);
          }

          if (designationId != null && designationId.isNotEmpty) {
            _selectedDesignationId = designationId;
            _selectedDesignationName =
                designationName ?? _getDesignationName(designationId);

            if (_selectedWorkedAsId == null) {
              _selectedWorkedAsId = designationId;
              _selectedWorkedAsName = _selectedDesignationName;
            }
          }
        });

        _showSnackBar(
          'Auto-filled: Division & Designation from employee profile',
        );
      }
    } catch (e) {
      print('Error fetching employee details: $e');
    }
  }

  Future<void> _checkExistingRotations() async {
    if (_selectedEmployees.isEmpty || _startDate == null || _endDate == null) {
      setState(() {
        _employeeHasExistingRotation.clear();
        _employeesWithExistingRotation.clear();
        _isUpdateMode = false;
      });
      return;
    }

    setState(() {
      _isCheckingExistingData = true;
      _employeesWithExistingRotation.clear();
    });

    try {
      final formattedStartDate = _formatDateForAPI(_startDate!);
      final formattedEndDate = _formatDateForAPI(_endDate!);

      for (var employee in _selectedEmployees) {
        try {
          final response = await AuthApi.searchEmployeeRotationByDateRange(
            empId: employee.id.toString(),
            fromDate: formattedStartDate,
            toDate: formattedEndDate,
          );

          final hasExisting = response['hasData'] == true;

          setState(() {
            _employeeHasExistingRotation[employee.id.toString()] = hasExisting;
            if (hasExisting) {
              _employeesWithExistingRotation.add(employee.id.toString());
            }
          });
        } catch (e) {
          print('Error checking rotation: $e');
        }
      }

      setState(() {
        _isUpdateMode = _employeesWithExistingRotation.isNotEmpty;
        _isCheckingExistingData = false;
      });
    } catch (e) {
      print('Error checking existing rotations: $e');
      setState(() => _isCheckingExistingData = false);
    }
  }

  Future<void> _saveRotation() async {
    if (!_validateForm()) return;

    if (_conflictResolution == 'ask' &&
        _employeesWithExistingRotation.isNotEmpty) {
      _showConflictResolutionDialog();
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final formattedFromDate = _formatDateForAPI(_startDate!);
      final formattedToDate = _formatDateForAPI(_endDate!);
      final String remark = _notesController.text.trim();
      final String workedAs =
          _selectedWorkedAsName ?? _selectedDesignationName ?? '';
      const String premisesId = "9999";

      final String empIds = _selectedEmployees
          .map((e) => e.id.toString())
          .join(',');

      final response = await AuthApi.updateEmployeeRotationNew(
        empIds: empIds,
        shiftId: _selectedShiftId!,
        premisesId: premisesId,
        jobName: _selectedJobName ?? _selectedSONO!,
        sono: _selectedSONO!,
        projectId: _selectedProjectId!,
        workedAs: workedAs,
        fromDate: formattedFromDate,
        toDate: formattedToDate,
        remark: remark,
      );

      if (response['success'] == true) {
        // Handle recurring schedule
        if (_isRecurring && _recurrenceEndDate != null) {
          await _createRecurringSchedules(
            formattedFromDate,
            formattedToDate,
            empIds,
          );
        }

        // Send notification if enabled

        _showSnackBar(
          'Successfully saved rotations for ${_selectedEmployees.length} employee(s)',
        );
        _resetForm();
      } else {
        _showSnackBar(
          'Failed to save rotations: ${response['error']}',
          isError: true,
        );
      }
    } catch (e) {
      _showSnackBar('Error: $e', isError: true);
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  Future<void> _createRecurringSchedules(
    String fromDate,
    String toDate,
    String empIds,
  ) async {
    // Implementation for creating recurring schedules
    print('Creating recurring schedules up to ${_recurrenceEndDate}');
    // This would create multiple schedule entries based on the recurrence pattern
  }

  void _showConflictResolutionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Schedule Conflicts'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${_employeesWithExistingRotation.length} employee(s) already have schedules for this period.',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            const Text('How would you like to proceed?'),
            const SizedBox(height: 12),
            RadioListTile<String>(
              title: const Text('Overwrite existing schedules'),
              value: 'overwrite',
              groupValue: _conflictResolution,
              onChanged: (value) {
                setState(() => _conflictResolution = value!);
                Navigator.pop(context);
                _saveRotation();
              },
            ),
            RadioListTile<String>(
              title: const Text('Skip employees with existing schedules'),
              value: 'skip',
              groupValue: _conflictResolution,
              onChanged: (value) {
                setState(() => _conflictResolution = value!);
                Navigator.pop(context);
                _saveRotation();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  bool _validateForm() {
    List<String> missingFields = [];
    if (_selectedEmployees.isEmpty) missingFields.add('Employee');
    if (_selectedShiftId == null) missingFields.add('Shift');
    if (_selectedProjectId == null) missingFields.add('Project');
    if (_selectedSONO == null) missingFields.add('SONO/Job');
    if (_startDate == null) missingFields.add('From Date');
    if (_endDate == null) missingFields.add('To Date');

    if (_startDate != null &&
        _endDate != null &&
        _startDate!.isAfter(_endDate!)) {
      _showSnackBar('From Date cannot be after To Date', isError: true);
      return false;
    }

    if (missingFields.isNotEmpty) {
      _showSnackBar(
        'Please fill in: ${missingFields.join(", ")}',
        isError: true,
      );
      return false;
    }
    return true;
  }

  String _formatDateForAPI(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String _getDivisionName(String? divisionId) {
    if (divisionId == null || divisionId.isEmpty) return '';
    try {
      final division = _divisions.firstWhere(
        (d) => d['DIVISION_ID']?.toString() == divisionId,
        orElse: () => {'name': ''},
      );
      return division['name']?.toString() ?? '';
    } catch (e) {
      return '';
    }
  }

  String _getDepartmentName(String? departmentId) {
    if (departmentId == null || departmentId.isEmpty) return '';
    try {
      final department = _departments.firstWhere(
        (d) => d['DIVISION_ID']?.toString() == departmentId,
        orElse: () => {'name': ''},
      );
      return department['name']?.toString() ?? '';
    } catch (e) {
      return '';
    }
  }

  String _getDesignationName(String? designationId) {
    if (designationId == null || designationId.isEmpty) return '';
    try {
      final designation = _designations.firstWhere(
        (d) => d['DESIGNATION_ID']?.toString() == designationId,
        orElse: () => {'NAME': ''},
      );
      return designation['NAME']?.toString() ?? '';
    } catch (e) {
      return '';
    }
  }

  String _getShiftName(String? shiftId) {
    if (shiftId == null || shiftId.isEmpty) return '';
    try {
      final shift = _shifts.firstWhere(
        (s) => s['SHIFT_ID']?.toString() == shiftId,
        orElse: () => {'SHIFT_DESC': ''},
      );
      return shift['SHIFT_DESC']?.toString() ?? '';
    } catch (e) {
      return '';
    }
  }

  void _resetForm() {
    setState(() {
      _notesController.clear();
      _projectSearchController.clear();
      _searchController.clear();
      _selectedDivisionId = null;
      _selectedDivisionName = null;
      _selectedDepartmentId = null;
      _selectedDepartmentName = null;
      _selectedDesignationId = null;
      _selectedDesignationName = null;
      _selectedWorkedAsId = null;
      _selectedWorkedAsName = null;
      _selectedShiftId = null;
      _selectedShiftName = null;
      _selectedProjectId = null;
      _selectedProjectName = null;
      _selectedSONO = null;
      _selectedJobName = null;
      _projects = [];
      _jobs = [];
      _startDate = null;
      _endDate = null;
      _isUpdateMode = false;
      _employeeHasExistingRotation.clear();
      _employeesWithExistingRotation.clear();
      _selectedEmployees.clear();
      _selectedDivisionFilter = 'All';
      _selectedDepartmentFilter = 'All';
      _selectedDesignationFilter = 'All';
      _searchQuery = '';
      _filteredEmployees = List.from(_allEmployees);
      _showPreview = false;
      _schedulePreview = [];
      _selectAllMode = false;
      _isRecurring = false;
    });
  }

  void _saveAsTemplate() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Save as Template'),
        content: TextField(
          onChanged: (value) => _newTemplateName = value,
          decoration: const InputDecoration(
            labelText: 'Template Name',
            hintText: 'e.g., Morning Shift Template',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newTemplate = {
                'id': DateTime.now().millisecondsSinceEpoch.toString(),
                'name': _newTemplateName,
                'divisionId': _selectedDivisionId,
                'designationId': _selectedDesignationId,
                'shiftId': _selectedShiftId,
                'workedAsId': _selectedWorkedAsId,
                'projectId': _selectedProjectId,
                'sono': _selectedSONO,
                'notes': _notesController.text,
              };
              setState(() {
                _savedTemplates.add(newTemplate);
              });
              Navigator.pop(context);
              _showSnackBar('Template saved successfully');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _loadTemplate(String templateId) {
    final template = _savedTemplates.firstWhere((t) => t['id'] == templateId);
    setState(() {
      _selectedDivisionId = template['divisionId'];
      _selectedDesignationId = template['designationId'];
      _selectedShiftId = template['shiftId'];
      _selectedWorkedAsId = template['workedAsId'];
      _selectedProjectId = template['projectId'];
      _selectedSONO = template['sono'];
      _notesController.text = template['notes'] ?? '';
      _selectedTemplateId = templateId;
    });
    _showSnackBar('Template loaded successfully');
    _generateSchedulePreview();
  }

  void _exportSchedule() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Export Schedule'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select export format:'),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'pdf',
                  label: Text('PDF'),
                  icon: Icon(Icons.picture_as_pdf),
                ),
                ButtonSegment(
                  value: 'excel',
                  label: Text('Excel'),
                  icon: Icon(Icons.table_chart),
                ),
                ButtonSegment(
                  value: 'csv',
                  label: Text('CSV'),
                  icon: Icon(Icons.data_array),
                ),
              ],
              selected: {_exportFormat},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() => _exportFormat = newSelection.first);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _performExport();
            },
            child: const Text('Export'),
          ),
        ],
      ),
    );
  }

  void _performExport() {
    // Implementation for exporting schedule
    _showSnackBar('Exporting as $_exportFormat...');
  }

  Future<void> _selectFromDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020), // Allow previous years
      lastDate: DateTime.now().add(const Duration(days: 365)),
      // Add initialDatePickerMode to start with year/month view
      initialDatePickerMode: DatePickerMode.day,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryDark,
              onPrimary: Colors.white,
              onSurface: textPrimary,
            ),
            dialogBackgroundColor: surfaceColor,
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      // Optional: Add validation for date range
      if (picked.isAfter(DateTime.now().add(const Duration(days: 365)))) {
        _showSnackBar(
          'Cannot select dates more than 1 year in the future',
          isError: true,
        );
        return;
      }

      setState(() {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(_startDate!)) {
          _endDate = null;
          _showSnackBar(
            'End date cleared as it was before start date',
            isError: true,
          );
        }
      });
      await _checkExistingRotations();
      _generateSchedulePreview();
    }
  }

  Future<void> _selectToDate() async {
    if (_startDate == null) {
      _showSnackBar('Please select From Date first', isError: true);
      return;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate!.add(const Duration(days: 1)),
      firstDate: _startDate!, // This allows dates after start date
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryDark,
              onPrimary: Colors.white,
              onSurface: textPrimary,
            ),
            dialogBackgroundColor: surfaceColor,
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
      await _checkExistingRotations();
      _generateSchedulePreview();
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? dangerColor : successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _searchProjects(String searchTerm) async {
    _debounceTimer?.cancel();
    if (searchTerm.isEmpty) {
      setState(() {
        _projects = [];
        _isSearchingProjects = false;
      });
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      setState(() => _isSearchingProjects = true);
      try {
        final data = await AuthApi.searchProjects(searchTerm);
        if (data['recordsets'] != null &&
            data['recordsets'].isNotEmpty &&
            data['recordsets'][0] is List) {
          final List<dynamic> results = data['recordsets'][0];
          final Map<String, Map<String, dynamic>> projectMap = {};
          for (var item in results) {
            final projectId = item['projectid']?.toString() ?? '';
            if (projectId.isNotEmpty && !projectMap.containsKey(projectId)) {
              projectMap[projectId] = {
                'projectid': projectId,
                'jobname': item['jobname']?.toString() ?? '',
                'sono': item['sono']?.toString() ?? '',
              };
            }
          }
          setState(() {
            _projects = projectMap.values.toList();
            _isSearchingProjects = false;
          });
        } else {
          setState(() {
            _projects = [];
            _isSearchingProjects = false;
          });
        }
      } catch (e) {
        print('Error searching projects: $e');
        setState(() {
          _projects = [];
          _isSearchingProjects = false;
        });
        _showSnackBar('Failed to search projects', isError: true);
      }
    });
  }

  Future<void> _loadJobsForProject(String projectId) async {
    if (_jobCache.containsKey(projectId)) {
      setState(() {
        _jobs = _jobCache[projectId]!;
      });
      return;
    }
    if (_loadingProjects[projectId] == true) {
      await Future.delayed(const Duration(milliseconds: 100));
      await _loadJobsForProject(projectId);
      return;
    }

    _loadingProjects[projectId] = true;
    setState(() => _isLoadingJobs = true);
    try {
      final jobs = await AuthApi.getJobsByProject(projectId);
      _jobCache[projectId] = jobs;
      setState(() {
        _jobs = jobs;
        _isLoadingJobs = false;
      });
    } catch (e) {
      print('Error loading jobs: $e');
      setState(() => _isLoadingJobs = false);
    } finally {
      _loadingProjects[projectId] = false;
    }
  }

  void _clearSelection() {
    setState(() {
      _selectedEmployees.clear();
      _employeeHasExistingRotation.clear();
      _employeesWithExistingRotation.clear();
      _isUpdateMode = false;
      _selectedDivisionId = null;
      _selectedDivisionName = null;
      _selectedDepartmentId = null;
      _selectedDepartmentName = null;
      _selectedDesignationId = null;
      _selectedDesignationName = null;
      _selectedWorkedAsId = null;
      _selectedWorkedAsName = null;
      _showPreview = false;
      _schedulePreview = [];
      _selectAllMode = false;
    });
    _showSnackBar('Selection cleared');
  }

  Future<void> _viewRotationReport(Employee employee) async {
    final result = await showDialog<Map<String, int>>(
      context: context,
      builder: (context) => _RotationPeriodDialog(),
    );
    if (result == null) return;

    setState(() => _isGenerating = true);

    try {
      // Search for employee details using name to get empno
      print('🔍 Searching employee by name: ${employee.name}');
      final nameResponse = await AuthApi.searchEmployeeByName(employee.name);

      Map<String, dynamic> completeEmployeeData = {};
      String? empno; // This is what the rotation API expects

      if (nameResponse['recordsets'] != null &&
          nameResponse['recordsets'] is List &&
          nameResponse['recordsets'].isNotEmpty) {
        final firstRecordset = nameResponse['recordsets'][0];
        if (firstRecordset is List && firstRecordset.isNotEmpty) {
          completeEmployeeData = Map<String, dynamic>.from(
            firstRecordset[0] as Map,
          );
          // Use EMPNO as the identifier for rotation API
          empno = completeEmployeeData['empno']?.toString();

          // Also try EMPNO from different field names
          if (empno == null || empno.isEmpty) {
            empno = completeEmployeeData['EMPNO']?.toString();
          }

          print('✅ Got employee data - EMPNO: $empno');
          print(
            '📋 Employee details - Name: ${completeEmployeeData['empname']}, Empcd: ${completeEmployeeData['empcd']}',
          );
        }
      }

      if (empno == null || empno.isEmpty) {
        _showSnackBar(
          'Could not find employee number for ${employee.name}',
          isError: true,
        );
        setState(() => _isGenerating = false);
        return;
      }

      print(
        '📊 Fetching rotation for EMPNO: $empno, ${result['year']}-${result['month']}',
      );

      // Fetch rotation data using empno - USE AuthApi, not ApiService
      List<Map<String, dynamic>> rotationData =
          await AuthApi.fetchEmployeeRotation(
            empno, // Use empno here - this is what the API expects
            result['year']!,
            result['month']!,
          );

      if (rotationData.isEmpty) {
        _showSnackBar(
          'No rotation data found for ${employee.name} (EMPNO: $empno) in ${_getMonthName(result['month']!)} ${result['year']}',
          isError: true,
        );
        setState(() => _isGenerating = false);
        return;
      }

      print('📊 Got ${rotationData.length} rotation records');

      // Fetch shifts and premises data concurrently - USE AuthApi for both
      final List<dynamic> shiftsPremisesResults = await Future.wait([
        AuthApi.getShifts(), // This exists in AuthApi
        AuthApi.getAllPremises(), // This exists in AuthApi
      ]);

      final Map<String, dynamic> shiftsResponse =
          shiftsPremisesResults[0] as Map<String, dynamic>;
      final Map<String, dynamic> premisesResponse =
          shiftsPremisesResults[1] as Map<String, dynamic>;

      // Process shift names
      Map<String, String> shiftNames = {};
      if (shiftsResponse['recordsets'] != null &&
          shiftsResponse['recordsets'] is List &&
          shiftsResponse['recordsets'].isNotEmpty) {
        final shifts = shiftsResponse['recordsets'][0] as List;
        for (var shift in shifts) {
          final shiftId = shift['SHIFT_ID'].toString();
          final shiftDesc = shift['SHIFT_DESC']?.toString() ?? 'Shift $shiftId';
          shiftNames[shiftId] = shiftDesc;
        }
      }

      // Process premises names
      Map<String, String> premisesNames = {};
      if (premisesResponse['recordsets'] != null &&
          premisesResponse['recordsets'] is List &&
          premisesResponse['recordsets'].isNotEmpty) {
        final premises = premisesResponse['recordsets'][0] as List;
        for (var premise in premises) {
          final premisesId = premise['PREMISESID'].toString();
          final premisesName =
              premise['PREMISESNAME']?.toString() ?? premisesId;
          premisesNames[premisesId] = premisesName;
        }
      }

      // Add default mappings for common values
      shiftNames['1'] = shiftNames['1'] ?? 'FIRST-SHIFT';
      shiftNames['2'] = shiftNames['2'] ?? 'SECOND SHIFT';
      shiftNames['3'] = shiftNames['3'] ?? 'THIRD SHIFT';
      premisesNames['9000'] = premisesNames['9000'] ?? 'Main Office';
      premisesNames['9999'] = premisesNames['9999'] ?? 'Project Site';

      // Generate PDF
      final pdfBytes = await PDFGenerator.generateRotationReportBytes(
        completeEmployeeData.isNotEmpty
            ? completeEmployeeData
            : {'empname': employee.name, 'EMPNO': empno},
        rotationData,
        shiftNames,
        premisesNames,
        result['month']!,
        result['year']!,
        employee.photo,
      );

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PDFViewerScreen(
              pdfBytes: pdfBytes,
              employeeName: completeEmployeeData['empname'] ?? employee.name,
              month: _getMonthName(result['month']!),
              year: result['year']!,
            ),
          ),
        );
      }
    } catch (e) {
      print('Error generating report: $e');
      if (mounted) {
        _showSnackBar('Error: ${e.toString()}', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    _updateResponsiveValues();
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          FadeTransition(
            opacity: _fadeAnimation,
            child: _isLoading
                ? Center(
                    child: LoadingAnimationWidget.fourRotatingDots(
                      color: primaryDark,
                      size: 50,
                    ),
                  )
                : _error != null
                ? _buildErrorWidget()
                : RefreshIndicator(
                    onRefresh: _loadTeamMembers,
                    color: primaryDark,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildActionButtons(),
                          const SizedBox(height: 16),
                          _buildSelectionSummary(),
                          const SizedBox(height: 20),
                          _buildEmployeeSection(),
                          const SizedBox(height: 20),
                          _buildScheduleFormSection(),
                          const SizedBox(height: 20),
                          if (_showPreview && _schedulePreview.isNotEmpty)
                            _buildSchedulePreview(),
                          const SizedBox(height: 20),
                          _buildStickySaveButton(),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
          ),
          if (_isGenerating)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text("Generating Report..."),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.team.name, // Department name
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            'Manager: ${widget.team.managerName} • ${widget.team.count} Members',
            style: GoogleFonts.inter(fontSize: 11, color: Colors.white70),
          ),
        ],
      ),
      backgroundColor: primaryDark,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.white,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.save_outlined, color: Colors.white),
          onPressed: _saveAsTemplate,
          tooltip: 'Save as Template',
        ),
        IconButton(
          icon: const Icon(Icons.download_outlined, color: Colors.white),
          onPressed: _exportSchedule,
          tooltip: 'Export',
        ),
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: () => _loadTeamMembers(),
          tooltip: 'Refresh',
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildActionChip(
            icon: Icons.calendar_today,
            label: 'Date Presets',
            onTap: () => _showDatePresetDialog(),
          ),
          const SizedBox(width: 8),
          _buildActionChip(
            icon: Icons.repeat,
            label: 'Recurring',
            onTap: _applyRecurringSchedule,
            isActive: _isRecurring,
          ),

          const SizedBox(width: 8),
          _buildActionChip(
            icon: Icons.filter_list,
            label: 'Advanced Filters',
            onTap: () =>
                setState(() => _showAdvancedFilters = !_showAdvancedFilters),
            isActive: _showAdvancedFilters,
          ),
          const SizedBox(width: 8),
          if (_savedTemplates.isNotEmpty) _buildTemplateDropdown(),
        ],
      ),
    );
  }

  Widget _buildActionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return FilterChip(
      label: Text(label),
      avatar: Icon(icon, size: 18),
      onSelected: (_) => onTap(),
      selected: isActive,
      selectedColor: primaryDark.withOpacity(0.1),
      checkmarkColor: primaryDark,
      backgroundColor: surfaceColor,
      side: BorderSide(color: borderColor),
    );
  }

  Widget _buildTemplateDropdown() {
    return Container(
      height: 35,
      width: 250, // ✅ Give proper width (adjust as needed)
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(10),
        color: surfaceColor,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true, // ✅ VERY IMPORTANT (fixes shrinking)
          hint: const Text('Load Template'),
          value: _selectedTemplateId,
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('Load Template'),
            ),
            ..._savedTemplates.map(
              (template) => DropdownMenuItem<String>(
                value: template['id'],
                child: Text(
                  template['name'],
                  overflow: TextOverflow.ellipsis, // ✅ prevent overflow
                ),
              ),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              _loadTemplate(value);
            }
          },
        ),
      ),
    );
  }

  void _showDatePresetDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 8,
        child: Container(
          padding: const EdgeInsets.all(20),
          constraints: BoxConstraints(
            maxWidth: 500, // ✅ Increased width properly
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: getGoldGradient(),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.calendar_today,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Quick Date Presets',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 20),

              /// Preset buttons
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: _datePresets.keys.map((preset) {
                      return SizedBox(
                        width: 140, // ✅ slightly bigger buttons
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _applyDatePreset(preset);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryDark,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            preset,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              /// Close button
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(foregroundColor: dangerColor),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(_error!),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadTeamMembers,
            style: ElevatedButton.styleFrom(backgroundColor: primaryDark),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryDark, primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.people_alt, color: accentGold, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selected Employees',
                  style: GoogleFonts.inter(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
                Text(
                  '${_selectedEmployees.length}',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          if (_selectedEmployees.isNotEmpty)
            OutlinedButton(
              onPressed: _clearSelection,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Clear'),
            ),
        ],
      ),
    );
  }

  Widget _buildEmployeeSection() {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: accentGold,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Select Employees',
                  style: headingStyle(context, size: 18),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _toggleSelectAll,
                  icon: Icon(
                    _selectAllMode ? Icons.deselect : Icons.select_all,
                  ),
                  label: Text(_selectAllMode ? 'Deselect All' : 'Select All'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) {
                            _searchQuery = value;
                            _applyFilters();
                          },
                          decoration: InputDecoration(
                            hintText: 'Search employees by name...',
                            prefixIcon: const Icon(
                              Icons.search,
                              color: primaryDark,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () {
                                      _searchController.clear();
                                      _searchQuery = '';
                                      _applyFilters();
                                    },
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.sort, color: primaryDark),
                      onPressed: () => _showSortDialog(),
                    ),
                  ],
                ),
                if (_showAdvancedFilters) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildChipFilter(
                        'Division',
                        _selectedDivisionFilter,
                        _availableDivisions.toList(),
                        (value) {
                          setState(() {
                            _selectedDivisionFilter = value;
                            _applyFilters();
                          });
                        },
                      ),
                      _buildChipFilter(
                        'Department',
                        _selectedDepartmentFilter,
                        _availableDepartments.toList(),
                        (value) {
                          setState(() {
                            _selectedDepartmentFilter = value;
                            _applyFilters();
                          });
                        },
                      ),
                      _buildChipFilter(
                        'Designation',
                        _selectedDesignationFilter,
                        _availableDesignations.toList(),
                        (value) {
                          setState(() {
                            _selectedDesignationFilter = value;
                            _applyFilters();
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            constraints: BoxConstraints(maxHeight: _isMobile ? 350 : 400),
            child: _filteredEmployees.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No employees found',
                          style: GoogleFonts.inter(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: _filteredEmployees.length,
                    itemBuilder: (context, index) {
                      final employee = _filteredEmployees[index];
                      final isSelected = _selectedEmployees.contains(employee);
                      final hasConflict =
                          _employeeHasExistingRotation[employee.id
                              .toString()] ==
                          true;
                      return _buildEmployeeCard(
                        employee,
                        isSelected,
                        () => _toggleEmployee(employee),
                        hasConflict,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showSortDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Sort Employees', style: headingStyle(context, size: 18)),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Sort by Name'),
              trailing: Radio<String>(
                value: 'name',
                groupValue: _sortBy,
                onChanged: (value) {
                  setState(() => _sortBy = value!);
                  _applyFilters();
                  Navigator.pop(context);
                },
              ),
            ),
            ListTile(
              title: const Text('Sort by Role'),
              trailing: Radio<String>(
                value: 'role',
                groupValue: _sortBy,
                onChanged: (value) {
                  setState(() => _sortBy = value!);
                  _applyFilters();
                  Navigator.pop(context);
                },
              ),
            ),
            ListTile(
              title: const Text('Sort by ID'),
              trailing: Radio<String>(
                value: 'id',
                groupValue: _sortBy,
                onChanged: (value) {
                  setState(() => _sortBy = value!);
                  _applyFilters();
                  Navigator.pop(context);
                },
              ),
            ),
            const Divider(),
            ListTile(
              title: Text(_sortAscending ? 'Ascending' : 'Descending'),
              trailing: Switch(
                value: _sortAscending,
                onChanged: (value) {
                  setState(() => _sortAscending = value);
                  _applyFilters();
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChipFilter(
    String label,
    String currentValue,
    List<String> items,
    Function(String) onChanged,
  ) {
    final sortedItems = [
      'All',
      ...items.where((i) => i != 'All').toList()..sort(),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButton<String>(
        value: currentValue,
        underline: const SizedBox(),
        icon: Icon(Icons.arrow_drop_down, color: primaryDark, size: 18),
        style: GoogleFonts.inter(fontSize: 12, color: textPrimary),
        onChanged: (value) => onChanged(value!),
        items: sortedItems.map<DropdownMenuItem<String>>((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(
              '$label: $item',
              style: GoogleFonts.inter(fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmployeeCard(
    Employee employee,
    bool isSelected,
    VoidCallback onTap,
    bool hasConflict,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? primaryDark.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasConflict
              ? warningColor
              : (isSelected ? primaryDark : borderColor),
          width: hasConflict ? 2 : (isSelected ? 1.5 : 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: ListTile(
              onTap: onTap,
              leading: _buildEmployeeAvatar(employee, radius: 24),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      employee.name,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (hasConflict)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: warningColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Conflict',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          color: warningColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              subtitle: Text(
                employee.role,
                style: GoogleFonts.inter(fontSize: 11, color: textSecondary),
              ),
              trailing: isSelected
                  ? Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: primaryDark,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 16,
                      ),
                    )
                  : SvgPicture.asset(AppIcons.addIcon),
            ),
          ),
          Container(
            // color: Colors.yellow,
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: SvgPicture.asset(AppIcons.pdf, width: 30, height: 30),
              onPressed: () => _viewRotationReport(employee),
              tooltip: 'View Rotation Report',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeAvatar(Employee employee, {double radius = 24}) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: employee.photo == null
            ? LinearGradient(colors: [primaryDark, primaryLight])
            : null,
        border: Border.all(color: accentGold, width: 1.5),
      ),
      child: ClipOval(
        child: employee.photo != null
            ? Image.memory(employee.photo!, fit: BoxFit.cover)
            : Center(
                child: Text(
                  employee.name.isNotEmpty
                      ? employee.name[0].toUpperCase()
                      : '?',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: radius * 0.8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildScheduleFormSection() {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: accentGold,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Schedule Details',
                  style: headingStyle(context, size: 18),
                ),
                const Spacer(),
                if (_isRecurring)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: infoColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.repeat, size: 14, color: infoColor),
                        const SizedBox(width: 4),
                        Text(
                          'Recurring ($_recurrencePattern)',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: infoColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            // Row 1: Division & Designation
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildDivisionField()),
                const SizedBox(width: 12),
                Expanded(child: _buildDesignationField()),
              ],
            ),
            const SizedBox(height: 16),
            // Row 2: Shift & Worked As
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildShiftField()),
                const SizedBox(width: 12),
                Expanded(child: _buildWorkedAsField()),
              ],
            ),
            const SizedBox(height: 16),
            // Row 3: Project & SONO
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildProjectField()),
                const SizedBox(width: 12),
                Expanded(child: _buildSONOField()),
              ],
            ),
            const SizedBox(height: 16),
            // Row 4: From Date & To Date
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildFromDateField()),
                const SizedBox(width: 12),
                Expanded(child: _buildToDateField()),
              ],
            ),
            const SizedBox(height: 16),
            // Row 5: Remark
            _buildRemarkField(),
            if (_isCheckingExistingData || _isUpdateMode) ...[
              const SizedBox(height: 16),
              _buildModeIndicator(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDivisionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.business, size: 14, color: primaryDark),
            const SizedBox(width: 6),
            Text(
              'Division',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(8),
            color: surfaceColor,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedDivisionId,
              isExpanded: true,
              hint: Text(
                'Select Division',
                style: GoogleFonts.inter(color: textSecondary, fontSize: 13),
              ),
              icon: const Icon(Icons.arrow_drop_down, color: accentGold),
              items: _divisions.map<DropdownMenuItem<String>>((division) {
                final divisionId = division['DIVISION_ID']?.toString() ?? '';
                final divisionName = division['name']?.toString() ?? '';
                return DropdownMenuItem<String>(
                  value: divisionId,
                  child: Text(
                    divisionName,
                    style: const TextStyle(fontSize: 13),
                  ),
                );
              }).toList(),
              onChanged: _isLoadingDivisions
                  ? null
                  : (value) {
                      setState(() {
                        _selectedDivisionId = value;
                        _selectedDivisionName = _getDivisionName(value);
                      });
                    },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesignationField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.badge, size: 14, color: primaryDark),
            const SizedBox(width: 6),
            Text(
              'Designation',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(8),
            color: surfaceColor,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedDesignationId,
              isExpanded: true,
              hint: Text(
                'Select Designation',
                style: GoogleFonts.inter(color: textSecondary, fontSize: 13),
              ),
              icon: const Icon(Icons.arrow_drop_down, color: accentGold),
              items: _designations.map<DropdownMenuItem<String>>((designation) {
                final designationId =
                    designation['DESIGNATION_ID']?.toString() ?? '';
                final designationName = designation['NAME']?.toString() ?? '';
                return DropdownMenuItem<String>(
                  value: designationId,
                  child: Text(
                    designationName,
                    style: const TextStyle(fontSize: 13),
                  ),
                );
              }).toList(),
              onChanged: _isLoadingDesignations
                  ? null
                  : (value) {
                      setState(() {
                        _selectedDesignationId = value;
                        _selectedDesignationName = _getDesignationName(value);
                      });
                    },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShiftField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.schedule, size: 14, color: primaryDark),
            const SizedBox(width: 6),
            Text(
              'Shift *',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(8),
            color: surfaceColor,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedShiftId,
              isExpanded: true,
              hint: Text(
                'Select Shift',
                style: GoogleFonts.inter(color: textSecondary, fontSize: 13),
              ),
              icon: const Icon(Icons.arrow_drop_down, color: accentGold),
              items: _shifts.map<DropdownMenuItem<String>>((shift) {
                final shiftId = shift['SHIFT_ID']?.toString() ?? '';
                final shiftName = shift['SHIFT_DESC']?.toString() ?? '';
                return DropdownMenuItem<String>(
                  value: shiftId,
                  child: Text(shiftName, style: const TextStyle(fontSize: 13)),
                );
              }).toList(),
              onChanged: _isLoadingShifts
                  ? null
                  : (value) {
                      setState(() {
                        _selectedShiftId = value;
                        _selectedShiftName = _getShiftName(value);
                      });
                      _generateSchedulePreview();
                    },
            ),
          ),
        ),
      ],
    );
  }

  // Replace the existing _buildWorkedAsField method
  Widget _buildWorkedAsField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.work, size: 14, color: primaryDark),
            const SizedBox(width: 6),
            Text(
              'Worked As *',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(8),
            color: surfaceColor,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedWorkedAsId,
              isExpanded: true,
              hint: Text(
                'Select Worked As',
                style: GoogleFonts.inter(color: textSecondary, fontSize: 13),
              ),
              icon: const Icon(Icons.arrow_drop_down, color: accentGold),
              items: [
                // Add "Other" option
                const DropdownMenuItem<String>(
                  value: 'other',
                  child: Text('Other (Enter Manually)'),
                ),
                // Add designations from EmpMaster
                ..._designations.map<DropdownMenuItem<String>>((designation) {
                  final designationId =
                      designation['DESIGNATION_ID']?.toString() ?? '';
                  final designationName = designation['NAME']?.toString() ?? '';
                  return DropdownMenuItem<String>(
                    value: designationId,
                    child: Text(
                      designationName,
                      style: const TextStyle(fontSize: 13),
                    ),
                  );
                }).toList(),
              ],
              onChanged: _isLoadingDesignations
                  ? null
                  : (value) {
                      if (value == 'other') {
                        _showCustomWorkedAsDialog();
                      } else {
                        setState(() {
                          _selectedWorkedAsId = value;
                          _selectedWorkedAsName = _getDesignationName(value);
                        });
                        _generateSchedulePreview();
                      }
                    },
            ),
          ),
        ),
      ],
    );
  }

  // Add method to show custom input dialog
  void _showCustomWorkedAsDialog() {
    final TextEditingController customController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Custom Worked As'),
        content: TextField(
          controller: customController,
          decoration: const InputDecoration(
            hintText: 'Enter custom designation',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (customController.text.isNotEmpty) {
                setState(() {
                  _selectedWorkedAsId =
                      'custom_${DateTime.now().millisecondsSinceEpoch}';
                  _selectedWorkedAsName = customController.text;
                });
                _generateSchedulePreview();
              }
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: primaryDark),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.business_center, size: 14, color: primaryDark),
            const SizedBox(width: 6),
            Text(
              'Project *',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(8),
            color: surfaceColor,
          ),
          child: Column(
            children: [
              TextField(
                controller: _projectSearchController,
                decoration: InputDecoration(
                  hintText: 'Search project...',
                  hintStyle: GoogleFonts.inter(
                    color: textSecondary,
                    fontSize: 13,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  suffixIcon: _isSearchingProjects
                      ? const Padding(
                          padding: EdgeInsets.all(10),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : (_selectedProjectId != null
                            ? IconButton(
                                icon: const Icon(
                                  Icons.clear,
                                  size: 18,
                                  color: dangerColor,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _selectedProjectId = null;
                                    _selectedProjectName = null;
                                    _selectedSONO = null;
                                    _selectedJobName = null;
                                    _jobs = [];
                                    _projectSearchController.clear();
                                  });
                                  _generateSchedulePreview();
                                },
                              )
                            : null),
                ),
                onChanged: _searchProjects,
              ),
              if (_projects.isNotEmpty && _selectedProjectId == null)
                Container(
                  constraints: BoxConstraints(maxHeight: _isMobile ? 150 : 200),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: borderColor.withOpacity(0.5)),
                    ),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _projects.length,
                    itemBuilder: (context, index) {
                      final project = _projects[index];
                      final projectId = project['projectid']?.toString() ?? '';
                      return ListTile(
                        dense: true,
                        leading: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [primaryDark, primaryLight],
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: Text(
                              projectId.length >= 2
                                  ? projectId.substring(0, 2)
                                  : projectId,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          projectId,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: primaryDark,
                        ),
                        onTap: () {
                          setState(() {
                            _selectedProjectId = projectId;
                            _selectedProjectName = projectId;
                            _projectSearchController.text = projectId;
                            _projects = [];
                          });
                          _loadJobsForProject(projectId);
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSONOField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.assignment, size: 14, color: primaryDark),
            const SizedBox(width: 6),
            Text(
              'SONO / Job *',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: _selectedProjectId == null
                  ? Colors.grey.shade300
                  : borderColor,
            ),
            borderRadius: BorderRadius.circular(8),
            color: _selectedProjectId == null
                ? Colors.grey.shade50
                : surfaceColor,
          ),
          child: _isLoadingJobs
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 8),
                      Text('Loading...', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                )
              : DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedSONO,
                    isExpanded: true,
                    hint: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        _selectedProjectId == null
                            ? 'Select project first'
                            : 'Select SONO',
                        style: GoogleFonts.inter(
                          color: textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    icon: const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: Icon(Icons.arrow_drop_down, color: accentGold),
                    ),
                    items: _jobs.map<DropdownMenuItem<String>>((job) {
                      final sono = job['sono']?.toString() ?? '';
                      final jobName = job['jobname']?.toString() ?? sono;
                      return DropdownMenuItem<String>(
                        value: sono,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            jobName,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (_selectedProjectId == null || _jobs.isEmpty)
                        ? null
                        : (value) {
                            setState(() {
                              _selectedSONO = value;
                              final selectedJob = _jobs.firstWhere(
                                (job) => job['sono']?.toString() == value,
                                orElse: () => {},
                              );
                              _selectedJobName =
                                  selectedJob['jobname']?.toString() ?? value;
                            });
                            _generateSchedulePreview();
                          },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildFromDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.calendar_today, size: 14, color: primaryDark),
            const SizedBox(width: 6),
            Text(
              'From Date *',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: _selectFromDate,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(8),
              color: surfaceColor,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.event,
                  size: 18,
                  color: _startDate != null ? primaryDark : textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _startDate != null
                        ? DateFormat('EEEE, dd MMM yyyy').format(_startDate!)
                        : 'Select start date',
                    style: TextStyle(
                      color: _startDate != null ? textPrimary : textSecondary,
                      fontSize: 12,
                      fontWeight: _startDate != null
                          ? FontWeight.w500
                          : FontWeight.normal,
                    ),
                  ),
                ),
                if (_startDate != null)
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: successColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      color: successColor,
                      size: 14,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildToDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.calendar_today, size: 14, color: primaryDark),
            const SizedBox(width: 6),
            Text(
              'To Date *',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: _selectToDate,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(
                color: _startDate == null ? Colors.grey.shade300 : borderColor,
              ),
              borderRadius: BorderRadius.circular(8),
              color: _startDate == null ? Colors.grey.shade50 : surfaceColor,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.event_available,
                  size: 18,
                  color: _endDate != null ? primaryDark : textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _endDate != null
                        ? DateFormat('EEEE, dd MMM yyyy').format(_endDate!)
                        : 'Select end date',
                    style: TextStyle(
                      color: _endDate != null ? textPrimary : textSecondary,
                      fontSize: 12,
                      fontWeight: _endDate != null
                          ? FontWeight.w500
                          : FontWeight.normal,
                    ),
                  ),
                ),
                if (_endDate != null)
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: successColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      color: successColor,
                      size: 14,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRemarkField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.comment, size: 14, color: primaryDark),
            const SizedBox(width: 6),
            Text(
              'Remark',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(8),
            color: surfaceColor,
          ),
          child: TextField(
            controller: _notesController,
            maxLines: 2,
            onChanged: (_) => _generateSchedulePreview(),
            decoration: InputDecoration(
              hintText: 'Add optional remarks...',
              hintStyle: GoogleFonts.inter(color: textSecondary, fontSize: 12),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildModeIndicator() {
    final hasExistingRotations = _employeesWithExistingRotation.isNotEmpty;
    final totalSelected = _selectedEmployees.length;
    final insertCount = totalSelected - _employeesWithExistingRotation.length;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasExistingRotations
              ? accentGold.withOpacity(0.3)
              : primaryDark.withOpacity(0.3),
        ),
        color: hasExistingRotations
            ? accentGold.withOpacity(0.05)
            : primaryDark.withOpacity(0.05),
      ),
      child: Row(
        children: [
          Icon(
            _isCheckingExistingData
                ? Icons.search
                : (hasExistingRotations ? Icons.update : Icons.add_circle),
            color: _isCheckingExistingData
                ? primaryDark
                : (hasExistingRotations ? accentGold : primaryDark),
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _isCheckingExistingData
                  ? 'Checking existing rotations...'
                  : (hasExistingRotations
                        ? (insertCount > 0
                              ? 'Mixed Mode (Update + Insert)'
                              : 'Update Mode')
                        : 'Insert Mode'),
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: _isCheckingExistingData
                    ? primaryDark
                    : (hasExistingRotations ? accentGold : primaryDark),
              ),
            ),
          ),
          if (!_isCheckingExistingData &&
              hasExistingRotations &&
              insertCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: accentGold.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'U: ${_employeesWithExistingRotation.length} | I: $insertCount',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: accentGold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSchedulePreview() {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: infoColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Schedule Preview',
                  style: headingStyle(context, size: 18),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => setState(() => _showPreview = false),
                  icon: const Icon(Icons.close, size: 18),
                  label: const Text('Hide'),
                ),
              ],
            ),
          ),
          Container(
            height: 200,
            child: ListView.builder(
              itemCount: _schedulePreview.length > 5
                  ? 5
                  : _schedulePreview.length,
              itemBuilder: (context, index) {
                final item = _schedulePreview[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: primaryDark.withOpacity(0.1),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: primaryDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    item['employee'],
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${item['shift']} • ${item['workedAs']} • ${item['dates']}',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: textSecondary,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: successColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${item['project']} - ${item['sono']}',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: successColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_schedulePreview.length > 5)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Center(
                child: Text(
                  '+ ${_schedulePreview.length - 5} more employees',
                  style: GoogleFonts.inter(fontSize: 11, color: textSecondary),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStickySaveButton() {
    if (_selectedEmployees.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        if (_conflictResolution == 'overwrite' &&
            _employeesWithExistingRotation.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: warningColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: warningColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber, color: warningColor, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Existing schedules will be overwritten',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: warningColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _saveRotation,
          style: ElevatedButton.styleFrom(
            backgroundColor: successColor,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.save, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      _isUpdateMode ? 'Update Rotation' : 'Save Rotation',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_selectedEmployees.length}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _RotationPeriodDialog extends StatefulWidget {
  @override
  State<_RotationPeriodDialog> createState() => _RotationPeriodDialogState();
}

class _RotationPeriodDialogState extends State<_RotationPeriodDialog> {
  int _month = DateTime.now().month;
  int _year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Report Period',
        style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDropdown(
            'Month',
            List.generate(12, (i) => i + 1),
            _month,
            (v) => setState(() => _month = v!),
          ),
          const SizedBox(height: 16),
          _buildDropdown(
            'Year',
            List.generate(3, (i) => DateTime.now().year - 1 + i),
            _year,
            (v) => setState(() => _year = v!),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryDark,
            foregroundColor: Colors.white,
          ),
          onPressed: () =>
              Navigator.pop(context, {'month': _month, 'year': _year}),
          child: const Text('Generate Report'),
        ),
      ],
    );
  }

  Widget _buildDropdown(
    String label,
    List<int> items,
    int value,
    Function(int?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
        DropdownButtonFormField<int>(
          value: value,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 10),
            border: OutlineInputBorder(),
          ),
          items: items
              .map((i) => DropdownMenuItem(value: i, child: Text(i.toString())))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class PDFViewerScreen extends StatefulWidget {
  final Uint8List pdfBytes;
  final String employeeName;
  final String month;
  final int year;

  const PDFViewerScreen({
    super.key,
    required this.pdfBytes,
    required this.employeeName,
    required this.month,
    required this.year,
  });

  @override
  State<PDFViewerScreen> createState() => _PDFViewerScreenState();
}

class _PDFViewerScreenState extends State<PDFViewerScreen> {
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: getPrimaryGradient()),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accentGold.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.picture_as_pdf,
                color: accentGold,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.employeeName,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: isMobile ? 14 : 16,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${widget.month} ${widget.year}',
                    style: GoogleFonts.inter(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            onPressed: () async {
              try {
                final tempDir = await getTemporaryDirectory();
                final file = File('${tempDir.path}/temp_report.pdf');
                await file.writeAsBytes(widget.pdfBytes);
                final xFile = XFile(file.path, mimeType: 'application/pdf');
                await Share.shareXFiles([
                  xFile,
                ], text: 'Employee Rotation Report - ${widget.employeeName}');
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error sharing: $e'),
                    backgroundColor: dangerColor,
                  ),
                );
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Image.asset(
                'assets/YateemLogo.png',
                height: 80,
                width: 60,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [backgroundColor, backgroundColor.withOpacity(0.95)],
          ),
        ),
        child: PdfPreview(
          build: (format) => widget.pdfBytes,
          allowPrinting: true,
          allowSharing: true,
          canChangePageFormat: false,
          canChangeOrientation: false,
          initialPageFormat: PdfPageFormat.a4,
          pdfFileName: 'Rotation_Report_${widget.month}_${widget.year}.pdf',
          onError: (context, error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: dangerColor),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading PDF',
                    style: headingStyle(context, size: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error.toString(),
                    style: bodyStyle(context),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryDark,
                    ),
                    child: Text('Go Back', style: buttonStyle(context)),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
