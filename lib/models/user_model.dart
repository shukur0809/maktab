class UserModel {
  final String id;
  final String firstName;
  final String lastName;
  final String? middleName;
  final String phone;
  final String role;
  final String status;
  final String? username;
  final String? branchId;
  final String? branchName;
  final DateTime? lastLoginAt;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.middleName,
    required this.phone,
    required this.role,
    required this.status,
    this.username,
    this.branchId,
    this.branchName,
    this.lastLoginAt,
  });

  String get fullName => '$firstName $lastName ${middleName ?? ''}'.trim();

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      middleName: json['middle_name'] as String?,
      phone: json['phone'] as String,
      role: json['role'] as String,
      status: json['status'] as String,
      username: json['username'] as String?,
      branchId: json['branch_id'] as String?,
      branchName: json['branch_name'] as String?,
      lastLoginAt: json['last_login_at'] != null 
        ? DateTime.parse(json['last_login_at'] as String) 
        : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'middle_name': middleName,
      'phone': phone,
      'role': role,
      'status': status,
      'username': username,
      'branch_id': branchId,
    };
  }

  UserModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? middleName,
    String? phone,
    String? role,
    String? status,
    String? username,
    String? branchId,
    String? branchName,
    DateTime? lastLoginAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      middleName: middleName ?? this.middleName,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      status: status ?? this.status,
      username: username ?? this.username,
      branchId: branchId ?? this.branchId,
      branchName: branchName ?? this.branchName,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}