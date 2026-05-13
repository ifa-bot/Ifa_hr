// lib/screens/login_page_tablet.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../api/auth_api_new.dart';
import '../screens/admin/shift_rotation.dart';
import '../screens/employee/employee_home.dart';

class LoginPageTablet extends StatefulWidget {
  const LoginPageTablet({super.key});

  @override
  State<LoginPageTablet> createState() => _LoginPageTabletState();
}

class _LoginPageTabletState extends State<LoginPageTablet> {
  final Color primaryDark = const Color(0xFF251973);
  final Color secondaryDark = const Color(0xFF241C59);
  final Color accentGold = const Color(0xFFBFA584);
  final Color neutralBlack = const Color(0xFF0D0D0D);
  final Color backgroundColor = Colors.white;
  final Color surfaceColor = const Color(0xFFF5F4FA);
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
    return Scaffold(
      backgroundColor: surfaceColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Background decorative elements
            Positioned(
              top: -80,
              right: -120,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [primaryDark.withOpacity(0.08), Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -80,
              left: -80,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [accentGold.withOpacity(0.1), Colors.transparent],
                  ),
                ),
              ),
            ),

            // Main content
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left side - Company Info (compact for tablet)
                      Expanded(flex: 4, child: _buildCompanyInfoSection()),
                      const SizedBox(width: 24),

                      // Right side - Login Form
                      Expanded(flex: 5, child: _buildLoginSection()),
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

  Widget _buildCompanyInfoSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryDark, secondaryDark],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Company Logo and Name
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accentGold, width: 2),
                ),
                child: Image.asset('assets/YateemLogo.png'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YATEEM AIR CONDITIONING WLL',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      _employeeName != null
                          ? 'Welcome, $_employeeName!'
                          : 'Employee Portal',
                      style: GoogleFonts.poppins(
                        color: accentGold.withOpacity(0.9),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),

          // Welcome Text
          Text(
            'Welcome',
            style: GoogleFonts.lato(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            _employeeName != null ? '$_employeeName!' : 'to Employee Portal',
            style: GoogleFonts.poppins(
              color: accentGold,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 20),

          // Quick Info or Features
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _buildQuickFeature(Icons.security, 'Secure Access'),
                const SizedBox(height: 12),
                _buildQuickFeature(Icons.schedule, 'Shift Management'),
                const SizedBox(height: 12),
                _buildQuickFeature(Icons.dashboard, 'Employee Dashboard'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickFeature(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: accentGold, size: 20),
        const SizedBox(width: 12),
        Text(
          text,
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginSection() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress Steps
          Row(
            children: [
              _buildStepIndicator('1', 'ID Verification', true),
              Expanded(
                child: Container(
                  height: 2,
                  color: borderColor,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
              _buildStepIndicator('2', 'Access Granted', _employeeData != null),
            ],
          ),

          const SizedBox(height: 28),

          // Form
          Form(
            key: _formKey,
            child: Column(
              children: [
                _buildEmployeeCodeField(),
                const SizedBox(height: 24),
                _buildLoginButton(),

                if (_employeeData != null) ...[
                  const SizedBox(height: 24),
                  _buildEmployeeInfoCard(),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Footer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: primaryDark.withOpacity(0.03),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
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
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Image.asset('assets/CompLogo.png'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Enter your employee code, number, or ID to access the system.',
                    style: GoogleFonts.inter(
                      color: textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(String step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isActive ? primaryDark : borderColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              step,
              style: GoogleFonts.inter(
                color: isActive ? Colors.white : textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            color: isActive ? primaryDark : textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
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
          'Employee Code / ID / Number',
          style: GoogleFonts.inter(
            color: secondaryDark,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _empCodeController,
          style: GoogleFonts.inter(
            color: neutralBlack,
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
          decoration: InputDecoration(
            hintText: 'e.g., 618, 172, or empid',
            hintStyle: GoogleFonts.lato(color: Colors.brown.withOpacity(0.3)),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 16, right: 8),
              child: Icon(Icons.badge_outlined, color: primaryDark, size: 24),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryDark, width: 2),
            ),
            filled: true,
            fillColor: surfaceColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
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
      ],
    );
  }

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryDark,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _employeeData != null ? 'Continue to Dashboard' : 'Login',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _employeeData != null
                        ? Icons.dashboard_rounded
                        : Icons.arrow_forward_rounded,
                    size: 20,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildEmployeeInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primaryDark.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryDark.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: primaryDark, size: 20),
              const SizedBox(width: 8),
              Text(
                'Authentication Successful',
                style: GoogleFonts.inter(
                  color: primaryDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoRow('Employee ID', _empid),
          _buildInfoRow('Employee Code', _empcd),
          _buildInfoRow('Employee Number', _empno),
          if (_employeeDesignation != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: primaryDark.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _employeeDesignation!,
                style: GoogleFonts.inter(
                  color: primaryDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: GoogleFonts.inter(color: textSecondary, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(
                color: neutralBlack,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (_empCodeController.text.isEmpty) {
      _showErrorSnackbar('Please enter your Employee Code/ID');
      return;
    }

    if (_employeeData != null) {
      _navigateToDashboard();
      return;
    }

    setState(() => _isLoading = true);

    try {
      final empId = _empCodeController.text.trim();
      final employee = await AuthApiService.searchEmployeeById(empId);

      if (employee != null) {
        setState(() {
          _employeeData = employee;
          _employeeName =
              employee['empname']?.toString() ??
              employee['EMPNAME']?.toString() ??
              'Employee';
          _empid =
              employee['empid']?.toString() ?? employee['EMPID']?.toString();
          _empcd =
              employee['empcd']?.toString() ?? employee['EMPCD']?.toString();
          _empno =
              employee['empno']?.toString() ?? employee['EMPNO']?.toString();
          _employeeDesignation =
              employee['designationds']?.toString() ??
              employee['designationDs']?.toString() ??
              employee['DESIGNATION']?.toString();
        });

        _showSuccessSnackbar('Welcome, $_employeeName!');

        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) _navigateToDashboard();
        });
      } else {
        _showErrorSnackbar('No employee found with ID: $empId');
      }
    } catch (e) {
      print('❌ Login error: $e');
      _showErrorSnackbar('Error connecting to server. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _navigateToDashboard() {
    if (_empcd == '618') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => Shift_Rotation(
            employeeId: _empcd ?? _empno ?? _empid ?? '',
            employeeData: {
              ...?_employeeData,
              'empid': _empid,
              'empcd': _empcd,
              'empno': _empno,
              'empname': _employeeName,
            },
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => EmployeeHome(
            employeeId: _empcd ?? _empno ?? _empid ?? '',
            employeeData: {
              ...?_employeeData,
              'empid': _empid,
              'empcd': _empcd,
              'empno': _empno,
              'empname': _employeeName,
            },
          ),
        ),
      );
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: const Color(0xFFE63946),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter(color: Colors.white)),
        backgroundColor: primaryDark,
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
