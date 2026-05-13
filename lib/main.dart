import 'dart:io' show Platform;
import 'dart:ui';

import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:yateem_app/resposives/loginDesktop.dart';
import 'package:yateem_app/resposives/loginPageTab.dart';
import 'package:yateem_app/screens/login_page.dart';

void main() {
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    print('Flutter Error: ${details.exception}');
    print('Stack trace: ${details.stack}');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    print('Platform Error: $error');
    print('Stack trace: $stack');
    return true;
  };

  runApp(
    DevicePreview(
      // enabled: false,
      enabled: kDebugMode,
      builder: (context) => const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  bool _isMobilePlatform() {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  bool _isDesktopPlatform() {
    if (kIsWeb) return false;
    return Platform.isWindows || Platform.isMacOS || Platform.isLinux;
  }

  bool _isTablet(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final shortestSide = screenSize.shortestSide;
    return shortestSide > 600;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      useInheritedMediaQuery: true,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      // home: Shift_Rotation(employeeId: '146', employeeData: {}),
      // home: WagesAllocationPage(),
      // home: WagesPage(),
      // home: WagesInitialPopup(),
      // home: MyTeams(),
      // home: EnterpriseStaffApp(),
      // home: EmployeeRateManagementPage(),
      // home: WageAuditScreen(),
      // home: ScheduleRotationResponsive(employeeId: '172'),
      // home: ShiftRotationResponsive(employeeId: '17', employeeData: {}),
      home: Builder(
        builder: (context) {
          return _getAppropriateHomePage(context);
        },
      ),
      // home: SidebarXExampleApp(),
    );
  }

  Widget _getAppropriateHomePage(BuildContext context) {
    if (kIsWeb) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;

          if (screenWidth < 600) {
            return const LoginPage();
          } else if (screenWidth < 1200) {
            return const LoginPageTablet();
          } else {
            return const LoginPageDesktop();
          }
        },
      );
    }

    if (_isMobilePlatform()) {
      return _isTablet(context) ? const LoginPageTablet() : const LoginPage();
    }

    if (_isDesktopPlatform()) {
      return const LoginPageDesktop();
    }

    return const LoginPage();
  }
}
