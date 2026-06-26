class PermissionModel {
  final String id;
  final String name;
  final String description;
  final String code;
  final DateTime? createdAt;

  PermissionModel({
    required this.id,
    required this.name,
    required this.description,
    required this.code,
    this.createdAt,
  });

  factory PermissionModel.fromJson(Map<String, dynamic> json) {
    return PermissionModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      code: json['code'] ?? '',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'code': code,
    };
  }
}

class RoleModel {
  final String id;
  final String name;
  final String description;
  final List<String> permissions;
  final DateTime? createdAt;

  RoleModel({
    required this.id,
    required this.name,
    required this.description,
    this.permissions = const [],
    this.createdAt,
  });

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    return RoleModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      permissions: List<String>.from(json['permissions'] ?? []),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'permissions': permissions,
    };
  }
}
