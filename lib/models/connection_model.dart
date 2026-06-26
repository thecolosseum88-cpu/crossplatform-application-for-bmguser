import 'plan_model.dart';

class ConnectionModel {
  final String id;
  final String name;
  final String status;
  final String phone;

  final String? address;
  final String? locality;
  final String? city;
  final String? state;
  final String? pincode;

  final DateTime? connectionDate;
  final DateTime? expiryDate;
  final DateTime? createdAt;

  final PlanModel? plan;
  final String? planId;
  final String? planName;
  final double? speedMbps;
  final double? dataUsedGB;
  final double? dataTotalGB;

  const ConnectionModel({
    required this.id,
    required this.name,
    required this.status,
    required this.phone,
    this.address,
    this.locality,
    this.city,
    this.state,
    this.pincode,
    this.connectionDate,
    this.expiryDate,
    this.createdAt,
    this.plan,
    this.planId,
    this.planName,
    this.speedMbps,
    this.dataUsedGB,
    this.dataTotalGB,
  });

  // =========================
  // HELPERS
  // =========================

  static String? _str(dynamic v) => v == null
      ? null
      : v.toString().trim().isEmpty
      ? null
      : v.toString();

  static DateTime? _date(dynamic v) =>
      v == null ? null : DateTime.tryParse(v.toString());

  static double? _double(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  // =========================
  // FACTORY
  // =========================

  factory ConnectionModel.fromJson(Map<String, dynamic> json) {
    // -----------------------
    // CUSTOMER DATA
    // -----------------------
    final customer = json['customerId'] as Map<String, dynamic>?;

    final name = _str(customer?['name']) ?? 'Unknown';
    final phone = _str(customer?['phone']) ?? '';

    // -----------------------
    // ADDRESS
    // -----------------------
    final addr = json['address'] as Map<String, dynamic>?;

    final addressParts = [
      _str(addr?['apartment']),
      _str(addr?['street']),
      _str(addr?['landmark']),
    ].where((e) => e != null).join(', ');

    final locality = _str(addr?['locality']);
    final city = _str(addr?['city']);
    final state = _str(addr?['state']);
    final pincode = _str(addr?['pincode']);

    // -----------------------
    // SUBSCRIPTION / PLAN
    // -----------------------
    final subscription = json['subscription'] as Map<String, dynamic>?;

    PlanModel? plan;
    String? planId;
    String? planName;

    if (subscription != null) {
      final planObj = subscription['planId'];

      if (planObj is Map<String, dynamic>) {
        planId = _str(planObj['_id']);
        planName = _str(planObj['name']) ?? 
                   _str(planObj['planName']) ?? 
                   _str(planObj['title']);

        try {
          plan = PlanModel.fromJson(planObj);
        } catch (_) {}
      }

      // fallback
      planName ??= 'Active Plan';
    }

    // -----------------------
    // FINAL MODEL
    // -----------------------
    return ConnectionModel(
      id: _str(json['_id']) ?? '',
      name: name,
      phone: phone,
      status: _str(json['status']) ?? 'UNKNOWN',

      address: addressParts.isEmpty ? null : addressParts,
      locality: locality,
      city: city,
      state: state,
      pincode: pincode,

      connectionDate: _date(subscription?['startDate']),
      expiryDate: _date(subscription?['endDate']) ?? _date(json['expiryDate']),
      createdAt: _date(json['createdAt']),

      plan: plan,
      planId: planId,
      planName: planName,
      speedMbps: _double(subscription?['speedMbps']) ?? _double(plan?.speedMbps),
      dataUsedGB: _double(json['dataUsedGB']),
      dataTotalGB: _double(json['dataTotalGB']),
    );
  }

  // =========================
  // UTIL
  // =========================

  String get displayAddress {
    final parts = [
      if (address != null) address!,
      if (locality != null) locality!,
      if (city != null) city!,
      if (state != null) state!,
    ];

    return parts.isNotEmpty ? parts.join(', ') : 'No address available';
  }
}
