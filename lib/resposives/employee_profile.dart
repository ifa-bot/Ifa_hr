import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:yateem_app/api/auth_api.dart';

class EmployeeProfilePopup extends StatefulWidget {
  final String empcd;
  final String empId;
  final String empName;

  const EmployeeProfilePopup({
    super.key,
    required this.empcd,
    required this.empId,
    required this.empName,
  });

  @override
  State<EmployeeProfilePopup> createState() => _EmployeeProfilePopupState();
}

class _EmployeeProfilePopupState extends State<EmployeeProfilePopup>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Controllers for editable fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _cprController = TextEditingController();
  final TextEditingController _emergencyContactController =
      TextEditingController();
  final TextEditingController _emergencyPhoneController =
      TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _userGroupCodeController =
      TextEditingController();
  final TextEditingController _geoFenceTypeController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();

  // Dropdown selections
  int? _selectedShiftId;
  int? _selectedDivisionId;
  String? _selectedGender;
  String? _selectedReligion;
  String? _selectedNationality;
  String? _selectedBloodGroup;

  // UI States
  bool _isLoading = true;
  bool _isSaving = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;
  String? _successMessage;

  // Data
  List<Map<String, dynamic>> _shiftList = [];
  List<Map<String, dynamic>> _divisionList = [];
  Map<String, dynamic>? _employeeData;
  Uint8List? _employeeImage;
  double? _currentRate;
  List<double> _rateHistory = [];

  // Color scheme
  final Color primaryDark = const Color(0xFF1E2A5A);
  final Color accentGold = const Color(0xFFD4AF37);
  final Color successColor = const Color(0xFF27AE60);
  final Color dangerColor = const Color(0xFFE74C3C);
  final Color warningColor = const Color(0xFFF39C12);
  final Color textPrimary = const Color(0xFF2C3E50);
  final Color textSecondary = const Color(0xFF7F8C8D);
  final Color backgroundColor = const Color(0xFFF8F9FC);
  final Color borderColor = const Color(0xFFE9ECF5);

  // Options
  final List<Map<String, dynamic>> _genderOptions = [
    {'value': 'Male', 'label': 'Male'},
    {'value': 'Female', 'label': 'Female'},
  ];

  final List<Map<String, dynamic>> _religionOptions = [
    {'value': 'Muslim', 'label': 'Muslim'},
    {'value': 'Christian', 'label': 'Christian'},
    {'value': 'Hindu', 'label': 'Hindu'},
    {'value': 'Buddhist', 'label': 'Buddhist'},
    {'value': 'Other', 'label': 'Other'},
  ];

  final List<String> _bloodGroupOptions = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAllData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _cprController.dispose();
    _emergencyContactController.dispose();
    _emergencyPhoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _userGroupCodeController.dispose();
    _geoFenceTypeController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await Future.wait([
        _fetchEmployeeData(),
        _fetchShifts(),
        _fetchDivisions(),
        _fetchEmployeeImage(),
        _fetchRateData(),
      ]);
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load data: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchEmployeeData() async {
    try {
      final searchResponse = await AuthApi.searchEmployeeNew(
        empcd: widget.empcd,
      );

      String? empno;
      if (searchResponse['recordsets'] != null &&
          searchResponse['recordsets'][0] != null &&
          searchResponse['recordsets'][0].isNotEmpty) {
        empno = searchResponse['recordsets'][0][0]['empno']?.toString();
      }

      if (empno == null) return;

      final response = await AuthApi.getAllEmployees();
      if (response['recordsets'] != null && response['recordsets'][0] != null) {
        final employees = List<Map<String, dynamic>>.from(
          response['recordsets'][0],
        );

        final foundEmployee = employees.firstWhere(
          (emp) => emp['empid']?.toString() == empno,
          orElse: () => {},
        );

        if (foundEmployee.isNotEmpty) {
          _employeeData = foundEmployee;

          _nameController.text =
              _employeeData?['empname']?.toString() ?? widget.empName;
          _emailController.text = _employeeData?['email']?.toString() ?? '';
          _mobileController.text = _employeeData?['mobileno']?.toString() ?? '';
          _cprController.text = _employeeData?['cpr']?.toString() ?? '';
          _emergencyContactController.text =
              _employeeData?['emergencycontactname']?.toString() ?? '';
          _emergencyPhoneController.text =
              _employeeData?['emergencycontactno']?.toString() ?? '';

          _selectedGender = _employeeData?['gender']?.toString();
          _selectedReligion = _employeeData?['religionname']?.toString();
          _selectedBloodGroup = _employeeData?['bloodgroup']?.toString();
          if (_selectedBloodGroup == null || _selectedBloodGroup!.isEmpty) {
            _selectedBloodGroup = null;
          }
          _selectedNationality = _employeeData?['Nation']?.toString();
        }
      }
    } catch (e) {
      print('Error fetching employee data: $e');
    }
  }

  Future<void> _fetchShifts() async {
    try {
      final response = await AuthApi.getShifts();
      if (response['recordsets'] != null && response['recordsets'][0] != null) {
        setState(() {
          _shiftList = List<Map<String, dynamic>>.from(
            response['recordsets'][0],
          );
        });
      }
    } catch (e) {
      print('Error fetching shifts: $e');
    }
  }

  Future<void> _fetchDivisions() async {
    try {
      final response = await AuthApi.getDivisionMaster();
      if (response['recordsets'] != null && response['recordsets'][0] != null) {
        setState(() {
          _divisionList = List<Map<String, dynamic>>.from(
            response['recordsets'][0],
          );
        });
      }
    } catch (e) {
      print('Error fetching divisions: $e');
    }
  }

  Future<void> _fetchEmployeeImage() async {
    try {
      final dio = Dio();
      final response = await dio.get(
        'https://ifayacapi.theworkpc.com/api/reports/searchEmployee/${widget.empcd}',
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        Uint8List? imageBytes;

        if (data['recordsets'] != null &&
            data['recordsets'][0] != null &&
            data['recordsets'][0].isNotEmpty) {
          final record = data['recordsets'][0][0];
          if (record['ImageStream'] != null &&
              record['ImageStream']['data'] != null) {
            final imageData = record['ImageStream']['data'];
            if (imageData is List) {
              imageBytes = Uint8List.fromList(List<int>.from(imageData));
            }
          }
        }

        if (imageBytes != null && imageBytes.isNotEmpty) {
          setState(() {
            _employeeImage = imageBytes;
          });
        }
      }
    } catch (e) {
      print('Error fetching image: $e');
    }
  }

  Future<void> _fetchRateData() async {
    try {
      final response = await AuthApi.getEmployeeRate(empcd: widget.empcd);

      List<double> history = [];

      if (response['recordsets'] != null && response['recordsets'] is List) {
        final recordsets = response['recordsets'] as List;
        if (recordsets.isNotEmpty && recordsets[0] is List) {
          final rates = recordsets[0] as List;
          for (var rateData in rates) {
            if (rateData['Payrate'] != null) {
              final rateValue = double.tryParse(rateData['Payrate'].toString());
              if (rateValue != null) {
                history.add(rateValue);
              }
            }
          }
        }
      }

      if (history.isNotEmpty) {
        setState(() {
          _rateHistory = history;
          _currentRate = history.last;
          _rateController.text = _currentRate!.toString();
        });
      }
    } catch (e) {
      print('Error fetching rate data: $e');
    }
  }

  Future<void> _updateProfile() async {
    if (_nameController.text.isEmpty) {
      _showError('Please enter name');
      return;
    }

    if (_selectedShiftId == null) {
      _showError('Please select a shift');
      return;
    }

    if (_selectedDivisionId == null) {
      _showError('Please select a division');
      return;
    }

    if (_userGroupCodeController.text.isEmpty) {
      _showError('Please enter user group code');
      return;
    }

    if (_geoFenceTypeController.text.isEmpty) {
      _showError('Please enter GeoFence Type');
      return;
    }

    if (_passwordController.text.isNotEmpty) {
      if (_passwordController.text.length < 6) {
        _showError('Password must be at least 6 characters');
        return;
      }
      if (_passwordController.text != _confirmPasswordController.text) {
        _showError('Passwords do not match');
        return;
      }
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      if (_passwordController.text.isNotEmpty) {
        await AuthApi.updateEmployeeProfile(
          empcd: widget.empcd,
          password: _passwordController.text,
          shiftId: _selectedShiftId!,
          userGroupCode: int.parse(_userGroupCodeController.text),
          divisionId: _selectedDivisionId!,
          geoFenceType: int.parse(_geoFenceTypeController.text),
        );
      }

      setState(() {
        _successMessage = 'Profile updated successfully!';
        _passwordController.clear();
        _confirmPasswordController.clear();
      });

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _successMessage = null;
          });
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to update profile. Please try again.';
      });
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  Future<void> _saveRate() async {
    if (_rateController.text.isEmpty) {
      _showError('Please enter a rate');
      return;
    }

    final rate = double.tryParse(_rateController.text);
    if (rate == null) {
      _showError('Please enter a valid number');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      final response = await AuthApi.insertEmpRate(
        empcd: widget.empcd,
        rate: rate,
      );

      setState(() {
        _successMessage = 'Rate updated successfully!';
        _currentRate = rate;
        _rateHistory.add(rate);
      });

      Future.delayed(const Duration(seconds: 2), () {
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
        _isSaving = false;
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: dangerColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: backgroundColor,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Scaffold(
            backgroundColor: backgroundColor,
            appBar: AppBar(
              title: Text(
                'Employee Profile',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              backgroundColor: primaryDark,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              bottom: TabBar(
                controller: _tabController,
                indicatorColor: accentGold,
                labelColor: accentGold,
                unselectedLabelColor: Colors.white70,
                tabs: const [
                  Tab(text: 'Profile Info'),
                  Tab(text: 'Rate Management'),
                ],
              ),
            ),
            body: _isLoading
                ? Center(
                    child: LoadingAnimationWidget.staggeredDotsWave(
                      size: 60,
                      color: primaryDark,
                    ),
                  )
                : TabBarView(
                    controller: _tabController,
                    children: [_buildProfileTab(), _buildRateManagementTab()],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Profile Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [primaryDark, const Color(0xFF3A4A7A)],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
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
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: _employeeImage != null
                        ? Image.memory(_employeeImage!, fit: BoxFit.cover)
                        : Container(
                            color: primaryDark,
                            child: Center(
                              child: Text(
                                _nameController.text.isNotEmpty
                                    ? _nameController.text[0].toUpperCase()
                                    : 'E',
                                style: GoogleFonts.poppins(
                                  color: accentGold,
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _nameController.text,
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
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
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _employeeData?['designationDs']?.toString() ?? 'Employee',
                    style: GoogleFonts.inter(
                      color: accentGold,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: (_employeeData?['EmpStatus'] == 'Active')
                        ? successColor.withOpacity(0.2)
                        : dangerColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _employeeData?['EmpStatus']?.toString() ?? 'Active',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: (_employeeData?['EmpStatus'] == 'Active')
                          ? successColor
                          : dangerColor,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Form Fields
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Success/Error Messages
                if (_successMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: successColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: successColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: successColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _successMessage!,
                            style: GoogleFonts.inter(color: successColor),
                          ),
                        ),
                      ],
                    ),
                  ),

                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: dangerColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: dangerColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: dangerColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: GoogleFonts.inter(color: dangerColor),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Row 1: Personal Information (2 columns)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildGradientSectionContainer(
                        'Personal Information',
                        Icons.person_outline,
                        [
                          _buildEditableTextField(
                            controller: _nameController,
                            label: 'Full Name',
                            icon: Icons.badge,
                          ),
                          const SizedBox(height: 15),
                          _buildReadOnlyField(
                            label: 'Employee ID',
                            value: widget.empId,
                            icon: Icons.numbers,
                          ),
                          const SizedBox(height: 15),
                          _buildReadOnlyField(
                            label: 'Employee Code',
                            value: widget.empcd,
                            icon: Icons.code,
                          ),
                          const SizedBox(height: 15),
                          _buildReadOnlyField(
                            label: 'CPR Number',
                            value: _cprController.text,
                            icon: Icons.credit_card,
                          ),
                          const SizedBox(height: 15),
                          _buildReadOnlyField(
                            label: 'Nationality',
                            value: _selectedNationality ?? 'N/A',
                            icon: Icons.flag,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildGradientSectionContainer(
                        'Personal Information',
                        Icons.person_outline,
                        [
                          _buildDropdownField(
                            label: 'Gender',
                            icon: Icons.transgender,
                            value: _selectedGender,
                            options: _genderOptions,
                            onChanged: (value) {
                              setState(() {
                                _selectedGender = value;
                              });
                            },
                          ),
                          const SizedBox(height: 15),
                          _buildDropdownField(
                            label: 'Blood Group',
                            icon: Icons.water_drop,
                            value: _selectedBloodGroup,
                            options: _bloodGroupOptions
                                .map((bg) => {'value': bg, 'label': bg})
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedBloodGroup = value;
                              });
                            },
                          ),
                          const SizedBox(height: 15),
                          _buildDropdownField(
                            label: 'Religion',
                            icon: Icons.church,
                            value: _selectedReligion,
                            options: _religionOptions,
                            onChanged: (value) {
                              setState(() {
                                _selectedReligion = value;
                              });
                            },
                          ),
                          const SizedBox(height: 15),
                          _buildReadOnlyField(
                            label: 'Age',
                            value: _employeeData?['age']?.toString() ?? 'N/A',
                            icon: Icons.cake,
                          ),
                          const SizedBox(height: 15),
                          _buildReadOnlyField(
                            label: 'Date of Birth',
                            value: _employeeData?['dateofbirth'] != null
                                ? DateTime.parse(
                                    _employeeData!['dateofbirth'],
                                  ).toString().split(' ')[0]
                                : 'N/A',
                            icon: Icons.calendar_today,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Row 2: Contact Information (2 columns)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildGradientSectionContainer(
                        'Contact Information',
                        Icons.contact_phone,
                        [
                          _buildEditableTextField(
                            controller: _emailController,
                            label: 'Email Address',
                            icon: Icons.email,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 15),
                          _buildEditableTextField(
                            controller: _mobileController,
                            label: 'Mobile Number',
                            icon: Icons.phone,
                            keyboardType: TextInputType.phone,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildGradientSectionContainer(
                        'Contact Information',
                        Icons.contact_phone,
                        [
                          _buildEditableTextField(
                            controller: _emergencyContactController,
                            label: 'Emergency Contact',
                            icon: Icons.emergency,
                          ),
                          const SizedBox(height: 15),
                          _buildEditableTextField(
                            controller: _emergencyPhoneController,
                            label: 'Emergency Phone',
                            icon: Icons.phone_in_talk,
                            keyboardType: TextInputType.phone,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Row 3: Work Information (2 columns)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildGradientSectionContainer(
                        'Work Information',
                        Icons.work_outline,
                        [
                          _buildReadOnlyField(
                            label: 'Department',
                            value:
                                _employeeData?['deptds']?.toString() ?? 'N/A',
                            icon: Icons.business_center,
                          ),
                          const SizedBox(height: 15),
                          _buildReadOnlyField(
                            label: 'Designation',
                            value:
                                _employeeData?['designationDs']?.toString() ??
                                'N/A',
                            icon: Icons.work_history,
                          ),
                          const SizedBox(height: 15),
                          _buildReadOnlyField(
                            label: 'Reports To',
                            value:
                                _employeeData?['reporttoname']?.toString() ??
                                'N/A',
                            icon: Icons.people,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildGradientSectionContainer(
                        'Work Information',
                        Icons.work_outline,
                        [
                          _buildReadOnlyField(
                            label: 'Join Date',
                            value: _employeeData?['joindt'] != null
                                ? DateTime.parse(
                                    _employeeData!['joindt'],
                                  ).toString().split(' ')[0]
                                : 'N/A',
                            icon: Icons.calendar_today,
                          ),
                          const SizedBox(height: 15),
                          _buildDropdownField(
                            label: 'Shift',
                            icon: Icons.schedule,
                            value: _selectedShiftId?.toString(),
                            options: _shiftList
                                .map(
                                  (shift) => {
                                    'value': shift['SHIFT_ID'].toString(),
                                    'label': shift['SHIFT_DESC'] ?? 'Unknown',
                                  },
                                )
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedShiftId = value != null
                                    ? int.tryParse(value)
                                    : null;
                              });
                            },
                          ),
                          const SizedBox(height: 15),
                          _buildDropdownField(
                            label: 'Division',
                            icon: Icons.business,
                            value: _selectedDivisionId?.toString(),
                            options: _divisionList
                                .map(
                                  (div) => {
                                    'value': div['DIVISION_ID'].toString(),
                                    'label': div['name'] ?? 'Unknown',
                                  },
                                )
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedDivisionId = value != null
                                    ? int.tryParse(value)
                                    : null;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Row 4: Security Settings (2 columns)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildGradientSectionContainer(
                        'Security Settings',
                        Icons.security,
                        [
                          _buildPasswordField(
                            label: 'New Password',
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            onToggle: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          const SizedBox(height: 15),
                          _buildEditableTextField(
                            controller: _userGroupCodeController,
                            label: 'User Group Code',
                            icon: Icons.group,
                            keyboardType: TextInputType.number,
                            hint: 'Enter user group code',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildGradientSectionContainer(
                        'Security Settings',
                        Icons.security,
                        [
                          _buildPasswordField(
                            label: 'Confirm Password',
                            controller: _confirmPasswordController,
                            obscureText: _obscureConfirmPassword,
                            onToggle: () {
                              setState(() {
                                _obscureConfirmPassword =
                                    !_obscureConfirmPassword;
                              });
                            },
                          ),
                          const SizedBox(height: 15),
                          _buildEditableTextField(
                            controller: _geoFenceTypeController,
                            label: 'GeoFence Type',
                            icon: Icons.location_on,
                            keyboardType: TextInputType.number,
                            hint: 'Enter GeoFence type',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Update Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _updateProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryDark,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? LoadingAnimationWidget.staggeredDotsWave(
                            size: 24,
                            color: Colors.white,
                          )
                        : Text(
                            'Update Profile',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // New method for gradient section containers
  Widget _buildGradientSectionContainer(
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, const Color(0xFFF8F9FC)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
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
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [accentGold, accentGold.withOpacity(0.6)],
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [primaryDark, const Color(0xFF3A4A7A)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accentGold, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildRateManagementTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Current Rate Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [primaryDark, primaryDark.withOpacity(0.8)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Row(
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
                            'Current Rate',
                            style: GoogleFonts.inter(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _currentRate != null
                                ? '${_currentRate!.toStringAsFixed(2)} BHD/hr'
                                : 'No rate set',
                            style: GoogleFonts.poppins(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_currentRate != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: successColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: successColor),
                        ),
                        child: Text(
                          'Active',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: successColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Rate History
          if (_rateHistory.isNotEmpty && _rateHistory.length > 1)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.history, color: accentGold, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Rate History',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _rateHistory.reversed.map((rate) {
                        final isLatest = rate == _currentRate;
                        return Container(
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            gradient: isLatest
                                ? LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      successColor,
                                      successColor.withOpacity(0.8),
                                    ],
                                  )
                                : null,
                            color: isLatest ? null : backgroundColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isLatest ? successColor : borderColor,
                            ),
                          ),
                          child: Text(
                            '${rate.toStringAsFixed(2)} BHD',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: isLatest
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: isLatest ? Colors.white : textSecondary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 20),

          // Update Rate Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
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
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _rateController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  style: GoogleFonts.inter(fontSize: 14, color: textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Rate (BHD per hour)',
                    labelStyle: GoogleFonts.inter(
                      fontSize: 12,
                      color: textSecondary,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Image.network(
                        height: 32,
                        width: 32,
                        color: primaryDark,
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
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveRate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryDark,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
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
    );
  }

  Widget _buildSectionContainer(
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Container(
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
              Icon(icon, color: primaryDark, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildEditableTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? hint,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: GoogleFonts.inter(fontSize: 14, color: textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(fontSize: 12, color: textSecondary),
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: primaryDark),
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
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return TextFormField(
      initialValue: value,
      readOnly: true,
      style: GoogleFonts.inter(fontSize: 14, color: textSecondary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(fontSize: 12, color: textSecondary),
        prefixIcon: Icon(icon, size: 20, color: primaryDark),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        filled: true,
        fillColor: backgroundColor,
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required IconData icon,
    String? value,
    required List<Map<String, dynamic>> options,
    required Function(String?) onChanged,
  }) {
    final bool isValidValue = options.any(
      (option) => option['value'].toString() == value,
    );
    final String? displayValue = isValidValue ? value : null;

    return DropdownButtonFormField<String>(
      value: displayValue,
      hint: Text('Select $label'),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(fontSize: 12, color: textSecondary),
        prefixIcon: Icon(icon, size: 20, color: primaryDark),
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
        filled: true,
        fillColor: Colors.white,
      ),
      items: [
        DropdownMenuItem<String>(
          value: null,
          child: Text(
            'Select $label',
            style: GoogleFonts.inter(fontSize: 14, color: textSecondary),
          ),
        ),
        ...options.map((option) {
          return DropdownMenuItem<String>(
            value: option['value'].toString(),
            child: Text(
              option['label'],
              style: GoogleFonts.inter(fontSize: 14, color: textPrimary),
            ),
          );
        }),
      ],
      onChanged: onChanged,
      style: GoogleFonts.inter(fontSize: 14, color: textPrimary),
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggle,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      style: GoogleFonts.inter(fontSize: 14, color: textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(fontSize: 12, color: textSecondary),
        prefixIcon: Icon(Icons.lock_outline, size: 20, color: primaryDark),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText ? Icons.visibility_off : Icons.visibility,
            size: 20,
          ),
          onPressed: onToggle,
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
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }
}
