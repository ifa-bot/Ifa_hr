// lib/responsives/shift_rotation_responsive.dart
// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../api/auth_api.dart' show AuthApi;

class ShiftRotationResponsive extends StatefulWidget {
  final String employeeId;
  final Map<String, dynamic> employeeData;

  const ShiftRotationResponsive({
    super.key,
    required this.employeeId,
    required this.employeeData,
  });

  @override
  State<ShiftRotationResponsive> createState() =>
      _ShiftRotationResponsiveState();
}

class _ShiftRotationResponsiveState extends State<ShiftRotationResponsive>
    with SingleTickerProviderStateMixin {
  // Enhanced Modern Color Palette
  final Color primaryDark = const Color(0xFF1E2A5A);
  final Color primaryLight = const Color(0xFF3A4A7A);
  final Color accentGold = const Color(0xFFD4AF37);
  final Color accentGoldLight = const Color(0xFFE5C87C);
  final Color backgroundColor = const Color(0xFFF0F4F8);
  final Color surfaceColor = Colors.white;
  final Color borderColor = const Color(0xFFE2E8F0);
  final Color textPrimary = const Color(0xFF1E293B);
  final Color textSecondary = const Color(0xFF64748B);
  final Color successColor = const Color(0xFF10B981);
  final Color warningColor = const Color(0xFFF59E0B);
  final Color dangerColor = const Color(0xFFEF4444);
  final Color infoColor = const Color(0xFF3B82F6);

  DateTime? _bulkStartDate;
  DateTime? _bulkEndDate;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isSubmitting = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Responsive variables
  late bool _isMobile;
  late bool _isTablet;
  late bool _isDesktop;
  late double _horizontalPadding;
  late double _verticalPadding;
  late double _cardPadding;
  late double _elementSpacing;
  late double _contentWidth;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();

    print('🔵 ShiftRotationResponsive initState started');
    print('Employee ID: ${widget.employeeId}');
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _updateResponsiveValues() {
    final screenWidth = MediaQuery.of(context).size.width;

    setState(() {
      _isMobile = screenWidth < 600;
      _isTablet = screenWidth >= 600 && screenWidth < 1200;
      _isDesktop = screenWidth >= 1200;

      if (_isMobile) {
        _horizontalPadding = 16.0;
        _verticalPadding = 16.0;
        _cardPadding = 16.0;
        _elementSpacing = 12.0;
        _contentWidth = screenWidth * 0.95;
      } else if (_isTablet) {
        _horizontalPadding = 24.0;
        _verticalPadding = 20.0;
        _cardPadding = 20.0;
        _elementSpacing = 16.0;
        _contentWidth = screenWidth * 0.9;
      } else {
        _horizontalPadding = 32.0;
        _verticalPadding = 24.0;
        _cardPadding = 24.0;
        _elementSpacing = 20.0;
        _contentWidth = screenWidth * 0.85;
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateResponsiveValues();
  }

  Future<void> _createBulkSchedule() async {
    if (_bulkStartDate == null) {
      _showError('Please select a month and year first');
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final bool? confirm = await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.groups_rounded, color: accentGold, size: 28),
              const SizedBox(width: 12),
              Text(
                'Confirm Bulk Schedule Creation',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This will create shift rotation schedules for ALL ACTIVE employees for:',
                style: GoogleFonts.inter(),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      primaryDark.withOpacity(0.05),
                      primaryLight.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primaryDark.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_month_rounded, color: primaryDark),
                    const SizedBox(width: 12),
                    Text(
                      '📅 ${_getMonthName(_bulkStartDate!.month)} ${_bulkStartDate!.year}',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: warningColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: warningColor.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: warningColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'This will create schedules for ALL ACTIVE employees based on their assigned premises and projects.',
                        style: GoogleFonts.inter(
                          color: warningColor,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Note: This operation may take some time to process. Please be patient.',
                style: GoogleFonts.inter(
                  color: textSecondary,
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Cancel',
                style: GoogleFonts.inter(
                  color: dangerColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryDark,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Proceed',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );

      if (confirm != true) {
        setState(() => isSubmitting = false);
        return;
      }

      final int month = _bulkStartDate!.month;
      final int year = _bulkStartDate!.year;

      if (!context.mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LoadingAnimationWidget.staggeredDotsWave(
                size: 60,
                color: primaryDark,
              ),
              const SizedBox(height: 20),
              Text(
                'Creating bulk schedules...',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'This may take a moment',
                style: GoogleFonts.inter(color: textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),
      );

      final response = await AuthApi.insertRotationForAllEmployees(
        month: month,
        year: year,
      );

      if (context.mounted) Navigator.pop(context);

      if (response['rowsAffected'] != null) {
        int rowsAffected = response['rowsAffected'] is List
            ? response['rowsAffected'][0]
            : response['rowsAffected'];

        if (rowsAffected > 0) {
          _showSuccess('✅ Successfully created schedules for all employees');
          _showBulkScheduleSummary(rowsAffected);
        } else {
          _showInfo(
            'ℹ️ Schedules already exist for ${_getMonthName(month)} $year',
          );
        }
      } else {
        if (response['error'] != null) {
          _showError('❌ Error: ${response['error']}');
        } else {
          _showSuccess('✅ Bulk schedule creation completed successfully');
        }
      }
    } catch (e) {
      print('❌ Error in bulk schedule creation: $e');

      if (context.mounted && Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      _showError('Error creating bulk schedules: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  void _showBulkScheduleSummary(int rowsAffected) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: successColor, size: 28),
            const SizedBox(width: 12),
            Text(
              'Success!',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: successColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.assignment_turned_in_rounded,
                size: 50,
                color: successColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Created $rowsAffected rotation records',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Schedules have been created for all employees for ${_getMonthName(_bulkStartDate!.month)} ${_bulkStartDate!.year}',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 14, color: textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              'Note: Only employees with assigned premises and projects were processed',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: textSecondary,
                fontStyle: FontStyle.italic,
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
                color: primaryDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Snackbar methods
  void _showInfo(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.info_outline_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: GoogleFonts.inter())),
          ],
        ),
        backgroundColor: infoColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: GoogleFonts.inter())),
          ],
        ),
        backgroundColor: dangerColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: GoogleFonts.inter())),
          ],
        ),
        backgroundColor: successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _updateResponsiveValues();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: backgroundColor,
      appBar: _buildModernAppBar(),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [backgroundColor, backgroundColor.withOpacity(0.95)],
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: _horizontalPadding,
                vertical: _verticalPadding,
              ),
              child: Container(
                width: _contentWidth,
                child: AnimationLimiter(
                  child: Column(
                    children: AnimationConfiguration.toStaggeredList(
                      duration: const Duration(milliseconds: 600),
                      childAnimationBuilder: (widget) => SlideAnimation(
                        horizontalOffset: 0,
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: widget,
                          duration: const Duration(milliseconds: 600),
                        ),
                      ),
                      children: [_buildModernBulkScheduleCard()],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Modern AppBar with White Back Button
  // Modern AppBar with White Back Button (Always Visible)
  PreferredSizeWidget _buildModernAppBar() {
    return AppBar(
      toolbarHeight: 80,
      elevation: 0,
      centerTitle: false,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [primaryDark, primaryLight],
          ),
        ),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [accentGold, accentGoldLight]),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: accentGold.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.rotate_left, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 14),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bulk Shift Rotation',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: _isMobile ? 20 : 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              if (!_isMobile)
                Text(
                  'Create shift rotations for all employees at once',
                  style: GoogleFonts.inter(
                    color: Colors.white70,
                    fontSize: 13,
                    letterSpacing: 0.3,
                  ),
                ),
            ],
          ),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/YateemLogo.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(Icons.business, color: accentGold, size: 20),
                    ),
                  ),
                ),
                if (!_isMobile) ...[
                  const SizedBox(width: 8),
                  Text(
                    'Yateem Group',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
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

  // Modern Bulk Schedule Card
  Widget _buildModernBulkScheduleCard() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.08),
            blurRadius: 30,
            offset: const Offset(0, 12),
            spreadRadius: -5,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(32),
          onTap: () {},
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [surfaceColor, surfaceColor.withOpacity(0.95)],
              ),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: borderColor.withOpacity(0.5)),
            ),
            child: Padding(
              padding: EdgeInsets.all(_cardPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildModernCardHeader(
                    icon: Icons.groups_rounded,
                    title: 'Bulk Schedule Creation',
                    subtitle: 'Create schedules for ALL employees at once',
                    gradientColors: [accentGold, accentGoldLight],
                  ),
                  const SizedBox(height: 24),
                  _buildModernInfoBanner(
                    icon: Icons.info_outline_rounded,
                    text: 'Select month and year for bulk schedule creation',
                    color: primaryDark,
                  ),
                  const SizedBox(height: 20),
                  _buildModernMonthYearPicker(),
                  const SizedBox(height: 24),
                  _buildModernBulkButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Modern Card Header
  Widget _buildModernCardHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> gradientColors,
    Color? textColor,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: gradientColors.first.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 28),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  color: textColor ?? textPrimary,
                  fontSize: _isMobile ? 18 : 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  color: (textColor ?? textSecondary).withOpacity(0.8),
                  fontSize: _isMobile ? 12 : 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Modern Info Banner
  Widget _buildModernInfoBanner({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Modern Month Year Picker
  Widget _buildModernMonthYearPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildModernLabel(
          text: 'Select Month & Year',
          icon: Icons.calendar_month_rounded,
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _showBulkMonthYearPickerDialog(context),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryDark, primaryLight],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.calendar_month,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    _bulkStartDate != null
                        ? '${_getMonthName(_bulkStartDate!.month)} ${_bulkStartDate!.year}'
                        : 'Select Month & Year',
                    style: GoogleFonts.inter(
                      color: _bulkStartDate != null
                          ? textPrimary
                          : textSecondary,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_drop_down_rounded,
                  color: accentGold,
                  size: 28,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showBulkMonthYearPickerDialog(BuildContext context) async {
    DateTime selectedDateTime = _bulkStartDate ?? DateTime.now();
    int selectedMonth = selectedDateTime.month;
    int selectedYear = selectedDateTime.year;

    final List<String> months = [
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

    final int currentYear = DateTime.now().year;
    final List<int> years = List.generate(
      11,
      (index) => currentYear - 5 + index,
    );

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                'Select Month & Year',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: primaryDark,
                ),
              ),
              content: Container(
                width: _isMobile ? 280 : 320,
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: borderColor),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButton<int>(
                        value: selectedYear,
                        isExpanded: true,
                        underline: const SizedBox(),
                        style: GoogleFonts.inter(
                          color: textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        dropdownColor: Colors.white,
                        icon: Icon(Icons.arrow_drop_down, color: accentGold),
                        items: years.map((year) {
                          return DropdownMenuItem<int>(
                            value: year,
                            child: Text(
                              year.toString(),
                              style: GoogleFonts.inter(
                                color: textPrimary,
                                fontSize: 16,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (year) {
                          setState(() {
                            selectedYear = year!;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    GridView.builder(
                      shrinkWrap: true,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: _isMobile ? 3 : 4,
                        childAspectRatio: 1.5,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: months.length,
                      itemBuilder: (context, index) {
                        final int monthNumber = index + 1;
                        final bool isSelected = selectedMonth == monthNumber;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedMonth = monthNumber;
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected ? primaryDark : Colors.white,
                              border: Border.all(
                                color: isSelected ? primaryDark : borderColor,
                                width: isSelected ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: primaryDark.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Center(
                              child: Text(
                                months[index].substring(0, 3),
                                style: GoogleFonts.inter(
                                  color: isSelected
                                      ? Colors.white
                                      : textPrimary,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  fontSize: _isMobile ? 12 : 14,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.inter(color: dangerColor),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    // Use setState from the main widget to update the bulk start date
                    this.setState(() {
                      _bulkStartDate = DateTime(selectedYear, selectedMonth, 1);
                      _bulkEndDate = DateTime(
                        selectedYear,
                        selectedMonth + 1,
                        0,
                      );
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryDark,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Select',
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

  // Modern Label
  Widget _buildModernLabel({required String text, required IconData icon}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: primaryDark.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primaryDark, size: 16),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: _isMobile ? 14 : 15,
            color: textPrimary,
          ),
        ),
      ],
    );
  }

  // Modern Bulk Button
  Widget _buildModernBulkButton() {
    // Button is enabled only when a month/year is selected AND not submitting
    final isEnabled = _bulkStartDate != null && !isSubmitting;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isEnabled
              ? [accentGold, accentGoldLight]
              : [Colors.grey.shade400, Colors.grey.shade500],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: isEnabled
            ? [
                BoxShadow(
                  color: accentGold.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ]
            : [],
      ),
      child: ElevatedButton(
        onPressed: isEnabled ? _createBulkSchedule : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: _isMobile ? 16 : 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSubmitting)
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            else ...[
              const Icon(Icons.groups_rounded, size: 22),
              const SizedBox(width: 12),
              Text(
                'Create Schedule for ALL Employees',
                style: GoogleFonts.poppins(
                  fontSize: _isMobile ? 14 : 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}
