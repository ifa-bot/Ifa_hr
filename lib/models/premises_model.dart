class PremisesJob {
  String premisesId;
  int branchId;
  String projectId;
  String soNo;
  String jobName;

  PremisesJob({
    required this.premisesId,
    required this.branchId,
    required this.projectId,
    required this.soNo,
    required this.jobName,
  });

  factory PremisesJob.fromDbJson(Map<String, dynamic> json) {
    return PremisesJob(
      premisesId: json['PREMISESID'] ?? json['premisesId'] ?? '',
      branchId: json['Branch_Id'] ?? json['branchId'] ?? json['BRANCH_ID'] ?? 0,
      projectId:
          json['ProjectId'] ?? json['projectId'] ?? json['PROJECTID'] ?? '',
      soNo: json['Sono'] ?? json['soNo'] ?? json['SONO'] ?? '',
      jobName: json['Jobname'] ?? json['jobName'] ?? json['JOBNAME'] ?? '',
    );
  }

  Map<String, dynamic> toApiJson() {
    return {
      'premisesId': premisesId,
      'branchId': branchId,
      'projectId': projectId,
      'soNo': soNo,
      'jobName': jobName,
    };
  }

  Map<String, dynamic> toSearchParams() {
    return {'branchId': branchId, 'projectId': projectId, 'soNo': soNo};
  }
}
