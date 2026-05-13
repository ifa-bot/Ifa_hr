// lib/pages/login_page_desktop.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:yateem_app/core/constants/app_styles.dart';
import 'package:yateem_app/resposives/signinpage.dart';
import 'package:yateem_app/testFiles/emp_home.dart';

import '../../api/auth_api_new.dart';
import '../screens/employee/employee_home.dart';
import 'employeeHomeDesktop.dart';
import 'employeeHomeTab.dart';

class LoginPageDesktop extends StatefulWidget {
  const LoginPageDesktop({super.key});

  @override
  State<LoginPageDesktop> createState() => _LoginPageDesktopState();
}

class _LoginPageDesktopState extends State<LoginPageDesktop> {
  final Color primaryDark = const Color(0xFF251973);
  final Color secondaryDark = const Color(0xFF241C59);
  final Color accentGold = const Color(0xFFBFA584);
  final Color neutralBlack = const Color(0xFF0D0D0D);
  final Color backgroundColor = Colors.white;
  final Color surfaceColor = const Color(0xFFF5F4FA);
  final Color lightSurface = const Color(0xFFFAF9FF);
  final Color borderColor = const Color(0xFFE8E6F0);
  final Color textSecondary = const Color(0xFF5D5B7A);

  final TextEditingController _empCodeController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  Map<String, dynamic>? _employeeData;
  String? _employeeName;
  String? _employeeDesignation;
  String? _empid;
  String? _empcd;
  String? _empno;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600 && screenWidth < 1200;
    final isDesktop = screenWidth >= 1200;

    return Scaffold(
      backgroundColor: surfaceColor,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: -100,
              right: -150,
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [primaryDark.withOpacity(0.08), Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -120,
              left: -120,
              child: Container(
                width: 360,
                height: 360,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [accentGold.withOpacity(0.1), Colors.transparent],
                  ),
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isDesktop ? 40 : 24),
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 1400 : (isTablet ? 900 : 600),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isDesktop || isTablet)
                        Expanded(
                          flex: isDesktop ? 5 : 4,
                          child: _buildWelcomeSection(isDesktop, isTablet),
                        ),
                      SizedBox(width: (isDesktop || isTablet) ? 32 : 0),
                      Expanded(
                        flex: isDesktop ? 4 : 5,
                        child: _buildLoginSection(isDesktop, isTablet),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(bool isDesktop, bool isTablet) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 40 : 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryDark, secondaryDark],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.3),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accentGold, width: 2),
                ),
                child: Image.asset(AppImages.logo),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YATEEM AIR CONDITIONING WLL',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: isDesktop ? 18 : 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _employeeName != null
                          ? 'Welcome, $_employeeName!'
                          : 'Employee Portal',
                      style: GoogleFonts.poppins(
                        color: accentGold.withOpacity(0.9),
                        fontSize: isDesktop ? 16 : 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          Text(
            'Welcome',
            style: GoogleFonts.lato(
              color: Colors.white,
              fontSize: isDesktop ? 56 : 42,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          Text(
            _employeeName != null ? '$_employeeName!' : 'to Employee Portal',
            style: GoogleFonts.poppins(
              color: accentGold,
              fontSize: isDesktop ? 56 : 42,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 20),
          if (_employeeName != null) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accentGold.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Employee Details',
                    style: GoogleFonts.inter(
                      color: accentGold,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDesktopInfoRow('Employee ID', _empid),
                  _buildDesktopInfoRow('Employee Code', _empcd),
                  _buildDesktopInfoRow('Employee Number', _empno),
                  if (_employeeDesignation != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: accentGold.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        _employeeDesignation!,
                        style: GoogleFonts.inter(
                          color: accentGold,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  _buildFeatureItem(
                    Icons.security,
                    'Secure Authentication',
                    'Enterprise-grade security for your data',
                  ),
                  const SizedBox(height: 16),
                  _buildFeatureItem(
                    Icons.dashboard_customize,
                    'Employee Dashboard',
                    'Access your work schedules and tasks',
                  ),
                  const SizedBox(height: 16),
                  _buildFeatureItem(
                    Icons.sync_alt,
                    'Shift Management',
                    'View and manage your shift rotations',
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoginSection(bool isDesktop, bool isTablet) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 40 : 30),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: primaryDark,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '1',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              Container(
                width: 60,
                height: 2,
                color: borderColor,
                margin: const EdgeInsets.symmetric(horizontal: 12),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _employeeData != null ? primaryDark : borderColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '2',
                    style: GoogleFonts.inter(
                      color: _employeeData != null
                          ? Colors.white
                          : textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'ID Verification',
                style: GoogleFonts.inter(
                  color: primaryDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Text(
                'Access Granted',
                style: GoogleFonts.inter(
                  color: _employeeData != null ? primaryDark : textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Form(
            key: _formKey,
            child: Column(
              children: [
                _buildDesktopEmployeeCodeField(),
                const SizedBox(height: 32),
                _buildDesktopLoginButton(),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: primaryDark.withOpacity(0.03),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: primaryDark.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Image.asset(AppImages.logo),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Yateem Air Conditioning WLL Secure Portal',
                        style: GoogleFonts.inter(
                          color: primaryDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Enter your employee code, number, or ID to access the system.',
                        style: GoogleFonts.inter(
                          color: textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_employeeData == null) ...[
            const SizedBox(height: 24),
            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SignupPage()),
                  );
                },
                style: TextButton.styleFrom(
                  foregroundColor: primaryDark,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    children: [
                      TextSpan(
                        text: "Don't have an account? ",
                        style: TextStyle(color: textSecondary),
                      ),
                      TextSpan(
                        text: "Sign up",
                        style: TextStyle(
                          color: primaryDark,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: accentGold.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: accentGold, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopInfoRow(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: GoogleFonts.inter(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
          ),
          Text(
            ':',
            style: GoogleFonts.inter(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopEmployeeCodeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Employee Code / ID / Number',
          style: GoogleFonts.inter(
            color: secondaryDark,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          keyboardType: TextInputType.text,
          controller: _empCodeController,
          style: GoogleFonts.inter(
            color: neutralBlack,
            fontWeight: FontWeight.w500,
            fontSize: 18,
          ),
          decoration: InputDecoration(
            hintText: 'e.g., 618, 172, or empid',
            hintStyle: GoogleFonts.lato(color: Colors.brown.withOpacity(0.3)),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 20, right: 12),
              child: Icon(Icons.badge_outlined, color: primaryDark, size: 28),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: primaryDark, width: 2),
            ),
            filled: true,
            fillColor: surfaceColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 20,
            ),
          ),
          validator: (value) =>
              value?.isEmpty ?? true ? 'Please enter your Employee Code' : null,
          onFieldSubmitted: (value) async {
            if (value.isNotEmpty) {
              await _handleLogin();
            }
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Enter your empcd (618), empno (172), or empid',
          style: GoogleFonts.inter(color: textSecondary, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildDesktopLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryDark,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _employeeData != null ? 'Access Dashboard' : 'Sign In',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _employeeData != null
                          ? Icons.dashboard_rounded
                          : Icons.arrow_forward_rounded,
                      size: 20,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (_empCodeController.text.isEmpty) {
      _showErrorSnackbar('Please enter your Employee Code/ID');
      return;
    }

    if (_employeeData != null) {
      _navigateToEmployeeHome();
      return;
    }

    setState(() => _isLoading = true);

    try {
      final empId = _empCodeController.text.trim();
      print('🔍 Comprehensive search for ID: $empId');

      final employee = await AuthApiService.searchEmployeeById(empId);

      if (employee != null) {
        final empcd =
            employee['empcd']?.toString() ?? employee['EMPCD']?.toString();
        final empno =
            employee['empno']?.toString() ?? employee['EMPNO']?.toString();
        final empid =
            employee['empid']?.toString() ?? employee['EMPID']?.toString();

        print('✅ Employee found via searchEmployee:');
        print('   - empcd: $empcd');
        print('   - empno: $empno');
        print('   - empid: $empid');

        setState(() {
          _employeeData = employee;
          _employeeName =
              employee['empname']?.toString() ??
              employee['EMPNAME']?.toString() ??
              'Employee';

          _empid = empid;
          _empcd = empcd;
          _empno = empno;

          _employeeDesignation =
              employee['designationds']?.toString() ??
              employee['designationDs']?.toString() ??
              employee['DESIGNATION']?.toString() ??
              employee['designation_name']?.toString();
        });

        _showSuccessSnackbar('Welcome, $_employeeName!');

        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            _navigateToEmployeeHome();
          }
        });
      } else {
        _showErrorSnackbar('No employee found with ID: $empId');
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('❌ Login error: $e');
      _showErrorSnackbar('Error connecting to server. Please try again.');
      setState(() => _isLoading = false);
    }
  }

  void _navigateToEmployeeHome() {
    print('🟢 Navigating to Employee Home');
    print('   - empcd: $_empcd');
    print('   - empno: $_empno');
    print('   - empid: $_empid');

    final completeEmployeeData = {
      ...?_employeeData,
      'empid': _empid,
      'empcd': _empcd,
      'empno': _empno,
      'empname': _employeeName,
      'designation': _employeeDesignation,
    };

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => EmployeeHomeNewTest(
          employeeId: _empcd ?? _empno ?? _empid ?? '',
          employeeData: completeEmployeeData,
        ),
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFFE63946),
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        backgroundColor: primaryDark,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  void dispose() {
    _empCodeController.dispose();
    super.dispose();
  }
}

class EmployeeHomeResponsive extends StatelessWidget {
  final String employeeId;
  final Map<String, dynamic> employeeData;

  const EmployeeHomeResponsive({
    super.key,
    required this.employeeId,
    required this.employeeData,
  });

  @override
  Widget build(BuildContext context) {
    print('📱 EmployeeHomeResponsive received:');
    print('   - employeeId: $employeeId');
    print('   - empcd: ${employeeData['empcd']}');
    print('   - empno: ${employeeData['empno']}');
    print('   - empname: ${employeeData['empname']}');

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return EmployeeHome(
            employeeId: employeeId,
            employeeData: employeeData,
          );
        } else if (constraints.maxWidth >= 600 && constraints.maxWidth < 1200) {
          return EmployeeHomeTablet(
            employeeId: employeeId,
            employeeData: employeeData,
          );
        } else {
          return EmployeeHomeDesktop(
            employeeId: employeeId,
            employeeData: employeeData,
          );
        }
      },
    );
  }
}
