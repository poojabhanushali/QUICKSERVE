# QuickServe – Home Service Booking App

**Assignment:** ASSESSMENT MOB-015 | Individual Assignment  
**Domain:** Mobile App Development – Service Booking  
**Platform:** Standalone Android Mobile Application (Flutter + Dart + SQLite)

---

## Project Overview

QuickServe is an offline-first Android service booking application built with Flutter, Material Design 3, and local SQLite persistence (`sqflite`). Users can browse and search home services, inspect fixed pricing and duration, select valid future dates, pick dynamically computed time slots, review and confirm bookings inside atomic database transactions, view categorized booking history, cancel upcoming bookings (immediately restoring slot availability), and customize light/dark themes.

QuickServe operates independently with zero external APIs, zero authentication gates, and zero sensitive device permissions.

---

## Key Features

- **Splash Screen**: Branded QuickServe launch screen with tagline *"Reliable Services, Right on Time."* and lightweight fade/scale animation.
- **Home Dashboard**: Welcome banner, Quick Book action, live upcoming booking summary, total booking count, real-time SQLite search, category filtering, Featured Services, and Popular Services.
- **All Services Directory**: Search by service name/description, filter by category, and sort by Featured, Price (Low to High / High to Low), or Name (A–Z).
- **Service Details**: Service image, description, price in INR (`₹`), estimated duration, category, and availability status.
- **Date Selection**: Interactive `CalendarDatePicker`, Today/Tomorrow/+2 Days quick selectors, previous/next day navigation, and strict past-date validation.
- **Time Slot Selection**: 7 seeded time slots (`09:00 AM – 10:00 AM` through `04:00 PM – 05:00 PM`) with live SQLite availability status and duplicate-booking protection.
- **Booking Review & Confirmation**: Full summary with unique generated booking reference (`QS-YYYYMMDD-XXXXX`), optional notes, `Edit Selection`, `Cancel`, and transactional `Confirm Booking`.
- **Booking Success**: Animated confirmation screen displaying the unique booking reference and direct navigation to `View My Bookings` or `Back to Home`.
- **My Bookings & Details**: Tabbed views (`All`, `Upcoming`, `Completed`, `Cancelled`), snapshot-accurate cards, and confirmation-protected cancellation that preserves history and restores time slot availability.
- **Profile & Settings**: Light/Dark Material 3 theme toggle, local booking reminder preference (`SharedPreferences`), Clear Demo Data, Reset Demo Environment, and About QuickServe.

---

## Technology Stack

| Layer | Technology |
| :--- | :--- |
| Framework | Flutter (Dart `>=3.4.0 <4.0.0`) |
| UI System | Material Design 3 (`useMaterial3: true`) |
| Local Relational DB | SQLite via `sqflite` (`^2.3.3+1`) & `path` |
| Preferences | `shared_preferences` (`^2.3.2`) — theme & reminder toggle only |
| State Management | `provider` (`^6.1.2`) |
| Formatting | `intl` (`^0.19.0`) |
| Testing | `flutter_test`, `integration_test`, `sqflite_common_ffi` |

---

## Architecture & Folder Structure

QuickServe follows a layered feature-based architecture separating UI screens, reactive providers, repositories, data models, and SQLite database management:

```text
quickserve_flutter/
├── android/
│   └── app/src/main/AndroidManifest.xml
├── assets/
│   └── images/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── constants/app_constants.dart
│   │   ├── database/database_helper.dart
│   │   ├── theme/app_theme.dart
│   │   └── utils/
│   │       ├── booking_reference_generator.dart
│   │       ├── date_utils.dart
│   │       └── price_formatter.dart
│   ├── models/
│   │   ├── service_model.dart
│   │   ├── time_slot_model.dart
│   │   └── booking_model.dart
│   ├── repositories/
│   │   ├── service_repository.dart
│   │   ├── time_slot_repository.dart
│   │   └── booking_repository.dart
│   ├── providers/
│   │   ├── service_provider.dart
│   │   ├── booking_provider.dart
│   │   └── theme_provider.dart
│   ├── routes/
│   │   └── app_routes.dart
│   ├── widgets/
│   │   ├── booking_card.dart
│   │   ├── empty_state.dart
│   │   ├── error_state.dart
│   │   ├── service_card.dart
│   │   ├── service_illustration.dart
│   │   └── time_slot_card.dart
│   └── features/
│       ├── splash/splash_screen.dart
│       ├── home/
│       │   ├── home_screen.dart
│       │   └── main_shell.dart
│       ├── services/
│       │   ├── all_services_screen.dart
│       │   └── service_details_screen.dart
│       ├── booking/
│       │   ├── date_selection_screen.dart
│       │   ├── time_slot_selection_screen.dart
│       │   ├── booking_review_screen.dart
│       │   └── booking_success_screen.dart
│       ├── bookings/
│       │   ├── my_bookings_screen.dart
│       │   └── booking_details_screen.dart
│       └── profile/
│           └── profile_settings_screen.dart
├── test/
│   ├── unit/
│   └── widget/
├── integration_test/
│   └── app_e2e_test.dart
├── pubspec.yaml
├── analysis_options.yaml
├── README.md
├── IMPLEMENTATION_NOTES.md
└── PRESENTATION_SLIDES.md
```

---

## Database Schema (SQLite)

Foreign keys are enabled via `PRAGMA foreign_keys = ON`.

1. **`services`**: `id`, `name`, `category`, `description`, `price`, `duration_minutes`, `image_asset`, `is_featured`, `is_popular`, `is_active`, `created_at`, `updated_at`.
2. **`time_slots`**: `id`, `start_time`, `end_time`, `sort_order`, `is_active`.
3. **`bookings`**: `id`, `booking_reference` (UNIQUE), `service_id` (FK), `service_name_snapshot`, `booking_date`, `time_slot_id` (FK), `start_time_snapshot`, `end_time_snapshot`, `price_snapshot`, `duration_snapshot`, `status`, `notes`, `is_demo`, `created_at`, `updated_at`, `cancelled_at`.

### Indexes & Integrity Rules
- `idx_services_category` on `services(category)`
- `idx_bookings_date_slot_status` on `bookings(booking_date, time_slot_id, status)`
- `idx_bookings_status` on `bookings(status)`
- `idx_bookings_reference` on `bookings(booking_reference)`
- `idx_unique_active_booking_slot`: Partial unique index `ON bookings(booking_date, time_slot_id) WHERE status = 'Upcoming'` to guarantee duplicate active bookings cannot occur even under concurrent taps.

---

## Seed Data Details

Seeded idempotently during initial `onCreate`:
- **7 Services**: Home Cleaning (`₹499`), AC Repair (`₹799`), Plumbing (`₹399`), Electrical Repair (`₹599`), Painting (`₹1,499`), Appliance Repair (`₹699`), Bathroom Cleaning (`₹349`).
- **7 Time Slots**: `09:00 AM – 10:00 AM` through `04:00 PM – 05:00 PM`.
- **6 Demo Bookings** (`QS-DEMO-1001` to `QS-DEMO-1006`) across Completed, Cancelled, and Upcoming statuses.

---

## Setup, Run & Testing Instructions

Ensure Flutter SDK (`>=3.22`) and Android Studio / Android SDK are installed locally.

```bash
# 1. Navigate to the Flutter project directory
cd quickserve_flutter

# 2. Fetch packages
flutter pub get

# 3. Verify formatting & static analysis
dart format .
flutter analyze

# 4. Run unit and widget tests
flutter test

# 5. Run on an Android device or emulator
flutter run

# 6. Build a debug APK
flutter build apk --debug
```

---

## Permissions Explanation

QuickServe follows a strict minimal-permission model in `android/app/src/main/AndroidManifest.xml`. It does **not** request camera, microphone, contacts, location, SMS, phone, or background location permissions, and functions completely offline.

---

## GitHub Upload Instructions

```bash
cd quickserve_flutter
git init
git add .
git commit -m "Initial commit: QuickServe MOB-015 Flutter Android service booking app"
git branch -M main
git remote add origin <YOUR_GITHUB_REPOSITORY_URL>
git push -u origin main
```
