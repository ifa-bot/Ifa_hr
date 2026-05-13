class Premises {
  String premisesId;
  String premisesName;
  String compCode;
  int branchId;
  double latitude;
  double longitude;
  String branchType;
  String area;
  String roadNbr;
  String blockNbr;
  String bldgNbr;
  String remarks;
  String contactPerson;
  String contactNumber;
  String flatNbr;

  Premises({
    required this.premisesId,
    required this.premisesName,
    required this.compCode,
    required this.branchId,
    required this.latitude,
    required this.longitude,
    required this.branchType,
    required this.area,
    required this.roadNbr,
    required this.blockNbr,
    required this.bldgNbr,
    required this.remarks,
    required this.contactPerson,
    required this.contactNumber,
    required this.flatNbr,
  });

  factory Premises.fromDbJson(Map<String, dynamic> json) {
    return Premises(
      premisesId: json['PREMISESID'] ?? json['premisesId'] ?? '',
      premisesName: json['PREMISESNAME'] ?? json['premisesName'] ?? '',
      compCode: json['COMP_CODE'] ?? json['compCode'] ?? '',
      branchId: json['BRANCH_ID'] ?? json['branchId'] ?? 0,
      latitude: (json['LATITUDE'] ?? json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['LONGITUDE'] ?? json['longitude'] ?? 0.0).toDouble(),
      branchType: json['BRANCH_TYPE'] ?? json['branchType'] ?? '',
      area: json['AREA'] ?? json['area'] ?? '',
      roadNbr: json['ROAD_NBR'] ?? json['roadNbr'] ?? '',
      blockNbr: json['BLOCK_NBR'] ?? json['blockNbr'] ?? '',
      bldgNbr: json['BLDG_NBR'] ?? json['bldgNbr'] ?? '',
      remarks: json['REMARKS'] ?? json['remarks'] ?? '',
      contactPerson: json['CONTACT_PERSON'] ?? json['contactPerson'] ?? '',
      contactNumber: json['CONTACT_NUMBER'] ?? json['contactNumber'] ?? '',
      flatNbr: json['FLAT_NBR'] ?? json['flatNbr'] ?? '',
    );
  }

  Map<String, dynamic> toApiJson() {
    return {
      'premisesId': premisesId,
      'premisesName': premisesName,
      'compCode': compCode,
      'branchId': branchId,
      'latitude': latitude,
      'longitude': longitude,
      'branchType': branchType,
      'area': area,
      'roadNbr': roadNbr,
      'blockNbr': blockNbr,
      'bldgNbr': bldgNbr,
      'remarks': remarks,
      'contactPerson': contactPerson,
      'contactNumber': contactNumber,
      'flatNbr': flatNbr,
    };
  }
}
