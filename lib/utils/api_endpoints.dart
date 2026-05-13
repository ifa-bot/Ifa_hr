class ApiEndpoints {
  static const String baseUrl = 'https://ifayacapi.theworkpc.com/api';

  static const String searchEmployee = '/reports/searchEmp';
  static const String empAttendanceReport = '/reports/empYacAttReport';
  static const String searchRotation = '/emp/getEmpShiftRotation';
  static const String getEmployeesByDivision = '/emp/getEmployeeBaseOnDivision';
  static const String checkDuplicateRotation = '/emp/checkDuplicateRotation';
  static const String updateRotation = '/emp/UpdateempRotation';

  static const String whoAmI = '/reports/whoami';

  static const String allPremises = '/emp/premises';
  static const String premiseJobs = '/emp/getprjobso';
  static const String addPremises = '/emp/addPremises';
  static const String updatePremises = '/emp/updatePremises';
  static const String getPremisesById = '/emp/getPremisesById';

  static const String divisionMaster = '/getDivisionMaster';

  static const String headerMenu = '/emp/Menu/gethrHeaderMenu';
  static const String subMenu = '/emp/menu/getHRSubMenu';

  static const String designations = '/emp/Designation';
  static const String userAllowedDesignations = '/emp/getGroupUserAccess';
  static const String employeesByDesignation =
      '/emp/getEmployeeBaseOnDesignation';
  static const String updateDesignation = '/emp/designation/update';
  static const String addDesignation = '/emp/designation/add';
  static const String searchDesignation = '/emp/designation/search';

  static const String shifts = '/emp/shift/Master';

  static const String updateAttendance = '/updateAttendance';

  static String buildHeaderMenuUrl(String empcd) {
    return '$headerMenu/$empcd';
  }

  static String buildSubMenuUrl(String empcd, int mainMenuId) {
    return '$subMenu/$empcd/$mainMenuId';
  }

  static String buildWhoAmIUrl(String empId) {
    return '$whoAmI/$empId';
  }
}
