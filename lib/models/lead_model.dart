import 'plan_model.dart';

class AddressModel {
  final String? apartment;
  final String street;
  final String locality;
  final String? landmark;
  final String city;
  final String state;
  final String pincode;

  AddressModel({
    this.apartment,
    required this.street,
    required this.locality,
    this.landmark,
    required this.city,
    required this.state,
    required this.pincode,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      apartment: json['apartment']?.toString(),
      street: json['street']?.toString() ?? '',
      locality: json['locality']?.toString() ?? '',
      landmark: json['landmark']?.toString(),
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      pincode: (json['pincode'] ?? json['zipCode'] ?? json['zipcode'])?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'apartment': apartment,
      'street': street,
      'locality': locality,
      'landmark': landmark,
      'city': city,
      'state': state,
      'pincode': pincode,
    };
  }

  @override
  String toString() {
    return '${apartment != null ? '$apartment, ' : ''}$street, $locality, ${landmark != null ? '$landmark, ' : ''}$city, $state - $pincode';
  }
}

class LeadModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final bool otpVerified;
  final String? planId;
  final PlanModel? plan;
  final AddressModel address;
  final double? latitude;
  final double? longitude;
  final String? assignedTo;
  final DateTime? assignedAt;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  LeadModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.otpVerified = false,
    this.planId,
    this.plan,
    required this.address,
    this.latitude,
    this.longitude,
    this.assignedTo,
    this.assignedAt,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory LeadModel.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }

    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    // Robust Extraction Logic
    String? extractId(dynamic value) {
      if (value == null) return null;
      if (value is String) return value.isEmpty ? null : value;
      if (value is Map) {
        return value['_id']?.toString() ?? value['id']?.toString();
      }
      return value.toString();
    }

    String extractName(Map<String, dynamic> json) {
      final name = json['name']?.toString();
      if (name != null && name.isNotEmpty) return name;
      
      final first = json['firstName']?.toString() ?? '';
      final last = json['lastName']?.toString() ?? '';
      if (first.isEmpty && last.isEmpty) return '';
      return '$first $last'.trim();
    }

    PlanModel? extractPlan(dynamic value) {
      if (value is Map && value.isNotEmpty) {
        try {
          return PlanModel.fromJson(Map<String, dynamic>.from(value));
        } catch (_) {
          return null;
        }
      }
      return null;
    }

    final planValue = json['planId'] ?? json['plan'] ?? json['plan_id'];

    return LeadModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: extractName(json),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      otpVerified: json['otpVerified'] == true,
      planId: extractId(planValue),
      plan: extractPlan(planValue),
      address: AddressModel.fromJson(json['address'] is Map ? json['address'] : {}),
      latitude: parseDouble(json['latitude']),
      longitude: parseDouble(json['longitude']),
      assignedTo: json['assignedTo']?.toString(),
      assignedAt: parseDate(json['assignedAt']),
      status: (json['status'] ?? 'NEW').toString(),
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'otpVerified': otpVerified,
      'planId': planId,
      'plan': plan?.toJson(),
      'address': address.toJson(),
      'latitude': latitude,
      'longitude': longitude,
      'assignedTo': assignedTo,
      'assignedAt': assignedAt?.toIso8601String(),
      'status': status,
    };
  }

  // Helper getters for compatibility with existing code
  String get planName => plan?.name ?? 'New Connection';
  String get planSpeed => plan != null ? '${plan!.speedMbps.toInt()} Mbps' : '';
  String get apartment => address.apartment ?? '';
  String get street => address.street;
  String get locality => address.locality;
  String get landmark => address.landmark ?? '';
  String get city => address.city;
  String get state => address.state;
  String get pincode => address.pincode;
}
