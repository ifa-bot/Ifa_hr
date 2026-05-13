// employee_reports_page.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:yateem_app/services/emp_report_service.dart';

class EmployeeReportsPage extends StatefulWidget {
  final String empId;
  final String empName;
  final String empCode;
  final List<Map<String, dynamic>>? cachedAttendanceData;

  const EmployeeReportsPage({
    super.key,
    required this.empId,
    required this.empName,
    required this.empCode,
    this.cachedAttendanceData,
  });

  @override
  State<EmployeeReportsPage> createState() => _EmployeeReportsPageState();
}

class _EmployeeReportsPageState extends State<EmployeeReportsPage>
    with SingleTickerProviderStateMixin {
  final Color primaryDark = const Color(0xFF1E2A5A);
  final Color primaryLight = const Color(0xFF3A4A7A);
  final Color accentGold = const Color(0xFFD4AF37);
  final Color accentGoldLight = const Color(0xFFE5C87C);
  final Color backgroundColor = const Color(0xFFF8F9FC);
  final Color cardColor = Colors.white;
  final Color successColor = const Color(0xFF27AE60);
  final Color warningColor = const Color(0xFFF39C12);
  final Color dangerColor = const Color(0xFFE74C3C);
  final Color infoColor = const Color(0xFF3498DB);
  final Color purpleColor = const Color(0xFF9B59B6);
  final Color orangeColor = const Color(0xFFFF9800);

  bool _isLoading = false;
  String? _errorMessage;
  EmployeeCompleteReport? _report;

  int _selectedYear = DateTime.now().year;
  int? _selectedMonth;
  int _activeTabIndex = 0;
  late TabController _tabController;
  List<Map<String, dynamic>>? _allAttendanceData;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() => _activeTabIndex = _tabController.index);
      }
    });

    if (widget.cachedAttendanceData != null &&
        widget.cachedAttendanceData!.isNotEmpty) {
      _allAttendanceData = widget.cachedAttendanceData;
      _setDefaultDateFromData();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => _loadReport());
  }

  void _setDefaultDateFromData() {
    if (_allAttendanceData != null && _allAttendanceData!.isNotEmpty) {
      final firstDateStr = _allAttendanceData!.first['AttendanceDate']
          ?.toString();
      if (firstDateStr != null && firstDateStr.isNotEmpty) {
        try {
          final firstDate = DateTime.parse(firstDateStr);
          _selectedYear = firstDate.year;
          _selectedMonth = firstDate.month;
        } catch (e) {}
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadReport() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      if (_allAttendanceData == null || _allAttendanceData!.isEmpty) {
        setState(() {
          _errorMessage =
              'No attendance data available. Please load data from the main page first.';
          _isLoading = false;
        });
        return;
      }

      List<Map<String, dynamic>> filteredData = _allAttendanceData!;

      if (_selectedMonth != null) {
        filteredData = _allAttendanceData!.where((record) {
          final date = record['AttendanceDate']?.toString() ?? '';
          if (date.isEmpty) return false;
          try {
            final dateTime = DateTime.parse(date);
            return dateTime.year == _selectedYear &&
                dateTime.month == _selectedMonth;
          } catch (e) {
            return false;
          }
        }).toList();
      } else {
        filteredData = _allAttendanceData!.where((record) {
          final date = record['AttendanceDate']?.toString() ?? '';
          if (date.isEmpty) return false;
          try {
            final dateTime = DateTime.parse(date);
            return dateTime.year == _selectedYear;
          } catch (e) {
            return false;
          }
        }).toList();
      }

      if (filteredData.isEmpty) {
        setState(() {
          _errorMessage =
              'No attendance data for ${_selectedMonth != null ? DateFormat('MMMM yyyy').format(DateTime(_selectedYear, _selectedMonth!)) : _selectedYear.toString()}';
          _isLoading = false;
        });
        return;
      }

      final report = await EmployeeReportService.getEmployeeCompleteReport(
        empId: widget.empId,
        empCode: widget.empCode,
        empName: widget.empName,
        year: _selectedYear,
        month: _selectedMonth,
      );

      if (mounted) setState(() => _report = report);
    } catch (e) {
      if (mounted) setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Employee Reports',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 20,
            ),
          ),
          Text(
            '${widget.empName} (${widget.empCode})',
            style: GoogleFonts.inter(fontSize: 12, color: Colors.white70),
          ),
        ],
      ),
      backgroundColor: primaryDark,
      foregroundColor: Colors.white,
      elevation: 0,
      actions: [
        if (_allAttendanceData != null && _allAttendanceData!.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _selectedYear,
                dropdownColor:
                    primaryDark, // Add this - sets dropdown background color
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ), // Add this - sets selected item text color
                items: _getAvailableYears()
                    .map(
                      (year) => DropdownMenuItem<int>(
                        value: year,
                        child: Text(
                          year.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                          ), // Text color for items
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (year) {
                  if (year != null && year != _selectedYear) {
                    setState(() {
                      _selectedYear = year;
                      _selectedMonth = null;
                    });
                    _loadReport();
                  }
                },
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              ),
            ),
          ),
        if (_allAttendanceData != null && _allAttendanceData!.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int?>(
                value: _selectedMonth,
                dropdownColor:
                    primaryDark, // Add this - sets dropdown background color
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ), // Add this - sets selected item text color
                hint: const Text(
                  'Yearly',
                  style: TextStyle(color: Colors.white70),
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text(
                      'Yearly',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  ..._getAvailableMonths().map(
                    (month) => DropdownMenuItem<int?>(
                      value: month,
                      child: Text(
                        DateFormat('MMMM').format(DateTime(2000, month)),
                        style: const TextStyle(
                          color: Colors.white,
                        ), // Text color for items
                      ),
                    ),
                  ),
                ],
                onChanged: (month) {
                  if (month != _selectedMonth) {
                    setState(() => _selectedMonth = month);
                    _loadReport();
                  }
                },
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              ),
            ),
          ),
        Container(
          margin: const EdgeInsets.only(right: 16),
          child: IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReport,
            tooltip: 'Refresh',
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  List<int> _getAvailableYears() {
    if (_allAttendanceData == null) return [DateTime.now().year];
    final years = _allAttendanceData!
        .map((r) {
          final date = r['AttendanceDate']?.toString();
          if (date != null && date.isNotEmpty) {
            try {
              return DateTime.parse(date).year;
            } catch (e) {
              return null;
            }
          }
          return null;
        })
        .whereType<int>()
        .toSet()
        .toList();
    years.sort();
    return years.reversed.toList();
  }

  List<int> _getAvailableMonths() {
    if (_allAttendanceData == null) return [];
    final months = _allAttendanceData!
        .map((r) {
          final date = r['AttendanceDate']?.toString();
          if (date != null && date.isNotEmpty) {
            try {
              final dateTime = DateTime.parse(date);
              if (dateTime.year == _selectedYear) return dateTime.month;
            } catch (e) {
              return null;
            }
          }
          return null;
        })
        .whereType<int>()
        .toSet()
        .toList();
    months.sort();
    return months;
  }

  Widget _buildBody() {
    if (_isLoading) return _buildLoadingState();
    if (_errorMessage != null) return _buildErrorState();
    if (_report == null) return _buildEmptyState();

    return Column(
      children: [
        _buildPeriodSummary(),
        _buildTabBar(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _buildActiveTab(),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LoadingAnimationWidget.staggeredDotsWave(
            size: 60,
            color: primaryDark,
          ),
          const SizedBox(height: 24),
          Text(
            'Loading report data...',
            style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red.shade300,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Unable to Load Data',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: primaryDark,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Text(
                _errorMessage!,
                style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Go Back'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryDark,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.bar_chart, size: 64, color: Colors.grey.shade400),
          ),
          const SizedBox(height: 24),
          Text(
            'No Data Available',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: primaryDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Select a different year or month to view data',
            style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSummary() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryDark, primaryLight],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.calendar_today, size: 20, color: accentGold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reporting Period',
                  style: GoogleFonts.inter(fontSize: 11, color: Colors.white70),
                ),
                Text(
                  _selectedMonth != null
                      ? DateFormat(
                          'MMMM yyyy',
                        ).format(DateTime(_selectedYear, _selectedMonth!))
                      : 'Year $_selectedYear',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: successColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: successColor.withOpacity(0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.calendar_month, size: 14, color: successColor),
                const SizedBox(width: 6),
                Text(
                  '${_report!.attendanceSummary.totalDays} days',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: successColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: accentGold.withOpacity(0.15),
        ),
        indicatorColor: accentGold,
        labelColor: accentGold,
        unselectedLabelColor: Colors.grey.shade600,
        labelStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
        tabs: const [
          Tab(text: 'Overview'),
          Tab(text: 'Attendance'),
          Tab(text: 'Wages'),
          Tab(text: 'Jobs'),
          Tab(text: 'YTD'),
        ],
      ),
    );
  }

  Widget _buildActiveTab() {
    if (_report == null) return const SizedBox.shrink();
    switch (_activeTabIndex) {
      case 1:
        return _buildAttendanceTab();
      case 2:
        return _buildWagesTab();
      case 3:
        return _buildJobsTab();
      case 4:
        return _buildYTDTab();
      default:
        return _buildOverviewTab();
    }
  }

  Widget _buildOverviewTab() {
    final attendance = _report!.attendanceSummary;
    final wage = _report!.wageSummary;

    return Column(
      children: [
        Row(
          children: [
            _buildKPICard(
              title: 'Work Days',
              value: '${attendance.effectiveWorkDays}',
              change: 'of ${attendance.totalDays} days',
              icon: Icons.calendar_today,
              color: infoColor,
            ),
            const SizedBox(width: 12),
            _buildKPICard(
              title: 'Work Hours',
              value: attendance.totalWorkHours.toStringAsFixed(1),
              change: 'Total worked',
              icon: Icons.access_time,
              color: successColor,
            ),
            const SizedBox(width: 12),
            _buildKPICard(
              title: 'Allocated',
              value: wage.totalAllocatedHours.toStringAsFixed(1),
              change: 'Hours allocated',
              icon: Icons.assignment_turned_in,
              color: warningColor,
            ),
            const SizedBox(width: 12),
            _buildKPICard(
              title: 'Utilization',
              value: attendance.totalWorkHours > 0
                  ? '${(wage.totalAllocatedHours / attendance.totalWorkHours * 100).toStringAsFixed(1)}%'
                  : '0%',
              change: 'Match rate',
              icon: Icons.trending_up,
              color: accentGold,
            ),
          ],
        ),
        const SizedBox(height: 20),

        _buildGlassCard(
          title: '📊 Attendance Distribution',
          icon: Icons.pie_chart,
          children: [
            SizedBox(height: 280, child: _buildAttendancePieChart(attendance)),
          ],
        ),
        const SizedBox(height: 16),

        _buildGlassCard(
          title: '💰 Wage Allocation',
          icon: Icons.bar_chart,
          children: [
            SizedBox(height: 400, child: _buildEnhancedWageBarChart(wage)),
          ],
        ),
        const SizedBox(height: 16),

        _buildGlassCard(
          title: '📊 Leave & Absence Summary',
          icon: Icons.beach_access,
          children: [
            _buildLeaveAbsenceHorizontal(
              attendance,
            ), // or _buildLeaveAbsenceHorizontal(attendance)
          ],
        ),
      ],
    );
  }

  Widget _buildAttendanceTab() {
    final attendance = _report!.attendanceSummary;

    return Column(
      children: [
        _buildGlassCard(
          title: '📈 Attendance Overview',
          icon: Icons.pie_chart,
          children: [
            SizedBox(
              height: 320,
              child: Column(
                children: [
                  Expanded(
                    flex: 3,
                    child: _buildAttendancePieChart(attendance),
                  ),
                  const SizedBox(height: 16),
                  Expanded(flex: 1, child: _buildAttendanceLegend()),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Option 1: Enhanced Table Row Version
        _buildGlassCard(
          title: '📋 Detailed Breakdown',
          icon: Icons.table_chart,
          children: [_buildDetailedBreakdownTable(attendance)],
        ),

        // OR Option 2: Modern Stat Cards Version
        // _buildGlassCard(
        //   title: '📊 Statistics Overview',
        //   icon: Icons.bar_chart,
        //   children: [
        //     _buildModernStatCards(attendance),
        //   ],
        // ),

        // OR Option 3: Horizontal Scrollable Cards Version
        // _buildGlassCard(
        //   title: '📊 Quick Stats',
        //   icon: Icons.speed,
        //   children: [
        //     _buildHorizontalStatCards(attendance),
        //   ],
        // ),
      ],
    );
  }

  Widget _buildWagesTab() {
    final wage = _report!.wageSummary;

    return Column(
      children: [
        _buildGlassCard(
          title: '📊 Wage Distribution Chart',
          icon: Icons.bar_chart,
          children: [
            SizedBox(height: 450, child: _buildEnhancedWageBarChart(wage)),
          ],
        ),
        const SizedBox(height: 16),
        _buildGlassCard(
          title: '💵 Wage Details',
          icon: Icons.attach_money,
          children: [
            _buildEnhancedLargeWageRow(
              'NOR (Normal Time)',
              wage.totalNOR,
              infoColor,
              Icons.access_time,
            ),
            const Divider(height: 20),
            _buildEnhancedLargeWageRow(
              'NOTT (Normal Overtime)',
              wage.totalNOTT,
              warningColor,
              Icons.timer,
            ),
            const Divider(height: 20),
            _buildEnhancedLargeWageRow(
              'HOTT (Holiday Overtime)',
              wage.totalHOTT,
              dangerColor,
              Icons.celebration,
            ),
            const Divider(height: 20),
            _buildEnhancedLargeWageRow(
              'SOTT (Special Overtime)',
              wage.totalSOTT,
              purpleColor,
              Icons.stars,
            ),
            const Divider(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [successColor, successColor.withOpacity(0.7)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.assignment_turned_in,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Allocated Hours',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.white70,
                            ),
                          ),
                          Text(
                            'All wage types combined',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: Colors.white54,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    wage.totalAllocatedHours.toStringAsFixed(1),
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // CORRECTED: Using 'barRods' instead of 'bars'
  Widget _buildEnhancedWageBarChart(WageSummary wage) {
    final maxValue = [
      wage.totalNOR,
      wage.totalNOTT,
      wage.totalHOTT,
      wage.totalSOTT,
    ].reduce((a, b) => a > b ? a : b);

    final chartMaxY = maxValue * 1.2;

    final barGroups = [
      BarChartGroupData(
        x: 0,
        barRods: [
          BarChartRodData(
            toY: wage.totalNOR,
            color: infoColor,
            width: 50,
            borderRadius: BorderRadius.circular(8),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: chartMaxY,
              color: infoColor.withOpacity(0.1),
            ),
          ),
        ],
      ),
      BarChartGroupData(
        x: 1,
        barRods: [
          BarChartRodData(
            toY: wage.totalNOTT,
            color: warningColor,
            width: 50,
            borderRadius: BorderRadius.circular(8),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: chartMaxY,
              color: warningColor.withOpacity(0.1),
            ),
          ),
        ],
      ),
      BarChartGroupData(
        x: 2,
        barRods: [
          BarChartRodData(
            toY: wage.totalHOTT,
            color: dangerColor,
            width: 50,
            borderRadius: BorderRadius.circular(8),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: chartMaxY,
              color: dangerColor.withOpacity(0.1),
            ),
          ),
        ],
      ),
      BarChartGroupData(
        x: 3,
        barRods: [
          BarChartRodData(
            toY: wage.totalSOTT,
            color: purpleColor,
            width: 50,
            borderRadius: BorderRadius.circular(8),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: chartMaxY,
              color: purpleColor.withOpacity(0.1),
            ),
          ),
        ],
      ),
    ];

    return BarChart(
      BarChartData(
        barGroups: barGroups,
        alignment: BarChartAlignment.center,
        maxY: chartMaxY,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final labels = ['NOR', 'NOTT', 'HOTT', 'SOTT'];
              final colors = [
                infoColor,
                warningColor,
                dangerColor,
                purpleColor,
              ];
              return BarTooltipItem(
                '${labels[groupIndex]}\n',
                GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: colors[groupIndex],
                ),
                children: [
                  TextSpan(
                    text: '${rod.toY.toStringAsFixed(1)} hours',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 50,
              getTitlesWidget: (value, meta) {
                const labels = ['NOR', 'NOTT', 'HOTT', 'SOTT'];
                final colors = [
                  infoColor,
                  warningColor,
                  dangerColor,
                  purpleColor,
                ];
                final descriptions = [
                  'Normal Time',
                  'Normal OT',
                  'Holiday OT',
                  'Special OT',
                ];
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    children: [
                      Text(
                        labels[value.toInt()],
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: colors[value.toInt()],
                        ),
                      ),
                      Text(
                        descriptions[value.toInt()],
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 50,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                );
              },
              interval: chartMaxY > 100 ? 20 : (chartMaxY > 50 ? 10 : 5),
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.grey.shade200, width: 1),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: chartMaxY > 100 ? 20 : (chartMaxY > 50 ? 10 : 5),
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Colors.grey.shade200,
              strokeWidth: 1,
              dashArray: [5, 5],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEnhancedLargeWageRow(
    String label,
    double value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                  Text(
                    'Hours logged',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${value.toStringAsFixed(1)} hrs',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobsTab() {
    final jobs = _report!.jobWiseSummaries;

    if (jobs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.work_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No job data available',
              style: GoogleFonts.inter(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    final topJobs = jobs.take(5).toList();

    return Column(
      children: [
        if (topJobs.isNotEmpty)
          _buildGlassCard(
            title: '📊 Top Jobs by Hours',
            icon: Icons.bar_chart,
            children: [
              SizedBox(height: 300, child: _buildJobHoursBarChart(topJobs)),
            ],
          ),
        const SizedBox(height: 16),
        _buildGlassCard(
          title: '🏗️ Job-wise Breakdown',
          icon: Icons.work,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DataTable(
                  columnSpacing: 16,
                  headingRowColor: MaterialStateProperty.all(
                    primaryDark.withOpacity(0.05),
                  ),
                  headingTextStyle: GoogleFonts.inter(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: primaryDark,
                  ),
                  dataTextStyle: GoogleFonts.inter(fontSize: 11),
                  columns: const [
                    DataColumn(label: Text('Project')),
                    DataColumn(label: Text('SO No')),
                    DataColumn(label: Text('Days')),
                    DataColumn(label: Text('Work Hrs')),
                    DataColumn(label: Text('Alloc Hrs')),
                    DataColumn(label: Text('Util%')),
                  ],
                  rows: jobs
                      .map(
                        (job) => DataRow(
                          cells: [
                            DataCell(
                              Text(
                                job.projectId,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            DataCell(Text(job.sono.isEmpty ? '-' : job.sono)),
                            DataCell(
                              Text(
                                '${job.daysWorked}',
                                textAlign: TextAlign.right,
                              ),
                            ),
                            DataCell(
                              Text(
                                job.totalWorkHours.toStringAsFixed(1),
                                textAlign: TextAlign.right,
                              ),
                            ),
                            DataCell(
                              Text(
                                job.totalAllocatedHours.toStringAsFixed(1),
                                textAlign: TextAlign.right,
                              ),
                            ),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: job.utilizationRate >= 80
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${job.utilizationRate.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    color: job.utilizationRate >= 80
                                        ? Colors.green
                                        : Colors.orange,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildYTDTab() {
    final ytd = _report!.ytdSummary;

    return Column(
      children: [
        _buildGlassCard(
          title: '📅 Year-to-Date Summary',
          icon: Icons.date_range,
          children: [
            _buildLargeMetric(
              'Total Work Days',
              '${ytd.totalWorkDays.toStringAsFixed(0)}',
              'days',
              infoColor,
            ),
            const SizedBox(height: 16),
            _buildLargeMetric(
              'Total Work Hours',
              ytd.totalWorkHours.toStringAsFixed(1),
              'hours',
              infoColor,
            ),
            const SizedBox(height: 16),
            _buildLargeMetric(
              'Total Allocated Hours',
              ytd.totalAllocatedHours.toStringAsFixed(1),
              'hours',
              successColor,
            ),
            const Divider(height: 32),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'Leave Days',
                    '${ytd.totalLeaveDays.toStringAsFixed(0)}',
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    'Absent Days',
                    '${ytd.totalAbsentDays.toStringAsFixed(0)}',
                    Colors.red,
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            _buildWageRow('NOR (Yearly)', ytd.totalNOR, infoColor),
            _buildWageRow('NOTT (Yearly)', ytd.totalNOTT, warningColor),
            _buildWageRow('HOTT (Yearly)', ytd.totalHOTT, dangerColor),
            _buildWageRow('SOTT (Yearly)', ytd.totalSOTT, purpleColor),
            const Divider(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [orangeColor.withValues(alpha: 0.2), orangeColor],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Utilization Rate',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: primaryDark,
                    ),
                  ),
                  Text(
                    '${ytd.utilizationRate.toStringAsFixed(1)}%',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Chart Widgets
  Widget _buildAttendancePieChart(AttendanceSummary attendance) {
    final data = [
      PieChartSectionData(
        color: Colors.green,
        value: attendance.presentDays.toDouble(),
        title: attendance.totalDays > 0
            ? '${((attendance.presentDays / attendance.totalDays) * 100).toStringAsFixed(1)}%'
            : '0%',
        radius: 80,
        titleStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: Colors.red,
        value: attendance.absentDays.toDouble(),
        title: attendance.absentDays > 0 && attendance.totalDays > 0
            ? '${((attendance.absentDays / attendance.totalDays) * 100).toStringAsFixed(1)}%'
            : '',
        radius: 80,
        titleStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: Colors.orange,
        value: attendance.totalLeaveDays.toDouble(),
        title: attendance.totalLeaveDays > 0 && attendance.totalDays > 0
            ? '${((attendance.totalLeaveDays / attendance.totalDays) * 100).toStringAsFixed(1)}%'
            : '',
        radius: 80,
        titleStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: Colors.blue,
        value: attendance.holidayDays.toDouble(),
        title: attendance.holidayDays > 0 && attendance.totalDays > 0
            ? '${((attendance.holidayDays / attendance.totalDays) * 100).toStringAsFixed(1)}%'
            : '',
        radius: 80,
        titleStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ];

    return PieChart(
      PieChartData(
        sections: data,
        centerSpaceRadius: 40,
        sectionsSpace: 2,
        startDegreeOffset: -90,
        pieTouchData: PieTouchData(enabled: false),
      ),
    );
  }

  Widget _buildAttendanceLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem('Present', Colors.green),
        const SizedBox(width: 16),
        _buildLegendItem('Absent', Colors.red),
        const SizedBox(width: 16),
        _buildLegendItem('Leave', Colors.orange),
        const SizedBox(width: 16),
        _buildLegendItem('Holiday', Colors.blue),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildJobHoursBarChart(List<JobWiseSummary> jobs) {
    final barGroups = jobs.asMap().entries.map((entry) {
      return BarChartGroupData(
        x: entry.key,
        barRods: [
          BarChartRodData(
            toY: entry.value.totalWorkHours,
            color: infoColor,
            width: 40,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    }).toList();

    final maxY =
        jobs.map((j) => j.totalWorkHours).reduce((a, b) => a > b ? a : b) + 10;

    return BarChart(
      BarChartData(
        barGroups: barGroups,
        maxY: maxY,
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final job = jobs[value.toInt()];
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Transform.rotate(
                    angle: -0.5,
                    child: Text(
                      job.projectId.length > 10
                          ? '${job.projectId.substring(0, 8)}...'
                          : job.projectId,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) => Text(
                '${value.toInt()}',
                style: GoogleFonts.inter(fontSize: 10),
              ),
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(show: true, drawVerticalLine: false),
      ),
    );
  }

  // Helper Widgets
  Widget _buildKPICard({
    required String title,
    required String value,
    required String change,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, color.withOpacity(0.05)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[600]),
            ),
            Text(
              change,
              style: GoogleFonts.inter(fontSize: 9, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
            ),
            child: Row(
              children: [
                Icon(icon, size: 22, color: accentGold),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: primaryDark,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String label, int value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700]),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              value.toString(),
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWageRow(String label, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700]),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${value.toStringAsFixed(1)} hrs',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLargeMetric(
    String label,
    String value,
    String unit,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: primaryDark.withOpacity(0.05),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Metric',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: primaryDark,
              ),
            ),
          ),
          SizedBox(
            width: 80,
            child: Text(
              'Count',
              textAlign: TextAlign.right,
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: primaryDark,
              ),
            ),
          ),
          SizedBox(
            width: 80,
            child: Text(
              'Percentage',
              textAlign: TextAlign.right,
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(String metric, int count, String percentage) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              metric,
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700]),
            ),
          ),
          SizedBox(
            width: 80,
            child: Text(
              count.toString(),
              textAlign: TextAlign.right,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(
            width: 80,
            child: Text(
              percentage,
              textAlign: TextAlign.right,
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveAbsenceHorizontal(AttendanceSummary attendance) {
    final items = [
      {
        'label': 'Present',
        'value': attendance.presentDays,
        'icon': Icons.check_circle,
        'color': successColor,
        'subtitle': 'Days worked',
      },
      {
        'label': 'Absent',
        'value': attendance.absentDays,
        'icon': Icons.cancel,
        'color': dangerColor,
        'subtitle': 'Days missed',
      },
      {
        'label': 'Leave',
        'value': attendance.leaveDays,
        'icon': Icons.beach_access,
        'color': Colors.orange,
        'subtitle': 'Annual leave',
      },
      {
        'label': 'Sick Leave',
        'value': attendance.sickLeaveDays,
        'icon': Icons.sick,
        'color': purpleColor,
        'subtitle': 'Medical leave',
      },
      {
        'label': 'Casual Leave',
        'value': attendance.casualLeaveDays,
        'icon': Icons.celebration,
        'color': Colors.teal,
        'subtitle': 'Personal leave',
      },
      {
        'label': 'Holiday',
        'value': attendance.holidayDays,
        'icon': Icons.celebration,
        'color': Colors.blue,
        'subtitle': 'Public holiday',
      },
      {
        'label': 'Week Off',
        'value': attendance.weekOffDays,
        'icon': Icons.weekend,
        'color': Colors.grey,
        'subtitle': 'Rest days',
      },
    ];

    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          final value = item['value'] as int;

          return Container(
            width: 150, // Fixed width instead of MediaQuery
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  (item['color'] as Color).withOpacity(0.1),
                  (item['color'] as Color).withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: (item['color'] as Color).withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -20,
                  right: -20,
                  child: Icon(
                    item['icon'] as IconData,
                    size: 60,
                    color: (item['color'] as Color).withOpacity(0.1),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: (item['color'] as Color).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              item['icon'] as IconData,
                              size: 18,
                              color: item['color'] as Color,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item['label'] as String,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        value.toString(),
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: item['color'] as Color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['subtitle'] as String,
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Add this method to your _EmployeeReportsPageState class

  Widget _buildDetailedBreakdownTable(AttendanceSummary attendance) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            _buildTableHeader(),
            _buildEnhancedTableRow(
              'Total Days',
              attendance.totalDays,
              '100%',
              Icons.calendar_today,
              Colors.blue,
              isTotal: true,
            ),
            _buildEnhancedTableRow(
              'Present',
              attendance.presentDays,
              attendance.totalDays > 0
                  ? '${(attendance.presentDays / attendance.totalDays * 100).toStringAsFixed(1)}%'
                  : '0%',
              Icons.check_circle,
              successColor,
            ),
            _buildEnhancedTableRow(
              'Absent',
              attendance.absentDays,
              attendance.totalDays > 0
                  ? '${(attendance.absentDays / attendance.totalDays * 100).toStringAsFixed(1)}%'
                  : '0%',
              Icons.cancel,
              dangerColor,
            ),
            _buildEnhancedTableRow(
              'Leave',
              attendance.totalLeaveDays,
              attendance.totalDays > 0
                  ? '${(attendance.totalLeaveDays / attendance.totalDays * 100).toStringAsFixed(1)}%'
                  : '0%',
              Icons.beach_access,
              Colors.orange,
            ),
            _buildEnhancedTableRow(
              'Holiday',
              attendance.holidayDays,
              attendance.totalDays > 0
                  ? '${(attendance.holidayDays / attendance.totalDays * 100).toStringAsFixed(1)}%'
                  : '0%',
              Icons.celebration,
              Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedTableRow(
    String label,
    int value,
    String percentage,
    IconData icon,
    Color color, {
    bool isTotal = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isTotal ? primaryDark.withOpacity(0.03) : Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade100, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
                    color: isTotal ? primaryDark : Colors.grey[800],
                  ),
                ),
                if (isTotal)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: primaryDark.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Total',
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: primaryDark,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            width: 80,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!isTotal)
                  Container(
                    width: 4,
                    height: 4,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                Text(
                  value.toString(),
                  style: GoogleFonts.inter(
                    fontSize: isTotal ? 18 : 16,
                    fontWeight: isTotal ? FontWeight.w800 : FontWeight.w700,
                    color: isTotal ? primaryDark : color,
                  ),
                  textAlign: TextAlign.right,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  percentage,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isTotal ? primaryDark : Colors.grey[700],
                  ),
                  textAlign: TextAlign.right,
                ),
                if (!isTotal && percentage != '0%' && percentage != '0.0%')
                  const SizedBox(height: 4),
                if (!isTotal && percentage != '0%' && percentage != '0.0%')
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value:
                          double.tryParse(percentage.replaceAll('%', ''))! /
                          100,
                      backgroundColor: color.withOpacity(0.1),
                      color: color,
                      minHeight: 3,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
