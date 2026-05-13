import 'package:flutter/material.dart';

import '../../api/auth_api.dart';
import '../../models/pre_model.dart';
import 'add_edit_premises.dart';

class PremisesManagementScreen extends StatefulWidget {
  const PremisesManagementScreen({super.key});

  @override
  State<PremisesManagementScreen> createState() =>
      _PremisesManagementScreenState();
}

class _PremisesManagementScreenState extends State<PremisesManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Premises> premisesList = [];
  bool isLoading = false;
  String errorMessage = '';
  bool isSearchMode = false;

  final Color primaryDark = const Color(0xFF251973);
  final Color secondaryDark = const Color(0xFF241C59);
  final Color accentGold = const Color(0xFFBFA584);
  final Color neutralBlack = const Color(0xFF0D0D0D);

  final Color backgroundColor = Colors.white;
  final Color surfaceColor = const Color(0xFFF5F4FA);
  final Color lightSurface = const Color(0xFFFAF9FF);
  final Color borderColor = const Color(0xFFE8E6F0);
  final Color textSecondary = const Color(0xFF5D5B7A);

  @override
  void initState() {
    super.initState();
    _loadAllPremises();
  }

  Future<void> _loadAllPremises() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
      isSearchMode = false;
    });

    try {
      final response = await AuthApi.getAllPremises();

      if (response['recordsets'] != null && response['recordsets'].isNotEmpty) {
        List<dynamic> data = response['recordsets'][0];

        setState(() {
          premisesList = data.map((json) => Premises.fromDbJson(json)).toList();
          if (premisesList.isEmpty) {
            errorMessage =
                'No premises found. You can add new premises using the + button.';
          }
        });
      } else {
        setState(() {
          errorMessage = response['message'] ?? 'No premises data available';
          premisesList = [];
        });
      }
    } catch (e) {
      setState(() {
        errorMessage =
            'Cannot load premises list. You can search by ID or add new premises.';
        premisesList = [];
      });
      print('Error loading all premises: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _searchPremisesById(String premisesId) async {
    if (premisesId.isEmpty) {
      _loadAllPremises();
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
      isSearchMode = true;
    });

    try {
      final allPremises = await AuthApi.getAllPremises();

      if (allPremises['recordsets'] != null &&
          allPremises['recordsets'].isNotEmpty) {
        List<dynamic> allData = allPremises['recordsets'][0];

        final filteredData = allData.where((premise) {
          final id = premise['PREMISESID']?.toString() ?? '';
          final name = premise['PREMISESNAME']?.toString() ?? '';
          return id.toLowerCase().contains(premisesId.toLowerCase()) ||
              name.toLowerCase().contains(premisesId.toLowerCase());
        }).toList();

        if (filteredData.isNotEmpty) {
          setState(() {
            premisesList = filteredData
                .map((json) => Premises.fromDbJson(json))
                .toList();
          });
        } else {
          setState(() {
            premisesList = [];
            errorMessage = 'No premises found with ID or name: $premisesId';
          });
        }
      } else {
        setState(() {
          errorMessage = 'No premises data available';
          premisesList = [];
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error searching premises: ${e.toString()}';
        premisesList = [];
      });
      print('Error searching premises: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _editPremises(Premises premises) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddEditPremisesScreen(premises: premises.toApiJson(), isEdit: true),
      ),
    ).then((_) => _loadAllPremises());
  }

  Widget _buildPremisesCard(Premises premises, int index) {
    final List<Map<String, dynamic>> availableDetails = [];

    if (premises.area.isNotEmpty) {
      availableDetails.add({
        'icon': Icons.location_on,
        'label': premises.area,
        'color': secondaryDark,
      });
    }

    if (premises.contactPerson.isNotEmpty) {
      availableDetails.add({
        'icon': Icons.person,
        'label': premises.contactPerson,
        'color': accentGold,
      });
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
          onTap: () => _editPremises(premises),
          borderRadius: BorderRadius.circular(16),
          splashColor: primaryDark.withOpacity(0.1),
          hoverColor: lightSurface,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryDark, secondaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              premises.premisesName,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: neutralBlack,
                                fontFamily: 'Heebo',
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 5),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: lightSurface,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.account_balance,
                                  size: 16,
                                  color: primaryDark,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Branch: ${premises.branchId}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: neutralBlack,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 15),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: accentGold.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: accentGold.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              'Premises: ${premises.premisesId}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: accentGold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      if (availableDetails.isNotEmpty) ...[
                        const SizedBox(height: 8),

                        Wrap(
                          spacing: 10,
                          runSpacing: 5,
                          children: availableDetails.map((detail) {
                            return _buildDetailChip(
                              icon: detail['icon'] as IconData,
                              text: detail['label'] as String,
                              color: detail['color'] as Color,
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 10),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: primaryDark.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: primaryDark.withOpacity(0.2)),
                  ),
                  child: IconButton(
                    icon: Icon(Icons.edit, color: primaryDark, size: 20),
                    onPressed: () => _editPremises(premises),
                    tooltip: 'Edit Premises',
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailChip({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Premises Management'),
        backgroundColor: primaryDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadAllPremises,
            tooltip: 'Refresh',
          ),
        ],
      ),
      backgroundColor: surfaceColor,
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditPremisesScreen(isEdit: false),
            ),
          ).then((_) => _loadAllPremises());
        },
        backgroundColor: primaryDark,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.add, size: 20),
        ),
        label: const Text(
          'Add Premises',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: backgroundColor,
            border: Border(bottom: BorderSide(color: borderColor, width: 1)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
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
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by Premises ID...',
                      hintStyle: TextStyle(color: textSecondary),
                      prefixIcon: Icon(Icons.search, color: primaryDark),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: primaryDark),
                              onPressed: () {
                                _searchController.clear();
                                _loadAllPremises();
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: lightSurface,
                    ),
                    style: TextStyle(color: neutralBlack),
                    onSubmitted: (value) => _searchPremisesById(value.trim()),
                  ),
                ),
              ),
              const SizedBox(width: 12),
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
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () =>
                        _searchPremisesById(_searchController.text.trim()),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.search, color: Colors.white, size: 20),
                          SizedBox(width: 6),
                          Text(
                            'Search',
                            style: TextStyle(
                              color: Colors.white,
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
        ),

        if (premisesList.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: backgroundColor,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: primaryDark.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.business, size: 14, color: primaryDark),
                      const SizedBox(width: 6),
                      Text(
                        '${premisesList.length} Premises',
                        style: TextStyle(
                          color: primaryDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (isSearchMode)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: secondaryDark.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search, size: 14, color: secondaryDark),
                        const SizedBox(width: 6),
                        Text(
                          'Search Results',
                          style: TextStyle(
                            color: secondaryDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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
              color:
                  errorMessage.contains('Error') ||
                      errorMessage.contains('Cannot')
                  ? const Color(0xFFEF4444).withOpacity(0.08)
                  : primaryDark.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    errorMessage.contains('Error') ||
                        errorMessage.contains('Cannot')
                    ? const Color(0xFFEF4444).withOpacity(0.2)
                    : primaryDark.withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color:
                        errorMessage.contains('Error') ||
                            errorMessage.contains('Cannot')
                        ? const Color(0xFFEF4444).withOpacity(0.12)
                        : primaryDark.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    errorMessage.contains('Error') ||
                            errorMessage.contains('Cannot')
                        ? Icons.warning_amber_rounded
                        : Icons.info_outline_rounded,
                    color:
                        errorMessage.contains('Error') ||
                            errorMessage.contains('Cannot')
                        ? const Color(0xFFEF4444)
                        : primaryDark,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        errorMessage.contains('Error') ||
                                errorMessage.contains('Cannot')
                            ? 'Attention Needed'
                            : 'Information',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: neutralBlack,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(errorMessage, style: TextStyle(color: neutralBlack)),
                    ],
                  ),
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
                        width: 60,
                        height: 60,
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
                        'Loading Premises...',
                        style: TextStyle(
                          fontSize: 16,
                          color: neutralBlack,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please wait while we fetch your data',
                        style: TextStyle(color: textSecondary),
                      ),
                    ],
                  ),
                )
              : premisesList.isEmpty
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
                            isSearchMode
                                ? Icons.search_off_rounded
                                : Icons.business_rounded,
                            size: 60,
                            color: borderColor,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          isSearchMode
                              ? 'No Matching Premises Found'
                              : 'No Premises Available',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: neutralBlack,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isSearchMode
                              ? 'We couldn\'t find any premises matching your search criteria'
                              : 'Start by adding your first premises to get started',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: textSecondary, fontSize: 14),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadAllPremises,
                  color: primaryDark,
                  backgroundColor: backgroundColor,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: premisesList.length,
                    itemBuilder: (context, index) =>
                        _buildPremisesCard(premisesList[index], index),
                  ),
                ),
        ),
      ],
    );
  }
}
