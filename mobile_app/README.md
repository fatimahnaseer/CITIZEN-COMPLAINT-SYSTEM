# Citizen Mobile App (`mobile_app/`)

Flutter & Dart citizen application implementing all **22 approved Figma screens** with reusable components, form validation, multi-step wizards, and REST API integration.

## Structure
- `lib/core/` — Theme tokens, constants, named routes, form validators.
- `lib/models/` — Dart data models (`UserModel`, `ComplaintModel`, `DraftModel`, `NotificationModel`).
- `lib/services/` — REST HTTP client (`api_client.dart`), `auth_service.dart`, `complaint_service.dart`, and offline mock fallback (`mock_data_service.dart`).
- `lib/state/` — `AppState` (`ChangeNotifier`) managing authentication, wizards, complaints, drafts, and notifications.
- `lib/widgets/` — Reusable UI components (`PunjabBottomNav`, `StepProgressHeader`, `StatusBadge`, `ComplaintCard`, `PrototypeNoticeBanner`).
- `lib/screens/` — All 22 individual citizen screen files.

## Setup & Run
```bash
cd mobile_app
flutter pub get
flutter run
```
- **Android Emulator:** Backend URL defaults to `http://10.0.2.2:8000/api` (edit `ApiConstants.baseUrl` in `lib/core/constants/app_constants.dart` for physical devices or iOS).
- **Offline Demo Mode:** If Django is not running, the app automatically falls back to realistic sample Punjab data and demo OTP `123456`.
