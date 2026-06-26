class IssueSubcategory {
  final String id;
  final String name;

  IssueSubcategory({required this.id, required this.name});

  factory IssueSubcategory.fromJson(Map<String, dynamic> json) => IssueSubcategory(
        id: json['_id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
      );
}

class IssueCategory {
  final String id;
  final String name;
  final List<IssueSubcategory> subcategories;

  IssueCategory({required this.id, required this.name, required this.subcategories});

  factory IssueCategory.fromJson(Map<String, dynamic> json) => IssueCategory(
        id: json['_id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        subcategories: (json['subcategories'] as List? ?? [])
            .map((s) => IssueSubcategory.fromJson(s as Map<String, dynamic>))
            .toList(),
      );
}

class TicketModel {
  final String id;
  final String title;
  final String description;
  final String status;
  final dynamic category;    // can be Map (populated) or String (id)
  final dynamic subcategory; // can be Map (populated) or String (id)
  final String? priority;
  final String? userId;   // owner of this ticket
  final DateTime? createdAt;
  final DateTime? updatedAt;

  TicketModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    this.category,
    this.subcategory,
    this.priority,
    this.userId,
    this.createdAt,
    this.updatedAt,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    final body = json['data'] is Map ? json['data'] as Map<String, dynamic> : json;
    return TicketModel(
      id: body['_id']?.toString() ?? body['id']?.toString() ?? '',
      title: body['title']?.toString() ??
          body['subject']?.toString() ??
          body['description']?.toString() ??
          'Support Ticket',
      description: body['description']?.toString() ?? body['message']?.toString() ?? '',
      status: body['status']?.toString() ?? 'open',
      category: body['category'],
      subcategory: body['subcategory'],
      priority: body['priority']?.toString(),
      // Backend may return user as populated object or just an ID string
      userId: (body['user'] is Map ? body['user']['_id']?.toString() : body['user']?.toString())
          ?? body['userId']?.toString()
          ?? body['createdBy']?.toString(),
      createdAt: body['createdAt'] != null ? DateTime.tryParse(body['createdAt'].toString()) : null,
      updatedAt: body['updatedAt'] != null ? DateTime.tryParse(body['updatedAt'].toString()) : null,
    );
  }

  String getCategoryName(List<IssueCategory> categories) {
    if (category is Map && category['name'] != null) return category['name'];
    if (category is String) {
      final found = categories.where((c) => c.id == category).firstOrNull;
      if (found != null) return found.name;
    }
    return 'General';
  }

  String getSubcategoryName(List<IssueCategory> categories) {
    if (subcategory is Map && subcategory['name'] != null) return subcategory['name'];
    if (subcategory is String) {
      for (final cat in categories) {
        final found = cat.subcategories.where((s) => s.id == subcategory).firstOrNull;
        if (found != null) return found.name;
      }
    }
    return '';
  }

  String get shortId => id.length >= 8 ? '#${id.substring(0, 8)}' : '#$id';

  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'open':
      case 'new':
        return 'Open';
      case 'in-progress':
      case 'in_progress':
      case 'inprogress':
        return 'In Progress';
      case 'resolved':
        return 'Resolved';
      case 'closed':
        return 'Closed';
      default:
        return status;
    }
  }
}

class TicketStatusDetail {
  final String status;
  final String? message;
  final String? assignedTo;

  TicketStatusDetail({required this.status, this.message, this.assignedTo});

  factory TicketStatusDetail.fromJson(Map<String, dynamic> json) => TicketStatusDetail(
        status: json['status']?.toString() ?? '',
        message: json['message']?.toString(),
        assignedTo: json['assignedTo']?.toString(),
      );
}
