class StaffModel {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String department;
  final String designation;
  final DateTime joinDate;
  final bool isActive;
  final List<String> roles;
  final DateTime? createdAt;

  StaffModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.department,
    required this.designation,
    required this.joinDate,
    this.isActive = true,
    this.roles = const [],
    this.createdAt,
  });

  factory StaffModel.fromJson(Map<String, dynamic> json) {
    return StaffModel(
      id: json['_id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      department: json['department'] ?? '',
      designation: json['designation'] ?? '',
      joinDate: DateTime.parse(json['joinDate']),
      isActive: json['isActive'] ?? true,
      roles: List<String>.from(json['roles'] ?? []),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'department': department,
      'designation': designation,
      'joinDate': joinDate.toIso8601String(),
    };
  }
}
