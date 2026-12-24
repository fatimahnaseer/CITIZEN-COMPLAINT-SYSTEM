import '../models/complaint_model.dart';
import '../models/user_model.dart';

/// Offline prototype data used when the Django backend is not running locally.
class MockDataService {
  static UserModel demoUser() {
    return const UserModel(
      id: 1,
      fullName: 'Ayesha Khan',
      email: 'ayesha.khan@example.pk',
      phoneNumber: '03001234567',
      role: 'citizen',
      cnicTestMasked: '35202-*******-1',
      district: 'Lahore',
      tehsil: 'Model Town',
      preferredLanguage: 'en',
      phoneVerified: true,
      privacyConsentAccepted: true,
      gpsConsentAccepted: true,
    );
  }

  static List<ComplaintModel> sampleComplaints() {
    return const [
      ComplaintModel(
        id: 1,
        reference: 'CCS-2026-00482',
        category: 'pothole',
        categoryDisplay: 'Road / pothole',
        title: 'Large pothole near Model Town Link Road',
        description: 'Deep crater causing traffic bottlenecks near C-Block signal.',
        address: 'Model Town Link Road, Block C, Lahore',
        status: 'review',
        statusDisplay: 'Under review',
        departmentName: 'Roads & Infrastructure (Sample)',
        isPrivate: false,
        createdAt: '2026-12-10',
        progressNotes: [
          ProgressNoteModel(
            authorName: 'Bilal Ahmed',
            note: 'Inspection completed; repair team requested.',
            statusSnapshot: 'review',
            createdAt: '2026-12-11',
          ),
        ],
      ),
      ComplaintModel(
        id: 2,
        reference: 'CCS-2026-00391',
        category: 'garbage',
        categoryDisplay: 'Garbage',
        title: 'Overflowing waste bin in Faisal Town',
        description: 'Uncollected garbage pile outside market lane.',
        address: 'Main Boulevard, Faisal Town, Lahore',
        status: 'assigned',
        statusDisplay: 'Assigned',
        departmentName: 'Punjab Waste Management (Sample)',
        isPrivate: false,
        createdAt: '2026-12-09',
        progressNotes: [
          ProgressNoteModel(
            authorName: 'Sanitation Supervisor',
            note: 'Assigned to Sanitation Squad B for morning clearance.',
            statusSnapshot: 'assigned',
            createdAt: '2026-12-10',
          ),
        ],
      ),
      ComplaintModel(
        id: 3,
        reference: 'CCS-2026-00310',
        category: 'water',
        categoryDisplay: 'Water leakage',
        title: 'Supply pipe leak in Johar Town',
        description: 'Clean water leaking continuously near G1 Market.',
        address: 'G1 Market, Johar Town, Lahore',
        status: 'resolved',
        statusDisplay: 'Resolved',
        departmentName: 'WASA Water & Sanitation (Sample)',
        isPrivate: false,
        createdAt: '2026-12-03',
        progressNotes: [
          ProgressNoteModel(
            authorName: 'Pipeline Response Unit',
            note: 'Pipe joint sealed and verified.',
            statusSnapshot: 'resolved',
            createdAt: '2026-12-05',
          ),
        ],
      ),
    ];
  }

  static List<ComplaintDraftModel> sampleDrafts() {
    return const [
      ComplaintDraftModel(
        id: 1,
        category: 'pothole',
        title: 'Road / pothole — Description incomplete',
        description: 'Near Park Gate 2...',
        address: 'Location not confirmed',
        updatedAt: '2026-12-14',
      ),
    ];
  }

  static List<NotificationModel> sampleNotifications() {
    return const [
      NotificationModel(
        id: 1,
        complaintReference: 'CCS-2026-00482',
        title: 'Complaint under review',
        message: 'Roads & Infrastructure (Sample) queued your report for inspection.',
        isRead: false,
        createdAt: '2026-12-11',
      ),
      NotificationModel(
        id: 2,
        complaintReference: 'CCS-2026-00391',
        title: 'Team assigned',
        message: 'Sanitation Squad B has been assigned to your Faisal Town report.',
        isRead: false,
        createdAt: '2026-12-10',
      ),
      NotificationModel(
        id: 3,
        complaintReference: 'CCS-2026-00310',
        title: 'Complaint resolved',
        message: 'Pipe leak marked resolved. You can submit feedback if needed.',
        isRead: true,
        createdAt: '2026-12-05',
      ),
    ];
  }
}
