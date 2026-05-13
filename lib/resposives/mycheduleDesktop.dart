// import 'dart:async';
// import 'dart:io';
// import 'dart:typed_data';
// import 'dart:ui' as ui;
//
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
//
// import '../screens/admin/schedule_rotation_page.dart';
//
//
// class MyScheduleDesktop extends StatefulWidget {
//   final String employeeId;
//   final Map<String, dynamic> employeeData;
//
//   const MyScheduleDesktop({
//     super.key,
//     required this.employeeId,
//     required this.employeeData,
//   });
//
//   @override
//   State<MyScheduleDesktop> createState() => _MyScheduleDesktopState();
// }
//
// class _MyScheduleDesktopState extends State<MyScheduleDesktop> {
//   int selectedMonth = DateTime.now().month;
//   int selectedYear = DateTime.now().year;
//   Map<String, dynamic>? employeeData;
//   bool isLoading = false;
//   Uint8List? _employeeImage;
//   bool _isLoadingImage = false;
//   String? _imageError;
//   final Color primaryDark = const Color(0xFF251973);
//   final Color secondaryDark = const Color(0xFF241C59);
//   final Color accentGold = const Color(0xFFBFA584);
//   final Color neutralBlack = const Color(0xFF0D0D0D);
//
//   final Color backgroundColor = Colors.white;
//   final Color surfaceColor = const Color(0xFFF5F4FA);
//   final Color lightSurface = const Color(0xFFFAF9FF);
//   final Color borderColor = const Color(0xFFE8E6F0);
//   final Color textSecondary = const Color(0xFF5D5B7A);
//
//   // Check if running on desktop
//   bool get isDesktop =>
//       Platform.isWindows || Platform.isLinux || Platform.isMacOS;
//
//   // Get responsive padding
//   double get horizontalPadding => isDesktop ? 48.0 : 16.0;
//   double get contentWidth => isDesktop ? 1200.0 : double.infinity;
//
//   @override
//   void initState() {
//     super.initState();
//     _prepareEmployeeData();
//     _loadEmployeeImage();
//   }
//
//   Future<void> _loadEmployeeImage() async {
//     String? empno = widget.employeeData['empno']?.toString() ??
//         widget.employeeData['EMPNO']?.toString() ??
//         widget.employeeData['Empno']?.toString();
//
//     if (empno == null || empno.isEmpty) {
//       print('⚠️ No empno found for image loading');
//       return;
//     }
//
//     if (!mounted) return;
//
//     final loadingTimer = Timer(const Duration(milliseconds: 300), () {
//       if (mounted && _employeeImage == null) {
//         setState(() {
//           _isLoadingImage = true;
//         });
//       }
//     });
//
//     try {
//       final dio = Dio(
//         BaseOptions(
//           connectTimeout: const Duration(seconds: 3),
//           receiveTimeout: const Duration(seconds: 3),
//         ),
//       );
//
//       final imageUrl = 'https://ifayacapi.theworkpc.com/api/reports/searchEmployee/$empno';
//
//       final response = await dio.get(imageUrl);
//
//       loadingTimer.cancel();
//
//       if (!mounted) return;
//
//       if (response.statusCode == 200) {
//         if (response.data['recordsets'] != null &&
//             response.data['recordsets'].isNotEmpty &&
//             response.data['recordsets'][0].isNotEmpty) {
//
//           final employeeData = response.data['recordsets'][0][0];
//
//           if (employeeData['ImageStream'] != null) {
//             final imageStream = employeeData['ImageStream'];
//
//             if (imageStream['data'] != null && imageStream['data'] is List) {
//               final List<int> imageData = List<int>.from(imageStream['data']);
//
//               if (mounted) {
//                 setState(() {
//                   _employeeImage = Uint8List.fromList(imageData);
//                   _isLoadingImage = false;
//                   _imageError = null;
//                 });
//               }
//               return;
//             }
//           }
//         }
//
//         if (mounted) {
//           setState(() {
//             _isLoadingImage = false;
//             _imageError = 'No image available in response';
//           });
//         }
//       } else {
//         if (mounted) {
//           setState(() {
//             _isLoadingImage = false;
//             _imageError = 'Failed to load image: ${response.statusCode}';
//           });
//         }
//       }
//     } on DioException catch (e) {
//       loadingTimer.cancel();
//
//       if (mounted) {
//         setState(() {
//           _isLoadingImage = false;
//           _imageError = 'Could not load image: ${e.message}';
//         });
//       }
//     } catch (e) {
//       loadingTimer.cancel();
//
//       if (mounted) {
//         setState(() {
//           _isLoadingImage = false;
//           _imageError = 'Unexpected error loading image';
//         });
//       }
//     }
//   }
//
//   void _prepareEmployeeData() {
//     setState(() {
//       employeeData = Map.from(widget.employeeData);
//     });
//
//     print('=' * 50);
//     print('📋 MyScheduleScreen - Employee Data Received:');
//     widget.employeeData.forEach((key, value) {
//       print('  - $key: $value');
//     });
//
//     if (employeeData != null) {
//       String? empId;
//
//       if (employeeData!.containsKey('empcd') &&
//           employeeData!['empcd'] != null) {
//         empId = employeeData!['empcd'].toString();
//         print('✅ Found empcd: $empId');
//       } else if (employeeData!.containsKey('EMPCD') &&
//           employeeData!['EMPCD'] != null) {
//         empId = employeeData!['EMPCD'].toString();
//         print('✅ Found EMPCD: $empId');
//       } else if (employeeData!.containsKey('empno') &&
//           employeeData!['empno'] != null) {
//         empId = employeeData!['empno'].toString();
//         print('✅ Found empno: $empId');
//       } else if (employeeData!.containsKey('EMPNO') &&
//           employeeData!['EMPNO'] != null) {
//         empId = employeeData!['EMPNO'].toString();
//         print('✅ Found EMPNO: $empId');
//       } else if (employeeData!.containsKey('empid') &&
//           employeeData!['empid'] != null) {
//         empId = employeeData!['empid'].toString();
//         print('✅ Found empid: $empId');
//       } else if (employeeData!.containsKey('EMPID') &&
//           employeeData!['EMPID'] != null) {
//         empId = employeeData!['EMPID'].toString();
//         print('✅ Found EMPID: $empId');
//       } else {
//         empId = widget.employeeId;
//         print('⚠️ Using fallback employeeId: $empId');
//       }
//
//       employeeData!['empid'] = empId;
//       employeeData!['EMPID'] = empId;
//       employeeData!['empcd'] = empId;
//       employeeData!['EMPCD'] = empId;
//       employeeData!['empno'] = empId;
//       employeeData!['EMPNO'] = empId;
//
//       print('✅ Using Employee ID: $empId');
//     }
//     print('=' * 50);
//   }
//
//   String _getMonthName(int month) {
//     const months = [
//       'January',
//       'February',
//       'March',
//       'April',
//       'May',
//       'June',
//       'July',
//       'August',
//       'September',
//       'October',
//       'November',
//       'December',
//     ];
//     return months[month - 1];
//   }
//
//   String _getInitials(String name) {
//     if (name.isEmpty) return '?';
//     final parts = name.split(' ');
//     if (parts.length > 1) {
//       return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
//     }
//     return name[0].toUpperCase();
//   }
//
//   Widget _buildImageWidget(double size, {required bool isCircle}) {
//     if (_isLoadingImage) {
//       return Container(
//         width: size,
//         height: size,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(isCircle ? size / 2 : 15),
//           border: Border.all(color: accentGold, width: 2),
//         ),
//         child: Center(
//           child: SizedBox(
//             width: size * 0.5,
//             height: size * 0.5,
//             child: CircularProgressIndicator(
//               color: primaryDark,
//               strokeWidth: 2,
//             ),
//           ),
//         ),
//       );
//     }
//
//     if (_employeeImage != null) {
//       return Container(
//         width: size,
//         height: size,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(isCircle ? size / 2 : 15),
//           border: Border.all(color: accentGold, width: 2),
//         ),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(isCircle ? size / 2 : 15),
//           child: Image.memory(
//             _employeeImage!,
//             fit: BoxFit.cover,
//             errorBuilder: (context, error, stackTrace) {
//               return _buildFallbackText(size);
//             },
//           ),
//         ),
//       );
//     }
//
//     return _buildFallbackContainer(size, isCircle);
//   }
//
//   Widget _buildFallbackText(double size) {
//     final empName = employeeData?['empname']?.toString() ??
//         employeeData?['EMPNAME']?.toString() ??
//         'E';
//     return Center(
//       child: Text(
//         empName.isNotEmpty ? empName[0].toUpperCase() : 'E',
//         style: GoogleFonts.poppins(
//           color: primaryDark,
//           fontSize: size * 0.4,
//           fontWeight: FontWeight.w700,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildFallbackContainer(double size, bool isCircle) {
//     final empName = employeeData?['empname']?.toString() ??
//         employeeData?['EMPNAME']?.toString() ??
//         'E';
//     return Container(
//       width: size,
//       height: size,
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(isCircle ? size / 2 : 15),
//         border: Border.all(color: accentGold, width: 2),
//       ),
//       child: Center(
//         child: Text(
//           empName.isNotEmpty ? empName[0].toUpperCase() : 'E',
//           style: GoogleFonts.poppins(
//             color: primaryDark,
//             fontSize: size * 0.4,
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final empName =
//         employeeData?['empname']?.toString() ??
//             employeeData?['EMPNAME']?.toString() ??
//             'My Schedule';
//
//     final empId =
//         employeeData?['empcd']?.toString() ??
//             employeeData?['EMPCD']?.toString() ??
//             employeeData?['empid']?.toString() ??
//             employeeData?['EMPID']?.toString() ??
//             employeeData?['empno']?.toString() ??
//             employeeData?['EMPNO']?.toString() ??
//             widget.employeeId;
//
//     final isMobile = MediaQuery.of(context).size.width < 600;
//
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: IconButton(
//           onPressed: () => Navigator.pop(context),
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//         ),
//         title: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(Icons.schedule, size: 28, color: Colors.white),
//             const SizedBox(width: 8),
//             Text(
//               'My Schedule',
//               style: GoogleFonts.poppins(
//                 color: Colors.white,
//                 fontSize: isMobile ? 17 : 20,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.all(5.0),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.2),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Image.asset(
//                 'assets/CompLogo.png',
//                 height: 40,
//                 width: 40,
//                 fit: BoxFit.cover,
//               ),
//             ),
//           ),
//         ],
//         flexibleSpace: Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [primaryDark, secondaryDark],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: primaryDark.withOpacity(0.3),
//                 blurRadius: 30,
//                 offset: const Offset(0, 10),
//               ),
//             ],
//           ),
//         ),
//       ),
//       body: Container(
//         decoration: backgroundDecoration(),
//         child: SafeArea(
//           top: false,
//           child: SingleChildScrollView(
//             padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: isMobile ? 16 : 20),
//             child: Center(
//               child: ConstrainedBox(
//                 constraints: BoxConstraints(maxWidth: contentWidth),
//                 child: Column(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(20),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                           colors: [primaryDark, secondaryDark],
//                         ),
//                         borderRadius: BorderRadius.circular(20),
//                         boxShadow: [
//                           BoxShadow(
//                             color: primaryDark.withOpacity(0.3),
//                             blurRadius: 20,
//                             offset: const Offset(0, 8),
//                           ),
//                         ],
//                       ),
//                       child: Row(
//                         children: [
//                           _buildImageWidget(isDesktop ? 80 : 70, isCircle: false),
//                           const SizedBox(width: 16),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'My Schedule',
//                                   style: GoogleFonts.inter(
//                                     color: Colors.white70,
//                                     fontSize: isDesktop ? 16 : 14,
//                                   ),
//                                 ),
//                                 Text(
//                                   empName,
//                                   style: GoogleFonts.poppins(
//                                     color: Colors.white,
//                                     fontSize: isDesktop ? 24 : (isMobile ? 18 : 22),
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                                 Container(
//                                   margin: const EdgeInsets.only(top: 4),
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 8,
//                                     vertical: 2,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: accentGold.withOpacity(0.2),
//                                     borderRadius: BorderRadius.circular(12),
//                                   ),
//                                   child: Text(
//                                     'ID: $empId',
//                                     style: GoogleFonts.inter(
//                                       color: accentGold,
//                                       fontSize: isDesktop ? 13 : 11,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//
//                     const SizedBox(height: 20),
//
//                     // Desktop: Use Row for side-by-side layout
//                     isDesktop
//                         ? Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Expanded(
//                           flex: 2,
//                           child: _buildSelectionCard(),
//                         ),
//                         const SizedBox(width: 24),
//                         Expanded(
//                           flex: 3,
//                           child: _buildInfoCard(),
//                         ),
//                       ],
//                     )
//                         : Column(
//                       children: [
//                         _buildSelectionCard(),
//                         const SizedBox(height: 16),
//                         _buildInfoCard(),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSelectionCard() {
//     final isMobile = MediaQuery.of(context).size.width < 600;
//
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 Icons.calendar_today,
//                 color: primaryDark,
//                 size: 20,
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 'Select Period',
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   color: primaryDark,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//
//           Container(
//             decoration: BoxDecoration(
//               border: Border.all(color: borderColor),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               child: Row(
//                 children: [
//                   Icon(
//                     Icons.calendar_month,
//                     color: primaryDark,
//                     size: 20,
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: DropdownButtonHideUnderline(
//                       child: DropdownButton<int>(
//                         value: selectedMonth,
//                         isExpanded: true,
//                         icon: Icon(
//                           Icons.arrow_drop_down,
//                           color: accentGold,
//                         ),
//                         style: GoogleFonts.inter(
//                           color: neutralBlack,
//                           fontSize: 14,
//                           fontWeight: FontWeight.w600,
//                         ),
//                         items: List.generate(12, (i) {
//                           return DropdownMenuItem(
//                             value: i + 1,
//                             child: Text(_getMonthName(i + 1)),
//                           );
//                         }),
//                         onChanged: (value) {
//                           setState(
//                                 () => selectedMonth =
//                                 value ?? selectedMonth,
//                           );
//                         },
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//
//           const SizedBox(height: 12),
//
//           Container(
//             decoration: BoxDecoration(
//               border: Border.all(color: borderColor),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               child: Row(
//                 children: [
//                   Icon(
//                     Icons.calendar_today,
//                     color: primaryDark,
//                     size: 20,
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: DropdownButtonHideUnderline(
//                       child: DropdownButton<int>(
//                         value: selectedYear,
//                         isExpanded: true,
//                         icon: Icon(
//                           Icons.arrow_drop_down,
//                           color: accentGold,
//                         ),
//                         style: GoogleFonts.inter(
//                           color: neutralBlack,
//                           fontSize: 14,
//                           fontWeight: FontWeight.w600,
//                         ),
//                         items: List.generate(5, (i) {
//                           final year = DateTime.now().year - 2 + i;
//                           return DropdownMenuItem(
//                             value: year,
//                             child: Text(year.toString()),
//                           );
//                         }),
//                         onChanged: (value) {
//                           setState(
//                                 () => selectedYear =
//                                 value ?? selectedYear,
//                           );
//                         },
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//
//           const SizedBox(height: 24),
//
//           SizedBox(
//             width: double.infinity,
//             child: Container(
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [primaryDark, secondaryDark],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 borderRadius: BorderRadius.circular(12),
//                 boxShadow: [
//                   BoxShadow(
//                     color: primaryDark.withOpacity(0.4),
//                     blurRadius: 12,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: ElevatedButton(
//                 onPressed: isLoading
//                     ? null
//                     : () {
//                   print(
//                     '🚀 Navigating to EmployeeRotationResultScreen',
//                   );
//                   print('📤 Employee Data: $employeeData');
//                   print(
//                     '📅 Month: $selectedMonth, Year: $selectedYear',
//                   );
//
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) =>
//                           EmployeeRotationResultScreen(
//                             employee: employeeData!,
//                             month: selectedMonth,
//                             year: selectedYear,
//                             employeeImage: _employeeImage,
//                           ),
//                     ),
//                   );
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.transparent,
//                   shadowColor: Colors.transparent,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.visibility,
//                       color: Colors.white,
//                       size: 20,
//                     ),
//                     const SizedBox(width: 8),
//                     Text(
//                       'View My Schedule',
//                       style: GoogleFonts.inter(
//                         color: Colors.white,
//                         fontSize: 14,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildInfoCard() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: primaryDark.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: primaryDark.withOpacity(0.3)),
//       ),
//       child: Row(
//         children: [
//           Icon(Icons.info, color: primaryDark, size: 24),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Text(
//               "Select month and year to view your rotation schedule",
//               style: GoogleFonts.inter(
//                 color: primaryDark,
//                 fontSize: isDesktop ? 14 : 13,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// LinearGradient getPrimaryGradient() {
//   return LinearGradient(
//     begin: Alignment.topLeft,
//     end: Alignment.bottomRight,
//     colors: [
//       const Color(0xFF251973).withOpacity(0.95),
//       const Color(0xFF241C59).withOpacity(0.9),
//     ],
//   );
// }
//
// LinearGradient getSecondaryGradient() {
//   return LinearGradient(
//     begin: Alignment.centerLeft,
//     end: Alignment.centerRight,
//     colors: [
//       const Color(0xFF241C59).withOpacity(0.9),
//       const Color(0xFFBFA584).withOpacity(0.8),
//     ],
//   );
// }
//
// TextStyle subheadingStyle(BuildContext context, {double size = 16}) {
//   return GoogleFonts.poppins(
//     color: const Color(0xFF0D0D0D).withOpacity(0.8),
//     fontSize: size,
//     fontWeight: FontWeight.w600,
//   );
// }
//
// TextStyle bodyStyle(BuildContext context, {double size = 12, Color? color}) {
//   return GoogleFonts.inter(
//     color: color ?? const Color(0xFF0D0D0D).withOpacity(0.7),
//     fontSize: size,
//     fontWeight: FontWeight.w400,
//   );
// }
//
// class GradientCard extends StatelessWidget {
//   final Widget child;
//   final EdgeInsets? padding;
//   final EdgeInsets? margin;
//   final bool withGoldBorder;
//
//   const GradientCard({
//     super.key,
//     required this.child,
//     this.padding,
//     this.margin,
//     this.withGoldBorder = false,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: margin ?? const EdgeInsets.symmetric(vertical: 8),
//       padding: padding ?? const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//           colors: [Colors.white, const Color(0xFFFAF9FF).withOpacity(0.3)],
//         ),
//         borderRadius: BorderRadius.circular(20),
//         border: withGoldBorder
//             ? Border.all(
//           color: const Color(0xFFBFA584).withOpacity(0.3),
//           width: 1.5,
//         )
//             : null,
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0xFF0D0D0D).withOpacity(0.1),
//             blurRadius: 25,
//             offset: const Offset(0, 8),
//           ),
//           BoxShadow(
//             color: const Color(0xFFFAF9FF).withOpacity(0.2),
//             blurRadius: 15,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: child,
//     );
//   }
// }
//
// class ApiService {
//   static final Dio _dio = Dio(
//     BaseOptions(
//       baseUrl: "https://ifayacapi.theworkpc.com/api",
//       connectTimeout: const Duration(seconds: 60),
//       receiveTimeout: const Duration(seconds: 90),
//       sendTimeout: const Duration(seconds: 60),
//       headers: {
//         'Content-Type': 'application/json',
//         'Accept': 'application/json',
//       },
//       validateStatus: (status) => status! < 500,
//     ),
//   );
//
//   static Future<List<Map<String, dynamic>>> fetchEmployeeRotation(
//       String empid,
//       int year,
//       int month,
//       ) async {
//     print('-' * 40);
//     print('🔧 ApiService.fetchEmployeeRotation called');
//     print('📊 Parameters: empid=$empid, year=$year, month=$month');
//
//     try {
//       final url = '/reports/empRotationReport/$empid/$year/$month';
//       print('📡 Making request to: $url');
//
//       final response = await _dio.get(url);
//
//       print('📡 Response status code: ${response.statusCode}');
//
//       if (response.statusCode == 200) {
//         if (response.data is Map<String, dynamic>) {
//           final data = response.data as Map<String, dynamic>;
//           print('📄 Response keys: ${data.keys.toList()}');
//
//           if (data.containsKey('recordset') && data['recordset'] is List) {
//             final records = data['recordset'] as List;
//             print('✅ Found ${records.length} records in "recordset"');
//             if (records.isNotEmpty) {
//               print(
//                 '📋 First record keys: ${(records.first as Map).keys.toList()}',
//               );
//             }
//             return records.cast<Map<String, dynamic>>();
//           }
//
//           if (data.containsKey('recordsets') &&
//               data['recordsets'] is List &&
//               data['recordsets'].isNotEmpty) {
//             final recordsets = data['recordsets'] as List;
//             if (recordsets.isNotEmpty && recordsets[0] is List) {
//               final records = recordsets[0] as List;
//               print('✅ Found ${records.length} records in "recordsets[0]"');
//               if (records.isNotEmpty) {
//                 print(
//                   '📋 First record keys: ${(records.first as Map).keys.toList()}',
//                 );
//               }
//               return records.cast<Map<String, dynamic>>();
//             }
//           }
//
//           if (data.containsKey('data') && data['data'] is List) {
//             final records = data['data'] as List;
//             print('✅ Found ${records.length} records in "data"');
//             return records.cast<Map<String, dynamic>>();
//           }
//
//           print('⚠️ No recognizable array found in response');
//           return [];
//         } else if (response.data is List) {
//           print(
//             '✅ Response is direct array with ${response.data.length} items',
//           );
//           return (response.data as List).cast<Map<String, dynamic>>();
//         } else {
//           print('⚠️ Unexpected response type: ${response.data.runtimeType}');
//           return [];
//         }
//       } else {
//         print('❌ API returned error status: ${response.statusCode}');
//         return [];
//       }
//     } on DioException catch (e) {
//       print('❌ DioException: ${e.message}');
//       print('❌ DioException type: ${e.type}');
//       if (e.response != null) {
//         print('❌ Response data: ${e.response?.data}');
//         print('❌ Response status: ${e.response?.statusCode}');
//       }
//       return [];
//     } catch (e) {
//       print('❌ Unexpected error: $e');
//       print('❌ Stack trace: ${StackTrace.current}');
//       return [];
//     } finally {
//       print('-' * 40);
//     }
//   }
//
//   static Future<String> getShiftName(String shiftId) async {
//     try {
//       final response = await _dio.get('/emp/shift/Master');
//       if (response.statusCode == 200) {
//         final data = response.data;
//         if (data['recordsets'] is List && data['recordsets'].isNotEmpty) {
//           final records = data['recordsets'][0] as List;
//           for (var shift in records) {
//             if (shift['SHIFT_ID'].toString() == shiftId) {
//               return shift['SHIFT_DESC']?.toString() ?? 'Unknown Shift';
//             }
//           }
//         }
//       }
//     } catch (e) {
//       print('Error fetching shift name: $e');
//     }
//     return 'Shift $shiftId';
//   }
//
//   static Future<String> getPremisesName(String premisesId) async {
//     try {
//       final response = await _dio.get('/emp/premises');
//       if (response.statusCode == 200) {
//         final data = response.data;
//         if (data['recordsets'] is List && data['recordsets'].isNotEmpty) {
//           final records = data['recordsets'][0] as List;
//           for (var premises in records) {
//             if (premises['PREMISESID'].toString() == premisesId) {
//               return premises['PREMISESNAME']?.toString() ?? 'Unknown Premises';
//             }
//           }
//         }
//       }
//     } catch (e) {
//       print('Error fetching premises name: $e');
//     }
//     return premisesId;
//   }
// }
//
// class PDFGenerator {
//   static String _getMonthName(int month) {
//     const months = [
//       'January',
//       'February',
//       'March',
//       'April',
//       'May',
//       'June',
//       'July',
//       'August',
//       'September',
//       'October',
//       'November',
//       'December',
//     ];
//     return months[month - 1];
//   }
//
//   static Future<File> generateRotationReport(
//       Map<String, dynamic> employee,
//       List<Map<String, dynamic>> rotationData,
//       Map<String, String> shiftNames,
//       Map<String, String> premisesNames,
//       int month,
//       int year,
//       ) async {
//     final pdf = pw.Document();
//
//     final empName =
//         employee['empname'] ?? employee['EMPNAME'] ?? 'Unknown Employee';
//     final empNo = employee['empno'] ?? employee['EMPNO'] ?? 'N/A';
//     final empId =
//         employee['empid'] ?? employee['EMPID'] ?? employee['empcd'] ?? 'N/A';
//
//     final monthName = _getMonthName(month);
//
//     final font = await PdfGoogleFonts.nunitoRegular();
//     final boldFont = await PdfGoogleFonts.nunitoBold();
//
//     final logoImage = await _getLogoImage();
//
//     pdf.addPage(
//       pw.MultiPage(
//         pageFormat: PdfPageFormat.a4,
//         header: (context) => pw.Column(
//           children: [
//             pw.Row(
//               crossAxisAlignment: pw.CrossAxisAlignment.start,
//               children: [
//                 if (logoImage != null)
//                   pw.Container(
//                     width: 80,
//                     height: 80,
//                     child: pw.Image(logoImage),
//                   )
//                 else
//                   pw.Container(
//                     width: 80,
//                     height: 80,
//                     color: PdfColors.grey300,
//                     child: pw.Center(
//                       child: pw.Text('Logo', style: pw.TextStyle(fontSize: 10)),
//                     ),
//                   ),
//                 pw.SizedBox(width: 20),
//                 pw.Expanded(
//                   child: pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.end,
//                     children: [
//                       pw.Text(
//                         'Shaikh Isa Avenue',
//                         style: pw.TextStyle(font: boldFont, fontSize: 11),
//                         textAlign: pw.TextAlign.right,
//                       ),
//                       pw.Text(
//                         'Building 260, Road 330, Block 309, Manama',
//                         style: pw.TextStyle(font: font, fontSize: 10),
//                         textAlign: pw.TextAlign.right,
//                       ),
//                       pw.SizedBox(height: 4),
//                       pw.Text(
//                         'Reception: +973 17253177',
//                         style: pw.TextStyle(font: font, fontSize: 9),
//                         textAlign: pw.TextAlign.right,
//                       ),
//                       pw.Text(
//                         'Customer Service: +973 80001044 | +973 17254123',
//                         style: pw.TextStyle(font: font, fontSize: 9),
//                         textAlign: pw.TextAlign.right,
//                       ),
//                       pw.Text(
//                         'yatmain@yateemac.net',
//                         style: pw.TextStyle(
//                           font: font,
//                           fontSize: 9,
//                           color: PdfColors.blue700,
//                         ),
//                         textAlign: pw.TextAlign.right,
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             pw.SizedBox(height: 20),
//             pw.Divider(),
//             pw.SizedBox(height: 20),
//
//             pw.Center(
//               child: pw.Column(
//                 children: [
//                   pw.Text(
//                     'Employee Rotation Report',
//                     style: pw.TextStyle(font: boldFont, fontSize: 24),
//                   ),
//                   pw.SizedBox(height: 5),
//                   pw.Text(
//                     '$monthName $year',
//                     style: pw.TextStyle(font: font, fontSize: 16),
//                   ),
//                 ],
//               ),
//             ),
//             pw.SizedBox(height: 20),
//           ],
//         ),
//         footer: (context) => pw.Container(
//           alignment: pw.Alignment.centerRight,
//           margin: const pw.EdgeInsets.only(top: 20),
//           child: pw.Row(
//             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//             children: [
//               pw.Text(
//                 'Generated on: ${DateFormat('dd MMM yyyy HH:mm').format(DateTime.now())}',
//                 style: pw.TextStyle(
//                   font: font,
//                   fontSize: 8,
//                   color: PdfColors.grey600,
//                 ),
//               ),
//               pw.Text(
//                 'Page ${context.pageNumber} of ${context.pagesCount}',
//                 style: pw.TextStyle(font: font, fontSize: 10),
//               ),
//             ],
//           ),
//         ),
//         build: (context) => [
//           pw.Container(
//             margin: const pw.EdgeInsets.only(bottom: 20),
//             padding: const pw.EdgeInsets.all(15),
//             decoration: pw.BoxDecoration(
//               border: pw.Border.all(color: PdfColors.grey300),
//               borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
//             ),
//             child: pw.Row(
//               children: [
//                 pw.Container(
//                   width: 60,
//                   height: 60,
//                   decoration: pw.BoxDecoration(
//                     color: PdfColors.blue700,
//                     shape: pw.BoxShape.circle,
//                   ),
//                   child: pw.Center(
//                     child: pw.Text(
//                       empName.isNotEmpty ? empName[0].toUpperCase() : '?',
//                       style: pw.TextStyle(
//                         color: PdfColors.white,
//                         fontSize: 24,
//                         font: boldFont,
//                       ),
//                     ),
//                   ),
//                 ),
//                 pw.SizedBox(width: 16),
//                 pw.Expanded(
//                   child: pw.Column(
//                     crossAxisAlignment: pw.CrossAxisAlignment.start,
//                     children: [
//                       pw.Text(
//                         empName,
//                         style: pw.TextStyle(font: boldFont, fontSize: 18),
//                       ),
//                       pw.SizedBox(height: 4),
//                       pw.Text(
//                         'ID: $empId | Emp No: $empNo',
//                         style: pw.TextStyle(font: font, fontSize: 12),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//
//           pw.Container(
//             margin: const pw.EdgeInsets.only(bottom: 20),
//             child: pw.Row(
//               children: [
//                 pw.Expanded(
//                   child: pw.Container(
//                     padding: const pw.EdgeInsets.all(10),
//                     decoration: pw.BoxDecoration(
//                       color: PdfColors.blue50,
//                       borderRadius: const pw.BorderRadius.all(
//                         pw.Radius.circular(8),
//                       ),
//                     ),
//                     child: pw.Column(
//                       children: [
//                         pw.Text(
//                           'Total Days',
//                           style: pw.TextStyle(font: font, fontSize: 12),
//                         ),
//                         pw.Text(
//                           '${rotationData.length}',
//                           style: pw.TextStyle(font: boldFont, fontSize: 20),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 pw.SizedBox(width: 10),
//                 pw.Expanded(
//                   child: pw.Container(
//                     padding: const pw.EdgeInsets.all(10),
//                     decoration: pw.BoxDecoration(
//                       color: PdfColors.green50,
//                       borderRadius: const pw.BorderRadius.all(
//                         pw.Radius.circular(8),
//                       ),
//                     ),
//                     child: pw.Column(
//                       children: [
//                         pw.Text(
//                           'Unique Shifts',
//                           style: pw.TextStyle(font: font, fontSize: 12),
//                         ),
//                         pw.Text(
//                           '${rotationData.map((e) => e['SHIFT_ID']).toSet().length}',
//                           style: pw.TextStyle(font: boldFont, fontSize: 20),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//
//           pw.Container(
//             margin: const pw.EdgeInsets.only(bottom: 20),
//             child: pw.TableHelper.fromTextArray(
//               headers: [
//                 'Date',
//                 'Premises',
//                 'Shift',
//                 'Worked As',
//                 'SONO',
//                 'Job Name',
//               ],
//               data: rotationData.map((record) {
//                 final date = record['PUNCHDATE']?.toString() ?? '';
//                 String formattedDate = date;
//                 try {
//                   if (date.contains('T')) {
//                     final dateTime = DateTime.parse(date);
//                     formattedDate = DateFormat('dd MMM yyyy').format(dateTime);
//                   }
//                 } catch (e) {}
//
//                 final shiftId = record['SHIFT_ID']?.toString() ?? '';
//                 final premisesId = record['PREMISESID']?.toString() ?? '';
//                 final jobName = record['JOBNAME']?.toString() ?? '';
//                 final workedAs = record['WORKEDAS']?.toString() ?? '';
//                 final sono = record['SONO']?.toString() ?? '';
//
//                 return [
//                   formattedDate,
//                   premisesNames[premisesId] ?? premisesId,
//                   shiftNames[shiftId] ?? 'Shift $shiftId',
//                   workedAs.isEmpty ? '-' : workedAs,
//                   sono.isEmpty ? '-' : sono,
//                   jobName.isEmpty ? '-' : jobName,
//                 ];
//               }).toList(),
//               border: pw.TableBorder.all(color: PdfColors.grey300),
//               headerStyle: pw.TextStyle(font: boldFont, fontSize: 9),
//               cellStyle: pw.TextStyle(font: font, fontSize: 8),
//               headerDecoration: const pw.BoxDecoration(
//                 color: PdfColors.blue100,
//               ),
//               cellHeight: 25,
//               cellAlignments: {
//                 0: pw.Alignment.centerLeft,
//                 1: pw.Alignment.centerLeft,
//                 2: pw.Alignment.centerLeft,
//                 3: pw.Alignment.centerLeft,
//                 4: pw.Alignment.centerLeft,
//                 5: pw.Alignment.centerLeft,
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//
//     final directory = await getTemporaryDirectory();
//     final fileName = 'Rotation_Report_${_getMonthName(month)}_$year.pdf';
//     final filePath = '${directory.path}/$fileName';
//     final file = File(filePath);
//
//     await file.writeAsBytes(await pdf.save());
//
//     return file;
//   }
//
//   static Future<pw.ImageProvider?> _getLogoImage() async {
//     try {
//       final byteData = await rootBundle.load('assets/CompLogo.png');
//       final buffer = byteData.buffer.asUint8List();
//       return pw.MemoryImage(buffer);
//     } catch (e) {
//       print('Error loading logo: $e');
//       return null;
//     }
//   }
// }
//
// // Updated PDF Viewer using SfPdfViewer for desktop support
// class PDFViewerScreen extends StatefulWidget {
//   final String filePath;
//   final String employeeName;
//   final String employeeId;
//   final String month;
//   final int year;
//
//   const PDFViewerScreen({
//     super.key,
//     required this.filePath,
//     required this.employeeName,
//     required this.employeeId,
//     required this.month,
//     required this.year,
//   });
//
//   @override
//   State<PDFViewerScreen> createState() => _PDFViewerScreenState();
// }
//
// class _PDFViewerScreenState extends State<PDFViewerScreen> {
//   final PdfViewerController _pdfViewerController = PdfViewerController();
//   bool _isLoading = true;
//   String? _errorMessage;
//
//   // Check if running on desktop
//   bool get isDesktop =>
//       Platform.isWindows || Platform.isLinux || Platform.isMacOS;
//
//   @override
//   void initState() {
//     super.initState();
//     _validateFile();
//   }
//
//   Future<void> _validateFile() async {
//     final file = File(widget.filePath);
//     if (!await file.exists()) {
//       setState(() {
//         _errorMessage = 'PDF file not found';
//         _isLoading = false;
//       });
//       return;
//     }
//
//     final fileSize = await file.length();
//     if (fileSize == 0) {
//       setState(() {
//         _errorMessage = 'PDF file is empty';
//         _isLoading = false;
//       });
//       return;
//     }
//
//     setState(() {
//       _isLoading = false;
//     });
//     print('✅ PDF file exists, size: $fileSize bytes');
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final Color primaryDark = const Color(0xFF251973);
//     final Color secondaryDark = const Color(0xFF241C59);
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               widget.employeeName,
//               style: GoogleFonts.poppins(
//                 color: Colors.white,
//                 fontSize: isDesktop ? 16 : 14,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             Text(
//               'ID: ${widget.employeeId} - ${widget.month} ${widget.year}',
//               style: GoogleFonts.poppins(
//                 color: Colors.white.withOpacity(0.9),
//                 fontSize: isDesktop ? 13 : 12,
//                 fontWeight: FontWeight.w400,
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: primaryDark,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         actions: [
//           if (!_isLoading && _errorMessage == null)
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: IconButton(
//                 icon: const Icon(Icons.fullscreen, color: Colors.white),
//                 onPressed: () {
//                   // Handle fullscreen if needed
//                 },
//                 tooltip: 'Fullscreen',
//               ),
//             ),
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: IconButton(
//               icon: const Icon(Icons.share, color: Colors.white),
//               onPressed: () async {
//                 final file = File(widget.filePath);
//                 if (await file.exists()) {
//                   final xFile = XFile(
//                     widget.filePath,
//                     mimeType: 'application/pdf',
//                   );
//                   await Share.shareXFiles([xFile]);
//                 }
//               },
//               tooltip: 'Share PDF',
//             ),
//           ),
//         ],
//         flexibleSpace: Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [primaryDark, secondaryDark],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//       ),
//       body: _errorMessage != null
//           ? Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.error_outline, size: 64, color: Colors.red),
//             const SizedBox(height: 16),
//             Text(
//               _errorMessage!,
//               style: GoogleFonts.poppins(fontSize: 16, color: Colors.red),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton(
//               onPressed: () => Navigator.pop(context),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: primaryDark,
//               ),
//               child: Text(
//                 'Go Back',
//                 style: GoogleFonts.poppins(color: Colors.white),
//               ),
//             ),
//           ],
//         ),
//       )
//           : _isLoading
//           ? Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircularProgressIndicator(color: primaryDark),
//             const SizedBox(height: 16),
//             Text(
//               'Loading PDF...',
//               style: GoogleFonts.poppins(
//                 fontSize: 16,
//                 color: primaryDark,
//               ),
//             ),
//           ],
//         ),
//       )
//           : SfPdfViewer.file(
//         File(widget.filePath),
//         controller: _pdfViewerController,
//         enableTextSelection: true,
//         canShowScrollHead: true,
//         canShowPageLoadingIndicator: true,
//         pageSpacing: 8,
//         backgroundColor: Colors.grey[100],
//         onDocumentLoaded: (details) {
//           print('✅ PDF loaded with ${details.pageCount} pages');
//         },
//         onError: (details) {
//           print('❌ PDF Error: ${details.error}');
//           setState(() {
//             _errorMessage = 'Error loading PDF: ${details.error}';
//           });
//         },
//       ),
//     );
//   }
// }
//
// class EmployeeRotationResultScreen extends StatefulWidget {
//   final Map<String, dynamic> employee;
//   final int month;
//   final int year;
//   final Uint8List? employeeImage;
//
//   const EmployeeRotationResultScreen({
//     super.key,
//     required this.employee,
//     required this.month,
//     required this.year,
//     this.employeeImage,
//   });
//
//   @override
//   State<EmployeeRotationResultScreen> createState() =>
//       _EmployeeRotationResultScreenState();
// }
//
// class _EmployeeRotationResultScreenState
//     extends State<EmployeeRotationResultScreen> {
//   List<Map<String, dynamic>> rotationData = [];
//   bool isLoading = true;
//   bool isSharing = false;
//   bool isViewing = false;
//   Map<String, String> shiftNames = {};
//   Map<String, String> premisesNames = {};
//   Uint8List? _employeeImage;
//   bool _isLoadingImage = false;
//   String? _imageError;
//
//   final Color primaryDark = const Color(0xFF251973);
//   final Color secondaryDark = const Color(0xFF241C59);
//   final Color accentGold = const Color(0xFFBFA584);
//   final Color neutralBlack = const Color(0xFF0D0D0D);
//   final Color backgroundColor = Colors.white;
//   final Color lightSurface = const Color(0xFFFAF9FF);
//   final Color borderColor = const Color(0xFFE8E6F0);
//   final Color textSecondary = const Color(0xFF5D5B7A);
//
//   CancelToken? _cancelToken;
//
//   // Check if running on desktop
//   bool get isDesktop =>
//       Platform.isWindows || Platform.isLinux || Platform.isMacOS;
//
//   // Get responsive padding
//   double get horizontalPadding => isDesktop ? 48.0 : 16.0;
//   double get contentWidth => isDesktop ? 1400.0 : double.infinity;
//
//   @override
//   void initState() {
//     super.initState();
//     _employeeImage = widget.employeeImage;
//     if (_employeeImage == null) {
//       _loadEmployeeImage();
//     }
//     _loadRotationData();
//   }
//
//   Future<void> _loadEmployeeImage() async {
//     String? empno = widget.employee['empno']?.toString() ??
//         widget.employee['EMPNO']?.toString() ??
//         widget.employee['Empno']?.toString();
//
//     if (empno == null || empno.isEmpty) {
//       print('⚠️ No empno found for image loading');
//       return;
//     }
//
//     if (!mounted) return;
//
//     setState(() {
//       _isLoadingImage = true;
//     });
//
//     try {
//       final dio = Dio(
//         BaseOptions(
//           connectTimeout: const Duration(seconds: 3),
//           receiveTimeout: const Duration(seconds: 3),
//         ),
//       );
//
//       final imageUrl = 'https://ifayacapi.theworkpc.com/api/reports/searchEmployee/$empno';
//
//       final response = await dio.get(imageUrl);
//
//       if (!mounted) return;
//
//       if (response.statusCode == 200) {
//         if (response.data['recordsets'] != null &&
//             response.data['recordsets'].isNotEmpty &&
//             response.data['recordsets'][0].isNotEmpty) {
//
//           final employeeData = response.data['recordsets'][0][0];
//
//           if (employeeData['ImageStream'] != null) {
//             final imageStream = employeeData['ImageStream'];
//
//             if (imageStream['data'] != null && imageStream['data'] is List) {
//               final List<int> imageData = List<int>.from(imageStream['data']);
//
//               if (mounted) {
//                 setState(() {
//                   _employeeImage = Uint8List.fromList(imageData);
//                   _isLoadingImage = false;
//                   _imageError = null;
//                 });
//               }
//               return;
//             }
//           }
//         }
//
//         if (mounted) {
//           setState(() {
//             _isLoadingImage = false;
//             _imageError = 'No image available';
//           });
//         }
//       } else {
//         if (mounted) {
//           setState(() {
//             _isLoadingImage = false;
//             _imageError = 'Failed to load image';
//           });
//         }
//       }
//     } on DioException {
//       if (mounted) {
//         setState(() {
//           _isLoadingImage = false;
//           _imageError = 'Could not load image';
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _isLoadingImage = false;
//           _imageError = 'Unexpected error';
//         });
//       }
//     }
//   }
//
//   @override
//   void dispose() {
//     _cancelToken?.cancel('Widget disposed');
//     super.dispose();
//   }
//
//   Future<void> _loadRotationData() async {
//     setState(() => isLoading = true);
//
//     print('=' * 50);
//     print('🔍 EMPLOYEE ROTATION DATA LOADING STARTED');
//     print('=' * 50);
//
//     print('📋 Full employee data received:');
//     widget.employee.forEach((key, value) {
//       print('  - $key: $value (${value.runtimeType})');
//     });
//
//     String empId = '';
//
//     if (widget.employee.containsKey('empcd') &&
//         widget.employee['empcd'] != null) {
//       empId = widget.employee['empcd'].toString();
//       print('✅ Found empcd: $empId');
//     } else if (widget.employee.containsKey('EMPCD') &&
//         widget.employee['EMPCD'] != null) {
//       empId = widget.employee['EMPCD'].toString();
//       print('✅ Found EMPCD: $empId');
//     } else if (widget.employee.containsKey('empno') &&
//         widget.employee['empno'] != null) {
//       empId = widget.employee['empno'].toString();
//       print('✅ Found empno: $empId');
//     } else if (widget.employee.containsKey('EMPNO') &&
//         widget.employee['EMPNO'] != null) {
//       empId = widget.employee['EMPNO'].toString();
//       print('✅ Found EMPNO: $empId');
//     } else if (widget.employee.containsKey('empid') &&
//         widget.employee['empid'] != null) {
//       empId = widget.employee['empid'].toString();
//       print('✅ Found empid: $empId');
//     } else if (widget.employee.containsKey('EMPID') &&
//         widget.employee['EMPID'] != null) {
//       empId = widget.employee['EMPID'].toString();
//       print('✅ Found EMPID: $empId');
//     } else {
//       print('❌ No employee ID found in any format');
//     }
//
//     print('🔍 Final empId being used: "$empId"');
//     print('📅 Period: ${widget.year}-${widget.month}');
//
//     if (empId.isEmpty || empId == 'null') {
//       print('❌ Could not determine employee ID - stopping');
//       setState(() => isLoading = false);
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               'Could not determine employee ID',
//               style: GoogleFonts.inter(),
//             ),
//             backgroundColor: accentGold,
//           ),
//         );
//       }
//       return;
//     }
//
//     try {
//       final url =
//           '/reports/empRotationReport/$empId/${widget.year}/${widget.month}';
//       print('📡 Calling API: $url');
//
//       final data = await ApiService.fetchEmployeeRotation(
//         empId,
//         widget.year,
//         widget.month,
//       );
//
//       print('📊 API returned ${data.length} records');
//
//       if (data.isNotEmpty) {
//         print('✅ First record sample:');
//         data.first.forEach((key, value) {
//           print('  - $key: $value');
//         });
//       } else {
//         print('⚠️ No rotation data found');
//       }
//
//       setState(() {
//         rotationData = data;
//       });
//
//       if (data.isNotEmpty) {
//         for (var record in rotationData) {
//           final shiftId = record['SHIFT_ID']?.toString();
//           final premisesId = record['PREMISESID']?.toString();
//
//           if (shiftId != null && !shiftNames.containsKey(shiftId)) {
//             ApiService.getShiftName(shiftId).then((name) {
//               if (mounted) {
//                 setState(() {
//                   shiftNames[shiftId] = name;
//                   print('✅ Loaded shift name for $shiftId: $name');
//                 });
//               }
//             });
//           }
//
//           if (premisesId != null && !premisesNames.containsKey(premisesId)) {
//             ApiService.getPremisesName(premisesId).then((name) {
//               if (mounted) {
//                 setState(() {
//                   premisesNames[premisesId] = name;
//                   print('✅ Loaded premises name for $premisesId: $name');
//                 });
//               }
//             });
//           }
//         }
//       }
//     } catch (e) {
//       print('❌ Error loading rotation data: $e');
//       print('❌ Stack trace: ${StackTrace.current}');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               'Error loading rotation data: $e',
//               style: GoogleFonts.inter(),
//             ),
//             backgroundColor: accentGold,
//           ),
//         );
//       }
//     } finally {
//       print('=' * 50);
//       print('🔍 EMPLOYEE ROTATION DATA LOADING COMPLETED');
//       print('=' * 50);
//       if (mounted) {
//         setState(() => isLoading = false);
//       }
//     }
//   }
//
//   String _getMonthName(int month) {
//     const months = [
//       'January',
//       'February',
//       'March',
//       'April',
//       'May',
//       'June',
//       'July',
//       'August',
//       'September',
//       'October',
//       'November',
//       'December',
//     ];
//     return months[month - 1];
//   }
//
//   Future<File?> _generatePdf() async {
//     try {
//       print('📄 Generating PDF locally using rotation data');
//
//       if (rotationData.isEmpty) {
//         throw Exception('No rotation data available to generate PDF');
//       }
//
//       final pdfFile = await PDFGenerator.generateRotationReport(
//         widget.employee,
//         rotationData,
//         shiftNames,
//         premisesNames,
//         widget.month,
//         widget.year,
//       );
//
//       print('✅ PDF generated locally at: ${pdfFile.path}');
//       print('📁 File size: ${await pdfFile.length()} bytes');
//
//       return pdfFile;
//     } catch (e) {
//       print('❌ Error generating PDF: $e');
//       rethrow;
//     }
//   }
//
//   Future<void> _viewReport() async {
//     setState(() {
//       isViewing = true;
//     });
//
//     try {
//       if (!mounted) return;
//
//       showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (BuildContext context) {
//           return AlertDialog(
//             content: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 CircularProgressIndicator(color: primaryDark),
//                 const SizedBox(height: 16),
//                 Text(
//                   'Generating PDF...',
//                   style: GoogleFonts.poppins(fontSize: 14),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   'Please wait',
//                   style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
//                 ),
//               ],
//             ),
//           );
//         },
//       );
//
//       final pdfFile = await _generatePdf();
//
//       if (mounted) {
//         Navigator.pop(context);
//       }
//
//       if (pdfFile != null && mounted) {
//         final employeeId =
//             widget.employee['empcd']?.toString() ??
//                 widget.employee['EMPCD']?.toString() ??
//                 widget.employee['empid']?.toString() ??
//                 widget.employee['EMPID']?.toString() ??
//                 widget.employee['empno']?.toString() ??
//                 widget.employee['EMPNO']?.toString() ??
//                 'N/A';
//
//         final result = await Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => PDFViewerScreen(
//               filePath: pdfFile.path,
//               employeeName: widget.employee['empname'] ?? 'Employee',
//               employeeId: employeeId,
//               month: _getMonthName(widget.month),
//               year: widget.year,
//             ),
//           ),
//         );
//
//         if (result == 'error' && mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text('Error displaying PDF', style: GoogleFonts.inter()),
//               backgroundColor: Colors.red,
//             ),
//           );
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         try {
//           Navigator.pop(context);
//         } catch (_) {}
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(e.toString(), style: GoogleFonts.inter()),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 5),
//           ),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           isViewing = false;
//         });
//       }
//     }
//   }
//
//   Future<void> _shareReport() async {
//     setState(() {
//       isSharing = true;
//     });
//
//     try {
//       if (!mounted) return;
//
//       showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (BuildContext context) {
//           return AlertDialog(
//             content: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 CircularProgressIndicator(color: primaryDark),
//                 const SizedBox(height: 16),
//                 Text(
//                   'Generating PDF...',
//                   style: GoogleFonts.poppins(fontSize: 14),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   'This may take a moment',
//                   style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
//                 ),
//               ],
//             ),
//           );
//         },
//       );
//
//       final pdfFile = await _generatePdf();
//
//       if (mounted) {
//         Navigator.pop(context);
//       }
//
//       if (pdfFile != null && mounted) {
//         final xFile = XFile(
//           pdfFile.path,
//           mimeType: 'application/pdf',
//           name: pdfFile.path.split('/').last,
//         );
//
//         await Share.shareXFiles(
//           [xFile],
//           text:
//           'Employee Rotation Report - ${widget.employee['empname'] ?? 'Employee'} for ${_getMonthName(widget.month)} ${widget.year}',
//         );
//
//         print('✅ Share dialog opened');
//       }
//     } catch (e) {
//       if (mounted) {
//         try {
//           Navigator.pop(context);
//         } catch (_) {}
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(e.toString(), style: GoogleFonts.inter()),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 5),
//           ),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           isSharing = false;
//         });
//       }
//     }
//   }
//
//   LinearGradient getPrimaryGradient() {
//     return LinearGradient(
//       begin: Alignment.topLeft,
//       end: Alignment.bottomRight,
//       colors: [primaryDark.withOpacity(0.95), secondaryDark.withOpacity(0.9)],
//     );
//   }
//
//   LinearGradient getSecondaryGradient() {
//     return LinearGradient(
//       begin: Alignment.centerLeft,
//       end: Alignment.centerRight,
//       colors: [secondaryDark.withOpacity(0.9), accentGold.withOpacity(0.8)],
//     );
//   }
//
//   BoxDecoration backgroundDecoration() {
//     return BoxDecoration(
//       gradient: LinearGradient(
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//         colors: [backgroundColor, lightSurface.withOpacity(0.1)],
//       ),
//     );
//   }
//
//   TextStyle subheadingStyle({double size = 16}) {
//     return GoogleFonts.poppins(
//       color: neutralBlack.withOpacity(0.8),
//       fontSize: size,
//       fontWeight: FontWeight.w600,
//     );
//   }
//
//   TextStyle bodyStyle({double size = 12, Color? color}) {
//     return GoogleFonts.inter(
//       color: color ?? neutralBlack.withOpacity(0.7),
//       fontSize: size,
//       fontWeight: FontWeight.w400,
//     );
//   }
//
//   Widget _buildInfoChip(IconData icon, String label, Color color) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: color.withOpacity(0.3)),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 14, color: color),
//           const SizedBox(width: 4),
//           Text(
//             label,
//             style: GoogleFonts.poppins(
//               color: color,
//               fontSize: 11,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildImageWidget(double size, {required bool isCircle}) {
//     if (_isLoadingImage) {
//       return Container(
//         width: size,
//         height: size,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(isCircle ? size / 2 : 15),
//           border: Border.all(color: accentGold, width: 2),
//         ),
//         child: Center(
//           child: SizedBox(
//             width: size * 0.5,
//             height: size * 0.5,
//             child: CircularProgressIndicator(
//               color: primaryDark,
//               strokeWidth: 2,
//             ),
//           ),
//         ),
//       );
//     }
//
//     if (_employeeImage != null) {
//       return Container(
//         width: size,
//         height: size,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(isCircle ? size / 2 : 15),
//           border: Border.all(color: accentGold, width: 2),
//         ),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(isCircle ? size / 2 : 15),
//           child: Image.memory(
//             _employeeImage!,
//             fit: BoxFit.cover,
//             errorBuilder: (context, error, stackTrace) {
//               return _buildFallbackText(size);
//             },
//           ),
//         ),
//       );
//     }
//
//     return _buildFallbackContainer(size, isCircle);
//   }
//
//   Widget _buildFallbackText(double size) {
//     final empName = widget.employee['empname']?.toString() ??
//         widget.employee['EMPNAME']?.toString() ??
//         'E';
//     return Center(
//       child: Text(
//         empName.isNotEmpty ? empName[0].toUpperCase() : 'E',
//         style: GoogleFonts.poppins(
//           color: primaryDark,
//           fontSize: size * 0.4,
//           fontWeight: FontWeight.w700,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildFallbackContainer(double size, bool isCircle) {
//     final empName = widget.employee['empname']?.toString() ??
//         widget.employee['EMPNAME']?.toString() ??
//         'E';
//     return Container(
//       width: size,
//       height: size,
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(isCircle ? size / 2 : 15),
//         border: Border.all(color: accentGold, width: 2),
//       ),
//       child: Center(
//         child: Text(
//           empName.isNotEmpty ? empName[0].toUpperCase() : 'E',
//           style: GoogleFonts.poppins(
//             color: primaryDark,
//             fontSize: size * 0.4,
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final empName =
//         widget.employee['empname'] ??
//             widget.employee['EMPNAME'] ??
//             'Unknown Employee';
//
//     final empId =
//         widget.employee['empcd']?.toString() ??
//             widget.employee['EMPCD']?.toString() ??
//             widget.employee['empid']?.toString() ??
//             widget.employee['EMPID']?.toString() ??
//             widget.employee['empno']?.toString() ??
//             widget.employee['EMPNO']?.toString() ??
//             'N/A';
//
//     final isMobile = MediaQuery.of(context).size.width < 600;
//
//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: IconButton(
//           onPressed: () => Navigator.pop(context),
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//         ),
//         title: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(Icons.rotate_left, size: 28, color: Colors.white),
//             const SizedBox(width: 8),
//             Text(
//               'Rotation Report',
//               style: GoogleFonts.poppins(
//                 color: Colors.white,
//                 fontSize: isDesktop ? 24 : 20,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: IconButton(
//               onPressed: (rotationData.isEmpty || isSharing || isViewing)
//                   ? null
//                   : _shareReport,
//               icon: isSharing
//                   ? const SizedBox(
//                 width: 24,
//                 height: 24,
//                 child: CircularProgressIndicator(
//                   color: Colors.white,
//                   strokeWidth: 2,
//                 ),
//               )
//                   : const Icon(Icons.share, color: Colors.white),
//               tooltip: 'Share Report',
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.2),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Image.asset(
//                 'assets/CompLogo.png',
//                 height: isDesktop ? 50 : 40,
//                 width: isDesktop ? 50 : 40,
//                 fit: BoxFit.cover,
//               ),
//             ),
//           ),
//         ],
//         flexibleSpace: Container(
//           decoration: BoxDecoration(
//             gradient: getPrimaryGradient(),
//             boxShadow: [
//               BoxShadow(
//                 color: primaryDark.withOpacity(0.3),
//                 blurRadius: 30,
//                 offset: const Offset(0, 10),
//               ),
//             ],
//           ),
//         ),
//       ),
//       body: Container(
//         decoration: backgroundDecoration(),
//         child: SafeArea(
//           top: false,
//           child: Column(
//             children: [
//               Container(
//                 margin: EdgeInsets.all(isDesktop ? 24 : 16),
//                 padding: EdgeInsets.all(isDesktop ? 24 : 20),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topCenter,
//                     end: Alignment.bottomCenter,
//                     colors: [backgroundColor, lightSurface.withOpacity(0.3)],
//                   ),
//                   borderRadius: BorderRadius.circular(20),
//                   boxShadow: [
//                     BoxShadow(
//                       color: neutralBlack.withOpacity(0.1),
//                       blurRadius: 25,
//                       offset: const Offset(0, 8),
//                     ),
//                   ],
//                 ),
//                 child: isDesktop
//                     ? Row(
//                   children: [
//                     _buildImageWidget(80, isCircle: true),
//                     const SizedBox(width: 20),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(empName, style: subheadingStyle(size: 24)),
//                           const SizedBox(height: 8),
//                           Text(
//                             'ID: $empId',
//                             style: bodyStyle(size: 16).copyWith(
//                               color: primaryDark,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                           const SizedBox(height: 8),
//                           Text(
//                             '${_getMonthName(widget.month)} ${widget.year}',
//                             style: bodyStyle(size: 14).copyWith(
//                               color: neutralBlack.withOpacity(0.7),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(width: 24),
//                     Row(
//                       children: [
//                         ElevatedButton.icon(
//                           onPressed:
//                           (rotationData.isEmpty || isViewing || isSharing)
//                               ? null
//                               : _viewReport,
//                           icon: Icon(
//                             Icons.visibility,
//                             size: 20,
//                             color: isViewing ? Colors.grey : Colors.white,
//                           ),
//                           label: Text(
//                             isViewing ? 'Loading...' : 'View Report',
//                             style: GoogleFonts.poppins(
//                               fontSize: 14,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: primaryDark,
//                             foregroundColor: Colors.white,
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 24,
//                               vertical: 12,
//                             ),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         ElevatedButton.icon(
//                           onPressed:
//                           (rotationData.isEmpty || isSharing || isViewing)
//                               ? null
//                               : _shareReport,
//                           icon: Icon(
//                             Icons.share,
//                             size: 20,
//                             color: isSharing ? Colors.grey : Colors.white,
//                           ),
//                           label: Text(
//                             isSharing ? 'Sharing...' : 'Share Report',
//                             style: GoogleFonts.poppins(
//                               fontSize: 14,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: secondaryDark,
//                             foregroundColor: Colors.white,
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 24,
//                               vertical: 12,
//                             ),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 )
//                     : Column(
//                   children: [
//                     Row(
//                       children: [
//                         _buildImageWidget(60, isCircle: true),
//                         const SizedBox(width: 16),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(empName, style: subheadingStyle(size: 18)),
//                               const SizedBox(height: 4),
//                               Text(
//                                 'ID: $empId',
//                                 style: bodyStyle(size: 14).copyWith(
//                                   color: primaryDark,
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 '${_getMonthName(widget.month)} ${widget.year}',
//                                 style: bodyStyle(size: 13).copyWith(
//                                   color: neutralBlack.withOpacity(0.7),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 16),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: ElevatedButton.icon(
//                             onPressed:
//                             (rotationData.isEmpty || isViewing || isSharing)
//                                 ? null
//                                 : _viewReport,
//                             icon: Icon(
//                               Icons.visibility,
//                               size: 18,
//                               color: isViewing ? Colors.grey : Colors.white,
//                             ),
//                             label: Text(
//                               isViewing ? 'Loading...' : 'View Report',
//                               style: GoogleFonts.poppins(
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: primaryDark,
//                               foregroundColor: Colors.white,
//                               padding: const EdgeInsets.symmetric(vertical: 12),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: ElevatedButton.icon(
//                             onPressed:
//                             (rotationData.isEmpty || isSharing || isViewing)
//                                 ? null
//                                 : _shareReport,
//                             icon: Icon(
//                               Icons.share,
//                               size: 18,
//                               color: isSharing ? Colors.grey : Colors.white,
//                             ),
//                             label: Text(
//                               isSharing ? 'Sharing...' : 'Share Report',
//                               style: GoogleFonts.poppins(
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: secondaryDark,
//                               foregroundColor: Colors.white,
//                               padding: const EdgeInsets.symmetric(vertical: 12),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//
//               Expanded(
//                 child: isLoading
//                     ? Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       CircularProgressIndicator(color: primaryDark),
//                       const SizedBox(height: 16),
//                       Text(
//                         'Loading rotation data...',
//                         style: bodyStyle(size: 14),
//                       ),
//                     ],
//                   ),
//                 )
//                     : rotationData.isEmpty
//                     ? Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         Icons.calendar_today,
//                         size: 80,
//                         color: borderColor,
//                       ),
//                       const SizedBox(height: 16),
//                       Text(
//                         'No rotation data found',
//                         style: subheadingStyle(size: 18),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         'No schedule available for ${_getMonthName(widget.month)} ${widget.year}',
//                         style: bodyStyle(size: 14),
//                         textAlign: TextAlign.center,
//                       ),
//                     ],
//                   ),
//                 )
//                     : Padding(
//                   padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
//                   child: GridView.builder(
//                     padding: const EdgeInsets.all(16),
//                     gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                       crossAxisCount: isDesktop ? 3 : (isMobile ? 1 : 2),
//                       childAspectRatio: isDesktop ? 1.8 : 1.6,
//                       crossAxisSpacing: 16,
//                       mainAxisSpacing: 16,
//                     ),
//                     itemCount: rotationData.length,
//                     itemBuilder: (context, index) {
//                       final record = rotationData[index];
//                       final date =
//                           record['PUNCHDATE']?.toString() ?? 'Unknown Date';
//                       final shiftId = record['SHIFT_ID']?.toString() ?? '';
//                       final premisesId =
//                           record['PREMISESID']?.toString() ?? '';
//                       final jobName = record['JOBNAME']?.toString() ?? '';
//                       final workedAs = record['WORKEDAS']?.toString() ?? '';
//                       final sono = record['SONO']?.toString() ?? '';
//
//                       final shiftName =
//                           shiftNames[shiftId] ?? 'Shift $shiftId';
//                       final premisesName =
//                           premisesNames[premisesId] ?? premisesId;
//
//                       String formattedDate = date;
//                       try {
//                         if (date.contains('T')) {
//                           final dateTime = DateTime.parse(date);
//                           formattedDate = DateFormat(
//                             'dd MMM yyyy',
//                           ).format(dateTime);
//                         }
//                       } catch (e) {
//                         print('Error formatting date: $e');
//                       }
//
//                       return Container(
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             colors: [
//                               backgroundColor,
//                               lightSurface.withOpacity(0.3),
//                             ],
//                           ),
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(
//                             color: primaryDark.withOpacity(0.2),
//                           ),
//                         ),
//                         child: Padding(
//                           padding: const EdgeInsets.all(16),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(8),
//                                 decoration: BoxDecoration(
//                                   gradient: getPrimaryGradient(),
//                                   borderRadius: BorderRadius.circular(8),
//                                 ),
//                                 child: Text(
//                                   formattedDate,
//                                   style: GoogleFonts.poppins(
//                                     color: Colors.white,
//                                     fontSize: 12,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(height: 12),
//                               Expanded(
//                                 child: Wrap(
//                                   spacing: 8,
//                                   runSpacing: 8,
//                                   children: [
//                                     _buildInfoChip(
//                                       Icons.location_on,
//                                       premisesName,
//                                       primaryDark,
//                                     ),
//                                     _buildInfoChip(
//                                       Icons.schedule,
//                                       shiftName,
//                                       secondaryDark,
//                                     ),
//                                     if (workedAs.isNotEmpty)
//                                       _buildInfoChip(
//                                         Icons.work,
//                                         workedAs,
//                                         accentGold,
//                                       ),
//                                     if (sono.isNotEmpty)
//                                       _buildInfoChip(
//                                         Icons.receipt,
//                                         'SO: $sono',
//                                         const Color(0xFF9C27B0),
//                                       ),
//                                   ],
//                                 ),
//                               ),
//                               if (jobName.isNotEmpty) ...[
//                                 const SizedBox(height: 8),
//                                 Container(
//                                   padding: const EdgeInsets.all(8),
//                                   decoration: BoxDecoration(
//                                     color: primaryDark.withOpacity(0.05),
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: Row(
//                                     children: [
//                                       Icon(
//                                         Icons.business_center,
//                                         size: 16,
//                                         color: primaryDark,
//                                       ),
//                                       const SizedBox(width: 8),
//                                       Expanded(
//                                         child: Text(
//                                           jobName,
//                                           style: bodyStyle(size: 12)
//                                               .copyWith(
//                                             fontWeight: FontWeight.w600,
//                                           ),
//                                           overflow: TextOverflow.ellipsis,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
