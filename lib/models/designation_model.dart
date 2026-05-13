class Designation {
  int designationId;
  String designationCd;
  String name;
  int sequence;
  bool active;
  String createUser;
  DateTime? createDt;
  String editUser;
  DateTime? editDt;
  double rate;

  Designation({
    required this.designationId,
    required this.designationCd,
    required this.name,
    required this.sequence,
    required this.active,
    required this.createUser,
    this.createDt,
    required this.editUser,
    this.editDt,
    required this.rate,
  });

  factory Designation.fromDbJson(Map<String, dynamic> json) {
    return Designation(
      designationId: json['DESIGNATION_ID'] ?? json['designationId'] ?? 0,
      designationCd: json['DESIGNATION_CD'] ?? json['designationCd'] ?? '',
      name: json['NAME'] ?? json['name'] ?? '',
      sequence:
          json['SEQUENCE'] ?? json['sequence'] ?? 0, // Default to 0 if null
      active: (json['ACTIVE'] ?? json['active'] ?? 0) == 1,
      createUser: json['CREATEUSER'] ?? json['createUser'] ?? '',
      createDt: json['CREATEDT'] != null
          ? DateTime.tryParse(json['CREATEDT'].toString())
          : null,
      editUser: json['EDITUSER'] ?? json['editUser'] ?? '',
      editDt: json['EDITDT'] != null
          ? DateTime.tryParse(json['EDITDT'].toString())
          : null,
      rate: (json['Rate'] ?? json['rate'] ?? 0.0).toDouble(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'DESIGNATION_ID': designationId,
      'DESIGNATION_CD': designationCd,
      'NAME': name,
      'SEQUENCE': sequence,
      'ACTIVE': active ? 1 : 0,
      'CREATEUSER': createUser,
      'CREATEDT': createDt?.toIso8601String(),
      'EDITUSER': editUser,
      'EDITDT': editDt?.toIso8601String(),
      'Rate': rate,
    };
  }
}
