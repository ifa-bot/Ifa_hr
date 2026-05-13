// rate_management_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:yateem_app/api/auth_api.dart';

class RateManagementScreen extends StatefulWidget {
  final String empcd;
  final String empName;

  const RateManagementScreen({
    super.key,
    required this.empcd,
    required this.empName,
  });

  @override
  State<RateManagementScreen> createState() => _RateManagementScreenState();
}

class _RateManagementScreenState extends State<RateManagementScreen> {
  final TextEditingController _rateController = TextEditingController();
  final TextEditingController _empcdController = TextEditingController();

  bool _isLoading = false;
  bool _isFetching = false;
  double? _currentRate;
  List<double> _rateHistory = [];
  String? _errorMessage;
  String? _successMessage;

  final Color warningColor = const Color(0xFFF39C12);
  final Color primaryDark = const Color(0xFF1E2A5A);
  final Color accentGold = const Color(0xFFD4AF37);
  final Color successColor = const Color(0xFF27AE60);
  final Color dangerColor = const Color(0xFFE74C3C);
  final Color textPrimary = const Color(0xFF2C3E50);
  final Color textSecondary = const Color(0xFF7F8C8D);
  final Color backgroundColor = const Color(0xFFF8F9FC);
  final Color borderColor = const Color(0xFFE9ECF5);

  @override
  void initState() {
    super.initState();
    _empcdController.text = widget.empcd;
    _fetchCurrentRate();
  }

  @override
  void dispose() {
    _rateController.dispose();
    _empcdController.dispose();
    super.dispose();
  }

  Future<void> _fetchCurrentRate() async {
    setState(() {
      _isFetching = true;
      _errorMessage = null;
    });

    try {
      final response = await AuthApi.getEmployeeRate(empcd: widget.empcd);

      print('API Response: $response'); // For debugging

      // Handle the response structure from your API
      double? latestRate;
      List<double> history = [];

      // Check if response has recordsets array
      if (response['recordsets'] != null && response['recordsets'] is List) {
        final recordsets = response['recordsets'] as List;
        if (recordsets.isNotEmpty && recordsets[0] is List) {
          final rates = recordsets[0] as List;

          // Extract all rates
          for (var rateData in rates) {
            if (rateData['Payrate'] != null) {
              final rateValue = double.tryParse(rateData['Payrate'].toString());
              if (rateValue != null) {
                history.add(rateValue);
              }
            }
          }

          // Get the latest rate (last item in the list)
          if (history.isNotEmpty) {
            latestRate = history.last;
            _rateHistory = history;
          }
        }
      }
      // Alternative response structure
      else if (response['recordset'] != null && response['recordset'] is List) {
        final rates = response['recordset'] as List;
        for (var rateData in rates) {
          if (rateData['Payrate'] != null) {
            final rateValue = double.tryParse(rateData['Payrate'].toString());
            if (rateValue != null) {
              history.add(rateValue);
            }
          }
        }

        if (history.isNotEmpty) {
          latestRate = history.last;
          _rateHistory = history;
        }
      }

      if (latestRate != null) {
        setState(() {
          _currentRate = latestRate;
          _rateController.text = _currentRate!.toString();
        });
      } else {
        setState(() {
          _currentRate = null;
        });
      }
    } catch (e) {
      print('Error fetching rate: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to fetch current rate';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isFetching = false;
        });
      }
    }
  }

  Future<void> _saveRate() async {
    if (_rateController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a rate';
      });
      return;
    }

    final rate = double.tryParse(_rateController.text);
    if (rate == null) {
      setState(() {
        _errorMessage = 'Please enter a valid number';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      // Always insert new rate (creates new record with timestamp)
      final response = await AuthApi.insertEmpRate(
        empcd: widget.empcd,
        rate: rate,
      );

      setState(() {
        _successMessage = response['message'] ?? 'Rate saved successfully';
        _currentRate = rate;
        _rateHistory.add(rate); // Add to history
        _rateController.text = rate.toString();
      });

      // Clear success message after 3 seconds
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _successMessage = null;
          });
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error saving rate. Please try again.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          'Rate Management',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: primaryDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Employee Info Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [primaryDark, primaryDark.withOpacity(0.8)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: primaryDark.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Image.network(
                      height: 32,
                      width: 32,
                      color: accentGold,
                      'https://cdn-icons-png.flaticon.com/512/15153/15153688.png',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Employee Rate Management',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage hourly/daily rate for ${widget.empName}',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Current Rate Card
            Container(
              padding: const EdgeInsets.all(20),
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
                        height: 24,
                        decoration: BoxDecoration(
                          color: accentGold,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Current Rate Information',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  if (_isFetching)
                    Center(
                      child: LoadingAnimationWidget.staggeredDotsWave(
                        size: 40,
                        color: primaryDark,
                      ),
                    )
                  else ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: backgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Latest Rate',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _currentRate != null
                                        ? '${_currentRate!.toStringAsFixed(2)} BHD/hr'
                                        : 'No rate set',
                                    style: GoogleFonts.poppins(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: _currentRate != null
                                          ? successColor
                                          : textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _currentRate != null
                                      ? successColor.withOpacity(0.1)
                                      : warningColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _currentRate != null ? 'Active' : 'Not Set',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: _currentRate != null
                                        ? successColor
                                        : warningColor,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Show rate history if available
                          if (_rateHistory.isNotEmpty &&
                              _rateHistory.length > 1) ...[
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(
                                  Icons.history,
                                  size: 16,
                                  color: textSecondary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Rate History',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _rateHistory.reversed.map((rate) {
                                  final isLatest = rate == _currentRate;
                                  return Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isLatest
                                          ? successColor.withOpacity(0.1)
                                          : backgroundColor,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isLatest
                                            ? successColor
                                            : borderColor,
                                      ),
                                    ),
                                    child: Text(
                                      '${rate.toStringAsFixed(2)} BHD',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: isLatest
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                        color: isLatest
                                            ? successColor
                                            : textSecondary,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Update Rate Card
            Container(
              padding: const EdgeInsets.all(20),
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
                        height: 24,
                        decoration: BoxDecoration(
                          color: accentGold,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Update Rate',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Employee Code (Read-only)
                  TextField(
                    controller: _empcdController,
                    readOnly: true,
                    style: GoogleFonts.inter(fontSize: 14, color: textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Employee Code',
                      labelStyle: GoogleFonts.inter(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                      prefixIcon: Icon(
                        Icons.badge,
                        color: primaryDark,
                        size: 20,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      filled: true,
                      fillColor: backgroundColor,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Rate Input
                  TextField(
                    controller: _rateController,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: GoogleFonts.inter(fontSize: 14, color: textPrimary),
                    decoration: InputDecoration(
                      labelText: 'New Rate (BHD)',
                      labelStyle: GoogleFonts.inter(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                      hintText: 'Enter new hourly/daily rate',
                      hintStyle: GoogleFonts.inter(
                        fontSize: 12,
                        color: textSecondary.withOpacity(0.5),
                      ),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Image.network(
                          height: 20,
                          width: 20,
                          color: accentGold,
                          'https://cdn-icons-png.flaticon.com/512/15153/15153688.png',
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: primaryDark, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Helper text
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: accentGold.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: accentGold, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'This will create a new rate record with current timestamp',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Error/Success Messages
                  if (_errorMessage != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: dangerColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: dangerColor.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: dangerColor,
                            size: 18,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: dangerColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  if (_successMessage != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: successColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: successColor.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: successColor,
                            size: 18,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _successMessage!,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: successColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveRate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryDark,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? LoadingAnimationWidget.staggeredDotsWave(
                              size: 24,
                              color: Colors.white,
                            )
                          : Text(
                              'Update Rate',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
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
}
