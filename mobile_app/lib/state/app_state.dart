import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../models/complaint_model.dart';
import '../models/user_model.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/complaint_service.dart';
import '../services/mock_data_service.dart';

/// Application-wide state shared across all 22 citizen screens.
class AppState extends ChangeNotifier {
  final ApiClient apiClient = ApiClient();
  late final AuthService authService = AuthService(apiClient);
  late final ComplaintService complaintService = ComplaintService(apiClient);

  UserModel? currentUser = MockDataService.demoUser();
  String language = 'en';

  // Complaint 4-step submission wizard state
  String draftCategory = 'pothole';
  String draftTitle = '';
  String draftDescription = '';
  String draftPhotoName = '';
  String draftAddress = 'Model Town Link Road, Block C, Lahore';
  bool draftIsPrivate = false;

  // Lists & selected items
  List<ComplaintModel> myComplaints = MockDataService.sampleComplaints();
  List<ComplaintDraftModel> savedDrafts = MockDataService.sampleDrafts();
  List<NotificationModel> notifications = MockDataService.sampleNotifications();
  ComplaintModel? selectedComplaint = MockDataService.sampleComplaints().first;
  ComplaintModel? lastSubmittedComplaint;

  int get submittedCount => myComplaints.where((c) => c.status == 'submitted' || c.status == 'review').length;
  int get inProgressCount => myComplaints.where((c) => c.status == 'assigned' || c.status == 'progress').length;
  int get resolvedCount => myComplaints.where((c) => c.status == 'resolved').length;

  void startNewComplaint({required String categoryKey}) {
    draftCategory = categoryKey;
    draftTitle = '';
    draftDescription = '';
    draftPhotoName = '';
    draftIsPrivate = categoryKey == 'womens_safety';
    notifyListeners();
  }

  void loadDraftIntoWizard(ComplaintDraftModel draft) {
    draftCategory = draft.category;
    draftTitle = draft.title;
    draftDescription = draft.description;
    draftAddress = draft.address.isNotEmpty ? draft.address : 'Model Town, Lahore';
    draftIsPrivate = false;
    notifyListeners();
  }

  void saveCurrentAsDraft() {
    savedDrafts.insert(
      0,
      ComplaintDraftModel(
        id: DateTime.now().millisecondsSinceEpoch,
        category: draftCategory,
        title: draftTitle.isNotEmpty ? draftTitle : '${AppCategories.labelFor(draftCategory)} (Draft)',
        description: draftDescription,
        address: draftAddress,
        updatedAt: DateTime.now().toIso8601String().substring(0, 10),
      ),
    );
    notifyListeners();
  }

  void deleteDraft(int id) {
    savedDrafts.removeWhere((d) => d.id == id);
    notifyListeners();
  }

  Future<ComplaintModel> submitWizardComplaint() async {
    final created = await complaintService.submitComplaint(
      category: draftCategory,
      title: draftTitle,
      description: draftDescription,
      address: draftAddress,
      isPrivate: draftIsPrivate,
      photoName: draftPhotoName.isNotEmpty ? draftPhotoName : null,
    );
    myComplaints.insert(0, created);
    lastSubmittedComplaint = created;
    selectedComplaint = created;
    notifications.insert(
      0,
      NotificationModel(
        id: DateTime.now().millisecondsSinceEpoch,
        complaintReference: created.reference,
        title: 'Complaint ${created.reference} submitted',
        message: 'Your report has been registered with status: Submitted.',
        isRead: false,
        createdAt: created.createdAt,
      ),
    );
    notifyListeners();
    return created;
  }

  void selectComplaint(ComplaintModel complaint) {
    selectedComplaint = complaint;
    notifyListeners();
  }

  void toggleNotificationRead(int id) {
    notifications = notifications
        .map((n) => n.id == id ? n.copyWith(isRead: !n.isRead) : n)
        .toList();
    notifyListeners();
  }

  void submitFeedback({required bool resolvedConfirmed, required String comment, required bool reopen}) {
    if (selectedComplaint != null && reopen) {
      final updated = ComplaintModel(
        id: selectedComplaint!.id,
        reference: selectedComplaint!.reference,
        category: selectedComplaint!.category,
        categoryDisplay: selectedComplaint!.categoryDisplay,
        title: selectedComplaint!.title,
        description: selectedComplaint!.description,
        address: selectedComplaint!.address,
        status: 'reopened',
        statusDisplay: 'Reopened',
        departmentName: selectedComplaint!.departmentName,
        isPrivate: selectedComplaint!.isPrivate,
        createdAt: selectedComplaint!.createdAt,
        progressNotes: [
          ...selectedComplaint!.progressNotes,
          ProgressNoteModel(
            authorName: currentUser?.fullName ?? 'Citizen',
            note: 'Reopen requested: ${comment.isNotEmpty ? comment : "Issue requires follow-up."}',
            statusSnapshot: 'reopened',
            createdAt: DateTime.now().toIso8601String().substring(0, 10),
          ),
        ],
      );
      myComplaints = myComplaints.map((c) => c.id == updated.id ? updated : c).toList();
      selectedComplaint = updated;
      notifyListeners();
    }
  }

  void setLanguage(String lang) {
    language = lang;
    currentUser = currentUser?.copyWith(preferredLanguage: lang);
    notifyListeners();
  }

  void signOut() {
    apiClient.authToken = null;
    currentUser = null;
    notifyListeners();
  }
}

/// InheritedNotifier scope avoiding external state-management boilerplate.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
