# NeeLedger Frontend (BlockZen Carbon Registry System)

Cross-platform Flutter app for managing carbon credit projects, evidence verification with AI, and credit marketplace/wallet. Built for mobile-first experience (Android/iOS/web/desktop), constrained to ~420px width on larger screens.

![Logo](assets/images/logo.png)

## ✨ Features

| Feature | Description |
|---------|-------------|
| **Projects** | Create/track carbon projects (name, status, credits, progress, location, evidence). Supabase-backed. |
| **Evidence Upload** | Images/PDFs via camera/gallery/file_picker. YOLOv8 ML object detection, upload to Firebase/Supabase Storage. |
| **AI Analysis** | tflite_flutter loads `yolov8n.tflite` for detections. Mock XAI reports (configurable endpoint). |
| **Marketplace** | Buy/sell carbon credits, transaction history. |
| **Wallet/Buffer Pool** | Credit balance, buffer management. |
| **Auth** | Email/password via Firebase Auth + Supabase. |
| **Dashboard** | Overview, recent transactions, your projects. |
| **Maps** | flutter_map + geolocator for project locations. |
| **Debug Tools** | DebugUploadsScreen for upload status/PDF metadata. |

User flow: Welcome → Login/Signup → KYC/Payment → Dashboard → Projects/Market/Profile.

## 🛠 Tech Stack

### Core
- **Flutter**: Multi-platform (Dart SDK >=3.9.0)
- **State Mgmt**: Provider (ChangeNotifierProvider for User/Project/Evidence/Transaction/etc.)

### Backend
- **Firebase**: Auth/Firestore/Storage (`blockzen-carbon-registry`)
- **Supabase**: Auth/DB/Storage (URL: `https://qxrrnshyswsxznuydyfg.supabase.co`)

### ML/UI/Utils
```
tflite_flutter: ^0.11.0  # YOLOv8 detections
image_picker: ^0.8.7     # Camera/gallery
geolocator: ^9.0.2       # Location
flutter_map: ^8.1.1      # Maps (OpenStreetMap)
file_picker: ^8.0.7      # PDFs
provider: ^6.0.5
google_fonts: ^6.1.0
webview_flutter: ^4.0.7
supabase_flutter: ^2.12.2
firebase_core/auth/firestore/storage: latest
```

Full `pubspec.yaml` [here](pubspec.yaml). Assets: `assets/images/logo.png`, `assets/models/yolov8n.tflite` (add for ML).

## 🏗 Architecture

```
main.dart
├── MultiProvider (UserProvider, ProjectProvider, EvidenceProvider, etc.)
│   └── Providers (ChangeNotifier)
│       ├── listen/add/watchListenable → UI rebuilds
│       └── Services (ai_service, firebase_service)
│           ├── FirebaseFirestore/Storage/SupabaseClient
│           └── Models (Project.fromJson/toJson)
└── MaterialApp (dark theme, routes: / → Welcome → Auth → Dashboard)
    ├── Screens (DashboardScreen, ProjectsScreen, MarketScreen...)
    └── Widgets (CustomButton, StatusBadge, TransactionItem...)
```

**Data Flow Example** (Evidence Upload):
1. DebugUploadsScreen → EvidenceProvider.uploadEvidence()
2. Provider → ai_service.detectObjects(bytes) → YOLO detections
3. Upload to `evidence/${fileName}` (FirebaseStorage or Supabase bucket)
4. Firestore/Supabase doc: {id, detections, url, timestamp}
5. Optional: generateXAIReport() → http to XAI endpoint (configurable).

**Providers Key Methods**:
- `EvidenceProvider`: loadTFLiteModel, detectObjects, uploadEvidence (web/mobile)
- `ProjectProvider`: _listenToProjects (Supabase realtime), fetchUserProjects
- `TransactionProvider`: buyCredits(n), sellCredits(n), addSampleTransactions()

## 🚀 Quick Start

```bash
git clone <repo>
cd front
flutter pub get
flutter run
```

- **Web**: `flutter run -d chrome`
- **Android**: Connect device/emulator, `flutter run`
- **iOS**: `open ios/Runner.xcworkspace`, Xcode build.

App starts at WelcomeScreen → skips onboarding → Login → Dashboard.

## 🔧 Detailed Setup

### 1. Flutter SDK
```bash
flutter doctor  # Fix issues
flutter pub get
```

### 2. Firebase
- Download `google-services.json` (Android: `android/app/`) & `GoogleService-Info.plist` (iOS).
- Keys hardcoded in `lib/firebase_options.dart` (project: `blockzen-carbon-registry`).
- Enable Auth/Firestore/Storage in [Firebase Console](https://console.firebase.google.com/project/blockzen-carbon-registry).

### 3. Supabase
- URL/anonKey hardcoded in `main.dart`.
- Run schemas:
  ```sql
  -- Supabase SQL Editor
  --@ create-database-schema.sql
  --@ supabase_documents_schema.sql
  ```
- Buckets: `documents`, `evidence`. RLS enabled (user_id filter).

### 4. Platform Permissions
**Android** (`android/app/src/main/AndroidManifest.xml`):
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
```

**iOS** (`ios/Runner/Info.plist`):
```xml
<key>NSCameraUsageDescription</key>
<string>Camera for evidence</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>Location for projects</string>
```

### 5. ML Model
Add `assets/models/yolov8n.tflite` (download YOLOv8 nano). Update `pubspec.yaml`:
```
flutter:
  assets:
    - assets/models/yolov8n.tflite
```

## 📱 Building

| Platform | Command |
|----------|---------|
| **Web** | `flutter build web --web-renderer canvaskit` |
| **Android APK** | `flutter build apk --release` |
| **Android AAB** | `flutter build appbundle` |
| **iOS** | `flutter build ios --release` (Xcode archive) |
| **Desktop** | `flutter build linux/macOS/windows` |

Output: `build/web`, `build/app/outputs/flutter-apk/app-release.apk`, etc.

## ☁️ Backend Configuration

### Firebase Rules (Firestore/Storage)
```javascript
// Firestore
rules_version = '2';
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} { allow read, write: if request.auth != null && request.auth.uid == userId; }
    match /projects/{projectId} { allow read, write: if request.auth != null; }
    match /evidence/{doc} { allow read, write: if request.auth != null; }
  }
}
// Storage
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /evidence/{allPaths=**} { allow read, write: if request.auth != null; }
  }
}
```

### Supabase
- Test connection: `test-supabase-connection.js`
- Schemas: `create-database-schema.sql` (tables: projects, users, evidence, transactions, documents)
- RLS: User-owned rows only.

## 💻 Development Workflow

### Hot Reload
```bash
flutter run --hot  # Auto-reload on save
```

### Adding Screens
1. Create `lib/screens/new_screen.dart` (Stateless/StatefulWidget).
2. Add route in `main.dart`: `NewScreen.routeName: (ctx) => NewScreen(),`
3. Use providers: `Provider.of<ProjectProvider>(context).fetchUserProjects()`
4. Navigate: `Navigator.pushNamed(context, NewScreen.routeName)`

### Testing ML
```dart
// In EvidenceProvider
final detections = await _aiService.detectObjects(imageBytes);
// Expect: List<Detection> { class, confidence, bbox }
```

### Linting/Analyze
```bash
flutter analyze
flutter format .
```

### Debug
- `DebugUploadsScreen` for upload logs/errors.
- Console: `debugPrint('Evidence uploaded')`

## 🧪 Testing

```bash
flutter test  # widget_test.dart, dashboard_screen_test.dart
```

Add more: `flutter test --machine > test.json`

## 🔍 Known Issues / TODOs

- Hardcoded backend keys → Use .env (flutter_dotenv).
- XAI reports mocked → Set `xaiApiUrl` in evidence_provider.dart.
- Real-time: Expand Supabase listeners.
- Perf: Pagination for long lists (projects/transactions).
- From TODO.md: tflite_flutter update, lint fixes.
- See [ENHANCEMENT_PLAN.md](ENHANCEMENT_PLAN.md), [SUPABASE_INTEGRATION_GUIDE.md](SUPABASE_INTEGRATION_GUIDE.md).

## 🤝 Contributing

1. Fork → Branch (`feat/xxx`)
2. `flutter pub get`
3. Code → `flutter analyze && flutter test`
4. Commit → PR to main.

Style: Dart flutter_lints, dark theme consistent (AppColors from constants.dart).

## License
MIT (add if needed).

---
Built for BlockZen Carbon Registry. Questions? Check TODO_flow.md or open issue.
