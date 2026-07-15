class User {
  String? userId;
  String? username;
  String? phone;
  String? password;
  String? posPassword;
  bool ?isAdministrator ;
  String ?employeeId ;
  bool ? cashTrayUser;

  User(
      {this.username,
      this.phone,
      this.password,
      this.isAdministrator ,
      this.userId,
      this.employeeId,
      this.posPassword,
      this.cashTrayUser
      });

  User.fromMap(Map<String, dynamic> map) {
    userId = map['user_id'];
    employeeId = map['employee_id']["employee_id"]??"00000000-0000-0000-0000-000000000000";
    username = map['username'];
    phone = map['phone'];
    isAdministrator = map["pos_administrator"] ?? false;
    password = map['password'];
    posPassword = map['posPassword'];
    cashTrayUser = map['cashTrayUser'];
  }
}
