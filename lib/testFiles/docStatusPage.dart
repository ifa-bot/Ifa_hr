import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'dart:async';

class DocStatusPage extends StatefulWidget {
  const DocStatusPage({super.key});

  @override
  State<DocStatusPage> createState() => _DocStatusPageState();
}

class _DocStatusPageState extends State<DocStatusPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _documents = [];
  List<Map<String, dynamic>> _filteredDocuments = [];
  bool _isLoading = false;
  bool _isSearching = false;
  String? _selectedStatus;
  Map<String, dynamic>? _userProfile;

  final List<String> _statusFilters = ['All', 'Valid', 'Expired', 'Warning'];

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    _fetchDocuments();
  }

  Future<void> _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('userProfile');
    if (userData != null) {
      setState(() {
        _userProfile = json.decode(userData);
      });
    }
  }

  Future<void> _fetchDocuments() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final dio = Dio(
        BaseOptions(
          baseUrl: 'https://ifayacapi.theworkpc.com/api',
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      final response = await dio.get('/reports/DocStatus');

      if (response.statusCode == 200 && response.data != null) {
        List<Map<String, dynamic>> documents = [];

        if (response.data['recordsets'] != null &&
            response.data['recordsets'] is List &&
            response.data['recordsets'].isNotEmpty) {
          final records = response.data['recordsets'][0];
          if (records is List) {
            documents = List<Map<String, dynamic>>.from(records);
          }
        } else if (response.data is List) {
          documents = List<Map<String, dynamic>>.from(response.data);
        }

        setState(() {
          _documents = documents;
          _filteredDocuments = documents;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        _showErrorSnackBar('Failed to load documents');
      }
    } catch (e) {
      print('Error fetching documents: $e');
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Network error. Please try again.');
    }
  }

  void _searchDocuments(String query) {
    setState(() {
      _isSearching = query.isNotEmpty;
    });

    if (query.isEmpty) {
      _applyFilter();
      return;
    }

    final lowercaseQuery = query.toLowerCase();
    final filtered = _documents.where((doc) {
      final empId = (doc['EMPCD']?.toString().toLowerCase() ?? '');
      final empNo = (doc['EMPNO']?.toString().toLowerCase() ?? '');
      final empName = (doc['EMPNAME']?.toString().toLowerCase() ?? '');

      return empId.contains(lowercaseQuery) ||
          empNo.contains(lowercaseQuery) ||
          empName.contains(lowercaseQuery);
    }).toList();

    setState(() {
      _filteredDocuments = filtered;
      _applyStatusFilter();
    });
  }

  void _applyFilter() {
    setState(() {
      _filteredDocuments = List.from(_documents);
      _applyStatusFilter();
    });
  }

  void _applyStatusFilter() {
    if (_selectedStatus == null || _selectedStatus == 'All') {
      // Already filtered by search
      return;
    }

    setState(() {
      _filteredDocuments = _filteredDocuments.where((doc) {
        return doc['Status']?.toString() == _selectedStatus;
      }).toList();
    });
  }

  void _filterByStatus(String? status) {
    setState(() {
      _selectedStatus = status;
    });

    if (_searchController.text.isEmpty) {
      _applyFilter();
    } else {
      _searchDocuments(_searchController.text);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'valid':
        return Colors.green;
      case 'expired':
        return Colors.red;
      case 'warning':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Row(
          children: [
            // Company Logo
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF1A237E),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Text(
                  'F',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Fayac Systems',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
                if (_userProfile != null)
                  Text(
                    'Welcome, ${_userProfile!['EMPNAME'] ?? 'User'}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF1A237E)),
            onPressed: _fetchDocuments,
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _searchDocuments,
                    decoration: InputDecoration(
                      hintText: 'Search by Employee ID, Code, or Name...',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF1A237E),
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                _searchDocuments('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Status Filters
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _statusFilters.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final status = _statusFilters[index];
                      final isSelected =
                          _selectedStatus == status ||
                          (status == 'All' && _selectedStatus == null);

                      return FilterChip(
                        label: Text(status),
                        selected: isSelected,
                        onSelected: (selected) {
                          _filterByStatus(selected ? status : 'All');
                        },
                        backgroundColor: Colors.grey[100],
                        selectedColor: status == 'Valid'
                            ? Colors.green[100]
                            : status == 'Expired'
                            ? Colors.red[100]
                            : status == 'Warning'
                            ? Colors.orange[100]
                            : const Color(0xFF1A237E).withOpacity(0.1),
                        checkmarkColor: const Color(0xFF1A237E),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? const Color(0xFF1A237E)
                              : Colors.grey[600],
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1A237E)),
              ),
            )
          : _filteredDocuments.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.description_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isSearching
                        ? 'No documents found'
                        : 'No documents available',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (_isSearching) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Try searching with different keywords',
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                  ],
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _fetchDocuments,
              color: const Color(0xFF1A237E),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _filteredDocuments.length,
                itemBuilder: (context, index) {
                  final doc = _filteredDocuments[index];
                  return _buildDocumentCard(doc);
                },
              ),
            ),
    );
  }

  Widget _buildDocumentCard(Map<String, dynamic> document) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _showDocumentDetails(document);
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with status
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            document['DocumentName'] ?? 'Unknown Document',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A237E),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            document['EMPNAME'] ?? 'N/A',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(
                          document['Status'] ?? 'Unknown',
                        ).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        document['Status'] ?? 'Unknown',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _getStatusColor(
                            document['Status'] ?? 'Unknown',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Employee details
                Row(
                  children: [
                    _buildInfoChip(
                      Icons.badge,
                      'ID: ${document['EMPCD'] ?? 'N/A'}',
                    ),
                    const SizedBox(width: 8),
                    _buildInfoChip(
                      Icons.numbers,
                      'No: ${document['EMPNO'] ?? 'N/A'}',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Document details
                Row(
                  children: [
                    _buildInfoChip(
                      Icons.description,
                      'Doc: ${document['DocNo'] ?? 'N/A'}',
                    ),
                    const SizedBox(width: 8),
                    _buildInfoChip(
                      Icons.business,
                      document['DEPARTMENT_NAME'] ?? 'N/A',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Dates
                Row(
                  children: [
                    _buildDateChip(
                      Icons.calendar_today,
                      'Issue: ${_formatDate(document['IssueDate'])}',
                    ),
                    const SizedBox(width: 8),
                    _buildDateChip(
                      Icons.event_busy,
                      'Expiry: ${_formatDate(document['ExpiryDate'])}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
        ],
      ),
    );
  }

  Widget _buildDateChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.blue[700]),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.blue[700])),
        ],
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      if (date is String) {
        final parsedDate = DateTime.parse(date);
        return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year}';
      }
      return date.toString();
    } catch (e) {
      return 'Invalid Date';
    }
  }

  void _showDocumentDetails(Map<String, dynamic> document) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: DraggableScrollableSheet(
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _getStatusColor(
                            document['Status'] ?? 'Unknown',
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.description,
                          size: 32,
                          color: _getStatusColor(
                            document['Status'] ?? 'Unknown',
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              document['DocumentName'] ?? 'Unknown Document',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A237E),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(
                                  document['Status'] ?? 'Unknown',
                                ).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                document['Status'] ?? 'Unknown',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _getStatusColor(
                                    document['Status'] ?? 'Unknown',
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildDetailSection('Employee Information', [
                    _buildDetailRow(
                      'Employee ID',
                      document['EMPCD']?.toString() ?? 'N/A',
                    ),
                    _buildDetailRow(
                      'Employee Number',
                      document['EMPNO']?.toString() ?? 'N/A',
                    ),
                    _buildDetailRow(
                      'Employee Name',
                      document['EMPNAME'] ?? 'N/A',
                    ),
                    _buildDetailRow(
                      'Department',
                      document['DEPARTMENT_NAME'] ?? 'N/A',
                    ),
                    _buildDetailRow(
                      'Designation',
                      document['DESIGNATION_NAME'] ?? 'N/A',
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _buildDetailSection('Document Information', [
                    _buildDetailRow(
                      'Document Number',
                      document['DocNo'] ?? 'N/A',
                    ),
                    _buildDetailRow(
                      'Place of Issue',
                      document['PlaceOfIssue']?.toString() ?? 'N/A',
                    ),
                    _buildDetailRow(
                      'Issue Date',
                      _formatDate(document['IssueDate']),
                    ),
                    _buildDetailRow(
                      'Expiry Date',
                      _formatDate(document['ExpiryDate']),
                    ),
                  ]),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A237E),
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, color: Color(0xFF1A237E)),
            ),
          ),
        ],
      ),
    );
  }
}
