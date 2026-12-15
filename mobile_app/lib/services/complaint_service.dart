import '../core/constants/app_constants.dart';
import '../models/complaint_model.dart';
import 'api_client.dart';
import 'mock_data_service.dart';

/// Handles citizen complaints, private women's safety reports, drafts,
/// notifications, feedback, and the placeholder AI Civic Assistant.
class ComplaintService {
  final ApiClient apiClient;

  ComplaintService(this.apiClient);

  Future<List<ComplaintModel>> fetchMyComplaints() async {
    final res = await apiClient.get('/complaints/my/');
    if (res != null && res['results'] is List) {
      return (res['results'] as List)
          .map((e) => ComplaintModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return MockDataService.sampleComplaints();
  }

  Future<ComplaintModel> submitComplaint({
    required String category,
    required String title,
    required String description,
    required String address,
    required bool isPrivate,
    String? photoName,
  }) async {
    final res = await apiClient.post('/complaints/', {
      'category': category,
      'title': title,
      'description': description,
      'address': address,
      'is_private': isPrivate,
      'false_report_acknowledged': true,
    });
    if (res != null && res['reference'] != null) {
      return ComplaintModel.fromJson(res);
    }

    final randomDigits = DateTime.now().millisecondsSinceEpoch.toString().substring(8);
    return ComplaintModel(
      id: DateTime.now().millisecondsSinceEpoch,
      reference: isPrivate ? 'CCS-2026-WS$randomDigits' : 'CCS-2026-$randomDigits',
      category: category,
      categoryDisplay: AppCategories.labelFor(category),
      title: title,
      description: description,
      address: address,
      status: 'submitted',
      statusDisplay: 'Submitted',
      departmentName: isPrivate ? 'Women Safety Cell (Restricted)' : 'Pending Routing (Sample)',
      isPrivate: isPrivate,
      photoName: photoName,
      createdAt: DateTime.now().toIso8601String().substring(0, 10),
      progressNotes: const [
        ProgressNoteModel(
          authorName: 'System',
          note: 'Complaint submitted and queued for verification.',
          statusSnapshot: 'submitted',
          createdAt: 'Just now',
        ),
      ],
    );
  }

  Future<List<NotificationModel>> fetchNotifications() async {
    final res = await apiClient.get('/notifications/');
    if (res != null && res['results'] is List) {
      return (res['results'] as List)
          .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return MockDataService.sampleNotifications();
  }

  Future<String> askAiAssistant({required String message, required String language}) async {
    final res = await apiClient.post('/ai/assistant/chat/', {
      'message': message,
      'language': language,
    });
    if (res != null && res['reply'] != null) {
      return res['reply'] as String;
    }

    final lower = message.toLowerCase();
    if (lower.contains('women') || lower.contains('safety') || lower.contains('خواتین')) {
      return language == 'ur'
          ? 'خواتین کے تحفظ کی رپورٹس خفیہ رکھی جاتی ہیں اور عوامی چیٹ بوٹ میں ظاہر نہیں کی جاتیں۔'
          : 'Women safety reports are strictly confidential and never disclosed by the AI assistant.';
    }
    if (lower.contains('status') || lower.contains('اسٹیٹس')) {
      return language == 'ur'
          ? 'آپ کی تازہ ترین عوامی شکایت CCS-2026-00482 اس وقت Under review ہے۔'
          : 'Your latest general complaint CCS-2026-00482 is currently Under review.';
    }
    return language == 'ur'
        ? 'یہ ایک ابتدائی AI معاون (Placeholder) ہے۔ آپ اپنی شکایت کا اسٹیٹس یا طریقہ کار پوچھ سکتے ہیں۔'
        : 'Advisory AI Placeholder: Ask "How can I submit a complaint?" or "Check my complaint status".';
  }
}
