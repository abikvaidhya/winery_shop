UserRole getUserRoleFromJson(Map<String, dynamic> str) =>
    UserRole.fromJson(str);

Map<String, dynamic> userRoleToJson(UserRole data) => data.toJson();

class UserRole {
  var id;
  bool admin = false, staff = false, sales = false;

  UserRole({
    required this.id,
    required this.admin,
    required this.staff,
    required this.sales,
  });

  UserRole.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    admin = json['admin'];
    staff = json['staff'];
    sales = json['sales'];
  }

  Map<String, dynamic> toJson() {
    final userRole = <String, dynamic>{};
    userRole['id'] = id;
    userRole['admin'] = admin.toString();
    userRole['staff'] = staff.toString();
    userRole['sales'] = sales.toString();

    return userRole;
  }
}
