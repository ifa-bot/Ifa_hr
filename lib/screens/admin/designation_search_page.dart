import 'package:flutter/material.dart';

import '../../models/designation_model.dart';
import 'designation_update_page.dart';

class DesignationSearchScreen extends StatefulWidget {
  const DesignationSearchScreen({super.key});

  @override
  State<DesignationSearchScreen> createState() =>
      _DesignationSearchScreenState();
}

class _DesignationSearchScreenState extends State<DesignationSearchScreen> {
  final TextEditingController _designationIdController =
      TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  List<Designation> designations = [];
  bool isLoading = false;
  String errorMessage = '';
  bool searchById = true;

  final Color primaryDark = const Color(0xFF251973);
  final Color secondaryDark = const Color(0xFF241C59);
  final Color accentGold = const Color(0xFFBFA584);
  final Color neutralBlack = const Color(0xFF0D0D0D);

  final Color backgroundColor = Colors.white;
  final Color surfaceColor = const Color(0xFFF5F4FA);
  final Color lightSurface = const Color(0xFFFAF9FF);
  final Color borderColor = const Color(0xFFE8E6F0);
  final Color textSecondary = const Color(0xFF5D5B7A);

  void _toggleSearchMode() {
    setState(() {
      searchById = !searchById;
      _designationIdController.clear();
      _nameController.clear();
      designations = [];
      errorMessage = '';
    });
  }

  Widget _buildSearchField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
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
            child: TextField(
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
                filled: true,
                fillColor: lightSurface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              keyboardType: keyboardType,
              style: TextStyle(color: neutralBlack, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesignationCard(Designation designation, int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _editDesignationRate(designation),
          borderRadius: BorderRadius.circular(16),
          splashColor: primaryDark.withOpacity(0.1),
          hoverColor: lightSurface,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: primaryDark.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.work,
                              color: primaryDark,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  designation.name,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: neutralBlack,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'ID: ${designation.designationId}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: designation.active
                            ? const Color(0xFF10B981).withOpacity(0.1)
                            : const Color(0xFFEF4444).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: designation.active
                              ? const Color(0xFF10B981).withOpacity(0.3)
                              : const Color(0xFFEF4444).withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        designation.active ? 'Active' : 'Inactive',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: designation.active
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: lightSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Code',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              designation.designationCd,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sequence',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              designation.sequence.toString(),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: neutralBlack,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rate',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '\$${designation.rate.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: accentGold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _editDesignationRate(designation),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryDark,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.edit, size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'Edit Rate',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _editDesignationRate(Designation designation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            DesignationRateUpdateScreen(designation: designation),
      ),
    ).then((updatedDesignation) {
      if (updatedDesignation != null) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceColor,
      appBar: AppBar(
        title: Text(
          'Designation Search',
          style: TextStyle(
            color: neutralBlack,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: backgroundColor,
        elevation: 0,
        shadowColor: Colors.transparent,
        iconTheme: IconThemeData(color: primaryDark),
        actions: [
          IconButton(
            icon: Icon(
              searchById ? Icons.person_search : Icons.numbers,
              color: primaryDark,
            ),
            onPressed: _toggleSearchMode,
            tooltip: searchById ? 'Search by Name' : 'Search by ID',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: borderColor),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: backgroundColor,
              border: Border(bottom: BorderSide(color: borderColor, width: 1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  searchById ? 'Search by ID' : 'Search by Name',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: neutralBlack,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Enter designation details to search',
                  style: TextStyle(fontSize: 14, color: textSecondary),
                ),

                const SizedBox(height: 20),

                _buildSearchField(
                  controller: searchById
                      ? _designationIdController
                      : _nameController,
                  label: searchById ? 'Designation ID' : 'Designation Name',
                  hint: searchById
                      ? 'Enter designation ID'
                      : 'Enter designation name',
                  keyboardType: searchById
                      ? TextInputType.number
                      : TextInputType.text,
                  isRequired: true,
                ),

                const SizedBox(height: 8),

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
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: double.infinity,
                        height: 56,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Center(
                          child: Text(
                            searchById ? 'Search by ID' : 'Search by Name',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: OutlinedButton(
                    onPressed: _toggleSearchMode,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: borderColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: backgroundColor,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          searchById ? Icons.person : Icons.numbers,
                          size: 18,
                          color: primaryDark,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          searchById
                              ? 'Switch to Name Search'
                              : 'Switch to ID Search',
                          style: TextStyle(
                            color: neutralBlack,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (errorMessage.isNotEmpty)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: errorMessage.contains('Error')
                    ? Colors.red.withOpacity(0.08)
                    : primaryDark.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: errorMessage.contains('Error')
                      ? Colors.red.withOpacity(0.2)
                      : primaryDark.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: errorMessage.contains('Error')
                          ? Colors.red.withOpacity(0.12)
                          : primaryDark.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      errorMessage.contains('Error')
                          ? Icons.warning_amber_rounded
                          : Icons.info_outline_rounded,
                      color: errorMessage.contains('Error')
                          ? Colors.red
                          : primaryDark,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          errorMessage.contains('Error')
                              ? 'Search Error'
                              : 'Information',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: neutralBlack,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          errorMessage,
                          style: TextStyle(color: neutralBlack),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          if (designations.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: backgroundColor,
                border: Border(bottom: BorderSide(color: borderColor)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.work, size: 16, color: primaryDark),
                      const SizedBox(width: 8),
                      Text(
                        'Results (${designations.length})',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: neutralBlack,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Tap card to edit',
                    style: TextStyle(fontSize: 12, color: textSecondary),
                  ),
                ],
              ),
            ),

          Expanded(
            child: isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 50,
                          height: 50,
                          child: CircularProgressIndicator(
                            strokeWidth: 4,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              primaryDark,
                            ),
                            backgroundColor: primaryDark.withOpacity(0.1),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Searching...',
                          style: TextStyle(
                            fontSize: 16,
                            color: neutralBlack,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Please wait while we fetch data',
                          style: TextStyle(color: textSecondary, fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : designations.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: surfaceColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: borderColor, width: 1),
                            ),
                            child: Icon(
                              Icons.search,
                              size: 60,
                              color: borderColor,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'No Results Yet',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: neutralBlack,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: 280,
                            child: Text(
                              searchById
                                  ? 'Enter a Designation ID and click Search to find results'
                                  : 'Enter a Designation Name and click Search to find results',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: textSecondary,
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    itemCount: designations.length,
                    itemBuilder: (context, index) =>
                        _buildDesignationCard(designations[index], index),
                  ),
          ),
        ],
      ),
    );
  }
}
