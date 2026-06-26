class PlanModel {
  final String id;
  final String name;
  final double amount;
  final int durationDays;
  final double speedMbps;
  final bool unlimitedCalls;
  final bool iftv;
  final int dataLimitGB;
  final List<String> ottProviders;
  final bool freeRouterInstallation;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PlanModel({
    required this.id,
    required this.name,
    required this.amount,
    required this.durationDays,
    required this.speedMbps,
    this.unlimitedCalls = false,
    this.iftv = false,
    this.dataLimitGB = 0,
    this.ottProviders = const [],
    this.freeRouterInstallation = false,
    this.createdAt,
    this.updatedAt,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    print('DEBUG: Parsing PlanModel from: $json');
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) {
        return double.tryParse(value.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
      }
      return 0.0;
    }

    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      if (value is String) {
        return int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      }
      return 0;
    }

    return PlanModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: (json['name'] ?? json['plan_name'] ?? json['title'] ?? json['planTitle'] ?? '').toString(),
      amount: parseDouble(json['amount'] ?? json['pricing'] ?? json['price']),
      durationDays: parseInt(json['durationDays'] ?? json['duration'] ?? json['validity']),
      speedMbps: parseDouble(json['speedMbps'] ?? json['bandwidth'] ?? json['speed']),
      unlimitedCalls: json['unlimitedCalls'] == true,
      iftv: json['iftv'] == true,
      dataLimitGB: parseInt(json['dataLimitGB']),
      ottProviders: (json['ottProviders'] is List)
          ? List<String>.from(json['ottProviders'].map((e) => e.toString()))
          : [],
      freeRouterInstallation: json['freeRouterInstallation'] == true,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'amount': amount,
      'durationDays': durationDays,
      'speedMbps': speedMbps,
      'unlimitedCalls': unlimitedCalls,
      'iftv': iftv,
      'dataLimitGB': dataLimitGB,
      'ottProviders': ottProviders,
      'freeRouterInstallation': freeRouterInstallation,
    };
  }
}
