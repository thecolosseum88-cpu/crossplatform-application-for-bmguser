class JobModel {
  final String id;
  final String leadId;
  final String leadName;
  final String? technicianId;
  final String status;
  final DateTime scheduledDate;
  final String timeSlot;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  JobModel({
    required this.id,
    required this.leadId,
    required this.leadName,
    this.technicianId,
    required this.status,
    required this.scheduledDate,
    required this.timeSlot,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      id: json['_id'] ?? '',
      leadId: json['leadId'] ?? '',
      leadName: json['leadName'] ?? '',
      technicianId: json['technicianId'],
      status: json['status'] ?? 'PENDING',
      scheduledDate: DateTime.parse(json['scheduledDate']),
      timeSlot: json['timeSlot'] ?? '',
      notes: json['notes'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'technicianId': technicianId,
      'scheduledDate': scheduledDate.toIso8601String(),
      'timeSlot': timeSlot,
      'status': status,
      'notes': notes,
    };
  }
}
