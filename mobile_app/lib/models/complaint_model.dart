/// Complaint, progress note, draft, and notification models.
class ProgressNoteModel {
  final String authorName;
  final String note;
  final String statusSnapshot;
  final String createdAt;

  const ProgressNoteModel({
    required this.authorName,
    required this.note,
    required this.statusSnapshot,
    required this.createdAt,
  });

  factory ProgressNoteModel.fromJson(Map<String, dynamic> json) {
    return ProgressNoteModel(
      authorName: json['author_name'] ?? 'Department Staff',
      note: json['note'] ?? '',
      statusSnapshot: json['status_snapshot'] ?? '',
      createdAt: (json['created_at'] ?? '').toString(),
    );
  }
}

class ComplaintModel {
  final int id;
  final String reference;
  final String category;
  final String categoryDisplay;
  final String title;
  final String description;
  final String address;
  final String status;
  final String statusDisplay;
  final String departmentName;
  final bool isPrivate;
  final String? photoName;
  final String createdAt;
  final List<ProgressNoteModel> progressNotes;

  const ComplaintModel({
    required this.id,
    required this.reference,
    required this.category,
    required this.categoryDisplay,
    required this.title,
    required this.description,
    required this.address,
    required this.status,
    required this.statusDisplay,
    required this.departmentName,
    required this.isPrivate,
    this.photoName,
    required this.createdAt,
    required this.progressNotes,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    final rawNotes = (json['progress_notes'] as List<dynamic>? ?? []);
    return ComplaintModel(
      id: json['id'] ?? 0,
      reference: json['reference'] ?? 'CCS-2026-00000',
      category: json['category'] ?? 'pothole',
      categoryDisplay: json['category_display'] ?? 'Road / pothole',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      address: json['address'] ?? '',
      status: json['status'] ?? 'submitted',
      statusDisplay: json['status_display'] ?? 'Submitted',
      departmentName: json['department_name'] ?? 'Pending Assignment',
      isPrivate: json['is_private'] ?? false,
      createdAt: (json['created_at'] ?? '').toString(),
      progressNotes: rawNotes
          .map((e) => ProgressNoteModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class ComplaintDraftModel {
  final int id;
  final String category;
  final String title;
  final String description;
  final String address;
  final String updatedAt;

  const ComplaintDraftModel({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.address,
    required this.updatedAt,
  });

  factory ComplaintDraftModel.fromJson(Map<String, dynamic> json) {
    return ComplaintDraftModel(
      id: json['id'] ?? 0,
      category: json['category'] ?? 'pothole',
      title: json['title'] ?? 'Untitled Draft',
      description: json['description'] ?? '',
      address: json['address'] ?? '',
      updatedAt: (json['updated_at'] ?? '').toString(),
    );
  }
}

class NotificationModel {
  final int id;
  final String? complaintReference;
  final String title;
  final String message;
  final bool isRead;
  final String createdAt;

  const NotificationModel({
    required this.id,
    this.complaintReference,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      complaintReference: complaintReference,
      title: title,
      message: message,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? 0,
      complaintReference: json['complaint_reference'],
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      isRead: json['is_read'] ?? false,
      createdAt: (json['created_at'] ?? '').toString(),
    );
  }
}
