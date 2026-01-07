# TaskFlow - Production-Ready To-Do App

A beautiful, production-ready Flutter To-Do application featuring **glassmorphism UI**, **bilingual support** (English/Arabic), **dark/light themes**, **notifications**, and **analytics dashboard**.

## Features

### 🎨 Modern UI/UX
- **Glassmorphism design** with blurred, semi-transparent cards
- **Gradient backgrounds** and smooth animations
- **Responsive layout** for mobile, tablet, and desktop
- **Pull-to-refresh** and swipe actions
- **Arabic/RTL layout support**

### ✅ Task Management
- Create, edit, delete tasks
- Priority levels (High/Medium/Low)
- Categories (Personal/Work/Shopping/Health)
- Due dates and reminders
- Filter by status (All/Active/Completed)
- Sort by date, priority, or title
- Search functionality

### 🔔 Notifications
- Local notifications for task reminders
- Configurable reminder times (10/30/60 min before)
- Snooze functionality
- Global mute controls
- Per-task notification settings

### 📊 Analytics & Reports
- Dashboard with summary metrics
- Completion rate tracking
- Tasks by priority/category charts
- Activity log timeline
- CSV export functionality

### 🌐 Localization
- English (default)
- Arabic with full RTL support
- Persistent language preference

### 🎭 Theming
- Light and Dark modes
- System theme detection
- Persistent theme preference

## Tech Stack

| Component | Technology |
|-----------|------------|
| Framework | Flutter 3+ with null safety |
| State Management | Riverpod |
| Navigation | go_router |
| Local Storage | Hive + SharedPreferences |
| Notifications | flutter_local_notifications |
| Charts | fl_chart |
| Typography | Google Fonts (Cairo) |

## Architecture

The app follows a **clean architecture** pattern with clear separation of concerns:

```
lib/
├── main.dart
├── core/
│   ├── theme/          # App themes and glassmorphism
│   ├── router/         # Navigation configuration
│   ├── layout/         # Responsive layout utilities
│   └── services/       # Notification service
├── data/
│   ├── models/         # Task, TaskActivity models
│   └── repositories/   # Data access layer
├── features/
│   ├── tasks/          # Task list, detail, CRUD
│   ├── settings/       # Theme/language preferences
│   ├── notifications_manager/
│   └── analytics/      # Dashboard and reports
└── l10n/               # Localization files (ARB)
```

## Getting Started

### Prerequisites
- Flutter SDK 3.10.0 or higher
- Dart SDK 3.0.0 or higher

### Installation

1. Clone the repository or navigate to the project:
```bash
cd todo_app_with_glassmorphism
```

2. Install dependencies:
```bash
flutter pub get
```

3. Generate localization files:
```bash
flutter gen-l10n
```

### Running the App

#### Web
```bash
flutter run -d chrome
```

#### Windows Desktop
```bash
flutter run -d windows
```

#### Android
```bash
flutter run -d <android-device-id>
```

#### iOS (requires macOS)
```bash
flutter run -d <ios-device-id>
```

## Platform-Specific Notes

### Android
- Minimum SDK: 21 (Android 5.0)
- Notification permissions are requested at runtime
- Notification channel: "Task Reminders"

### iOS
- Notification permissions are requested at first launch
- Add the following to `ios/Runner/Info.plist` for notifications:
```xml
<key>UIBackgroundModes</key>
<array>
    <string>fetch</string>
    <string>remote-notification</string>
</array>
```

### Web
- Local notifications are not supported on web
- All other features work normally
- Data persists using localStorage via Hive

## Testing

Run unit tests:
```bash
flutter test
```

## License

This project is open source and available under the MIT License.

## Screenshots

The app features:
- Glassmorphism task cards with blur effects
- Gradient backgrounds that adapt to theme
- Animated FAB and page transitions
- Responsive layouts for all screen sizes
- Beautiful analytics charts and metrics
