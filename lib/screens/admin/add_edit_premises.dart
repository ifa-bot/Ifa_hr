import 'dart:convert';

import 'package:flutter/material.dart';

import '../../api/auth_api.dart';

class AddEditPremisesScreen extends StatefulWidget {
  final dynamic premises;
  final bool isEdit;

  const AddEditPremisesScreen({super.key, this.premises, required this.isEdit});

  @override
  State<AddEditPremisesScreen> createState() => _AddEditPremisesScreenState();
}

class _AddEditPremisesScreenState extends State<AddEditPremisesScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;

  final Color primaryDark = const Color(0xFF251973);
  final Color secondaryDark = const Color(0xFF241C59);
  final Color accentGold = const Color(0xFFBFA584);
  final Color neutralBlack = const Color(0xFF0D0D0D);

  final Color backgroundColor = Colors.white;
  final Color surfaceColor = const Color(0xFFF5F4FA);
  final Color lightSurface = const Color(0xFFFAF9FF);
  final Color borderColor = const Color(0xFFE8E6F0);
  final Color textSecondary = const Color(0xFF5D5B7A);

  final TextEditingController _premisesIdController = TextEditingController();
  final TextEditingController _premisesNameController = TextEditingController();
  final TextEditingController _compCodeController = TextEditingController();
  final TextEditingController _branchIdController = TextEditingController();
  final TextEditingController _latitudeController = TextEditingController();
  final TextEditingController _longitudeController = TextEditingController();
  final TextEditingController _branchTypeController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _roadNbrController = TextEditingController();
  final TextEditingController _blockNbrController = TextEditingController();
  final TextEditingController _bldgNbrController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();
  final TextEditingController _contactPersonController =
      TextEditingController();
  final TextEditingController _contactNumberController =
      TextEditingController();
  final TextEditingController _flatNbrController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.isEdit && widget.premises != null) {
      _loadPremisesData();
    }
  }

  void _loadPremisesData() {
    _premisesIdController.text = widget.premises['premisesId'] ?? '';
    _premisesNameController.text = widget.premises['premisesName'] ?? '';
    _compCodeController.text = widget.premises['compCode'] ?? '';
    _branchIdController.text = (widget.premises['branchId'] ?? '').toString();
    _latitudeController.text = (widget.premises['latitude'] ?? 0.0).toString();
    _longitudeController.text = (widget.premises['longitude'] ?? 0.0)
        .toString();
    _branchTypeController.text = widget.premises['branchType'] ?? '';
    _areaController.text = widget.premises['area'] ?? '';
    _roadNbrController.text = widget.premises['roadNbr'] ?? '';
    _blockNbrController.text = widget.premises['blockNbr'] ?? '';
    _bldgNbrController.text = widget.premises['bldgNbr'] ?? '';
    _remarksController.text = widget.premises['remarks'] ?? '';
    _contactPersonController.text = widget.premises['contactPerson'] ?? '';
    _contactNumberController.text = widget.premises['contactNumber'] ?? '';
    _flatNbrController.text = widget.premises['flatNbr'] ?? '';
  }

  Future<void> _savePremises() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final data = {
        'premisesId': _premisesIdController.text.trim(),
        'premisesName': _premisesNameController.text.trim(),
        'compCode': _compCodeController.text.trim(),
        'branchId': int.parse(_branchIdController.text),
        'latitude': double.parse(
          _latitudeController.text.isNotEmpty
              ? _latitudeController.text
              : '0.0',
        ),
        'longitude': double.parse(
          _longitudeController.text.isNotEmpty
              ? _longitudeController.text
              : '0.0',
        ),
        'branchType': _branchTypeController.text.trim(),
        'area': _areaController.text.trim(),
        'roadNbr': _roadNbrController.text.trim(),
        'blockNbr': _blockNbrController.text.trim(),
        'bldgNbr': _bldgNbrController.text.trim(),
        'remarks': _remarksController.text.trim(),
        'contactPerson': _contactPersonController.text.trim(),
        'contactNumber': _contactNumberController.text.trim(),
        'flatNbr': _flatNbrController.text.trim(),
      };

      print('Sending data: ${jsonEncode(data)}');

      Map<String, dynamic> response;
      if (widget.isEdit) {
        response = await AuthApi.updatePremises(data);
      } else {
        response = await AuthApi.addPremises(data);
      }

      print('Response: $response');

      if (response['success'] == true || response['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEdit
                  ? 'Premises updated successfully'
                  : 'Premises added successfully',
            ),
            backgroundColor: const Color(0xFF10B981),
          ),
        );
        Navigator.pop(context, true);
      } else {
        final errorMessage = response['message'] ?? 'Unknown error occurred';
        throw Exception('Failed to save premises: $errorMessage');
      }
    } catch (e) {
      print('Error saving premises: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryDark, secondaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              widget.isEdit ? Icons.edit_rounded : Icons.add_business_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isEdit ? 'Edit Premises' : 'Add New Premises',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.isEdit
                      ? 'Update the premises information below'
                      : 'Fill in the details to add a new premises',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
    bool isRequired = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: neutralBlack,
                ),
              ),
              if (isRequired)
                Text(
                  ' *',
                  style: TextStyle(
                    color: accentGold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextFormField(
              controller: controller,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(color: textSecondary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: primaryDark),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: const Color(0xFFEF4444)),
                ),
                filled: true,
                fillColor: lightSurface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              keyboardType: keyboardType,
              maxLines: maxLines,
              validator: validator,
              style: TextStyle(color: neutralBlack, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryDark, secondaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: neutralBlack,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceColor,
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: CircularProgressIndicator(
                      strokeWidth: 4,
                      valueColor: AlwaysStoppedAnimation<Color>(primaryDark),
                      backgroundColor: primaryDark.withOpacity(0.1),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Saving Premises...',
                    style: TextStyle(
                      fontSize: 16,
                      color: neutralBlack,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please wait while we save your data',
                    style: TextStyle(color: textSecondary),
                  ),
                ],
              ),
            )
          : SafeArea(
              child: Column(
                children: [
                  _buildHeaderSection(),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle(
                              'Basic Information',
                              Icons.info_outline_rounded,
                            ),

                            if (!widget.isEdit)
                              _buildTextField(
                                controller: _premisesIdController,
                                label: 'Premises ID',
                                hint: 'Enter unique premises ID',
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter premises ID';
                                  }
                                  return null;
                                },
                                isRequired: true,
                              ),

                            _buildTextField(
                              controller: _premisesNameController,
                              label: 'Premises Name',
                              hint: 'Enter premises name',
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter premises name';
                                }
                                return null;
                              },
                              isRequired: true,
                            ),

                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    controller: _compCodeController,
                                    label: 'Company Code',
                                    hint: 'Enter company code',
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildTextField(
                                    controller: _branchIdController,
                                    label: 'Branch ID',
                                    hint: 'Enter branch ID',
                                    keyboardType: TextInputType.number,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter branch ID';
                                      }
                                      if (int.tryParse(value) == null) {
                                        return 'Please enter a valid number';
                                      }
                                      return null;
                                    },
                                    isRequired: true,
                                  ),
                                ),
                              ],
                            ),

                            _buildTextField(
                              controller: _branchTypeController,
                              label: 'Branch Type',
                              hint: 'Enter branch type',
                            ),

                            _buildSectionTitle(
                              'Location Details',
                              Icons.location_on_rounded,
                            ),

                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    controller: _latitudeController,
                                    label: 'Latitude',
                                    hint: '0.0',
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildTextField(
                                    controller: _longitudeController,
                                    label: 'Longitude',
                                    hint: '0.0',
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                  ),
                                ),
                              ],
                            ),

                            _buildTextField(
                              controller: _areaController,
                              label: 'Area',
                              hint: 'Enter area name',
                            ),

                            _buildSectionTitle(
                              'Address Details',
                              Icons.home_rounded,
                            ),

                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    controller: _roadNbrController,
                                    label: 'Road Number',
                                    hint: 'Enter road number',
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildTextField(
                                    controller: _blockNbrController,
                                    label: 'Block Number',
                                    hint: 'Enter block number',
                                  ),
                                ),
                              ],
                            ),

                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    controller: _bldgNbrController,
                                    label: 'Building Number',
                                    hint: 'Enter building number',
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildTextField(
                                    controller: _flatNbrController,
                                    label: 'Flat Number',
                                    hint: 'Enter flat number',
                                  ),
                                ),
                              ],
                            ),

                            _buildSectionTitle(
                              'Contact Information',
                              Icons.contact_phone_rounded,
                            ),

                            _buildTextField(
                              controller: _contactPersonController,
                              label: 'Contact Person',
                              hint: 'Enter contact person name',
                            ),

                            _buildTextField(
                              controller: _contactNumberController,
                              label: 'Contact Number',
                              hint: 'Enter contact number',
                              keyboardType: TextInputType.phone,
                            ),

                            _buildSectionTitle(
                              'Additional Information',
                              Icons.note_rounded,
                            ),

                            _buildTextField(
                              controller: _remarksController,
                              label: 'Remarks',
                              hint: 'Enter any additional remarks',
                              maxLines: 3,
                            ),

                            const SizedBox(height: 30),

                            Column(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [primaryDark, secondaryDark],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: primaryDark.withOpacity(0.15),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    child: InkWell(
                                      onTap: _savePremises,
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        width: double.infinity,
                                        height: 56,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              widget.isEdit
                                                  ? Icons.save_rounded
                                                  : Icons.add_circle_rounded,
                                              color: Colors.white,
                                              size: 24,
                                            ),
                                            const SizedBox(width: 12),
                                            Text(
                                              widget.isEdit
                                                  ? 'UPDATE PREMISES'
                                                  : 'ADD NEW PREMISES',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 16),

                                Container(
                                  decoration: BoxDecoration(
                                    color: backgroundColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: borderColor),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.05),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    child: InkWell(
                                      onTap: () {
                                        if (widget.isEdit && _hasChanges()) {
                                          _showCancelConfirmationDialog();
                                        } else {
                                          Navigator.pop(context);
                                        }
                                      },
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        width: double.infinity,
                                        height: 50,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.close_rounded,
                                              color: textSecondary,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'CANCEL',
                                              style: TextStyle(
                                                color: textSecondary,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),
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

  bool _hasChanges() {
    if (!widget.isEdit || widget.premises == null) return false;

    final original = widget.premises;

    return _premisesIdController.text.trim() !=
            (original['premisesId'] ?? '') ||
        _premisesNameController.text.trim() !=
            (original['premisesName'] ?? '') ||
        _compCodeController.text.trim() != (original['compCode'] ?? '') ||
        _branchIdController.text.trim() !=
            (original['branchId'] ?? '').toString() ||
        _latitudeController.text.trim() !=
            (original['latitude'] ?? 0.0).toString() ||
        _longitudeController.text.trim() !=
            (original['longitude'] ?? 0.0).toString() ||
        _branchTypeController.text.trim() != (original['branchType'] ?? '') ||
        _areaController.text.trim() != (original['area'] ?? '') ||
        _roadNbrController.text.trim() != (original['roadNbr'] ?? '') ||
        _blockNbrController.text.trim() != (original['blockNbr'] ?? '') ||
        _bldgNbrController.text.trim() != (original['bldgNbr'] ?? '') ||
        _flatNbrController.text.trim() != (original['flatNbr'] ?? '') ||
        _contactPersonController.text.trim() !=
            (original['contactPerson'] ?? '') ||
        _contactNumberController.text.trim() !=
            (original['contactNumber'] ?? '') ||
        _remarksController.text.trim() != (original['remarks'] ?? '');
  }

  void _showCancelConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_rounded, color: const Color(0xFFEF4444)),
            const SizedBox(width: 12),
            const Text('Unsaved Changes'),
          ],
        ),
        content: const Text(
          'You have unsaved changes. Are you sure you want to cancel?',
          style: TextStyle(fontSize: 14),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: backgroundColor,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'KEEP EDITING',
              style: TextStyle(
                color: textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryDark, secondaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: const Text(
                    'DISCARD CHANGES',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _premisesIdController.dispose();
    _premisesNameController.dispose();
    _compCodeController.dispose();
    _branchIdController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _branchTypeController.dispose();
    _areaController.dispose();
    _roadNbrController.dispose();
    _blockNbrController.dispose();
    _bldgNbrController.dispose();
    _remarksController.dispose();
    _contactPersonController.dispose();
    _contactNumberController.dispose();
    _flatNbrController.dispose();
    super.dispose();
  }
}
