class Campaign {
  String? campaignId;
  String? name;
  String? campaignStatus;
  String? employeeAdmin;

  Campaign({
    this.name,
    this.campaignStatus,
    this.employeeAdmin,
    this.campaignId,
  });

  Campaign.fromMap(Map<String, dynamic> map) {
    campaignId = map['campaign_ID'];
    name = map['name'];
    campaignStatus = map['campaign_status'];
    employeeAdmin = map['employee_admin'];
  }
}
