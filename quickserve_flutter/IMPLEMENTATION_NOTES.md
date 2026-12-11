# Implementation Notes – QuickServe (MOB-015)

## 1. Development Approach

QuickServe was designed with a strict separation between presentation, reactive state management, repository business logic, and SQLite persistence. Rather than storing mock arrays in memory, every service listing, time slot availability check, booking insertion, and cancellation operates directly against the local SQLite database.

---

## 2. Screen Flow

1. **SplashScreen (`/`)** initializes `ServiceProvider` and `BookingProvider` asynchronously, plays a lightweight fade/scale animation, and navigates to `MainShellScreen`.
2. **MainShellScreen (`/main`)** hosts four primary destinations via Material 3 `NavigationBar`:
   - Tab 0: `HomeScreen` (Dashboard, search, category chips, featured/popular cards, booking summary, Quick Book).
   - Tab 1: `AllServicesScreen` (Full SQLite catalog with search, category filter, and price/alphabetical sorting).
   - Tab 2: `MyBookingsScreen` (Tabbed history: All, Upcoming, Completed, Cancelled).
   - Tab 3: `ProfileSettingsScreen` (Theme, notification preference, demo data reset/clear, About).
3. **Booking Wizard Flow**:
   - `ServiceDetailsScreen` → `DateSelectionScreen` → `TimeSlotSelectionScreen` → `BookingReviewScreen` → `BookingSuccessScreen`.
   - `BookingDetailsScreen` is reachable from `HomeScreen` (Next Upcoming summary) or `MyBookingsScreen`.

---

## 3. Data Model & Snapshot Strategy

Bookings record both foreign keys (`service_id`, `time_slot_id`) and historical snapshot fields (`service_name_snapshot`, `start_time_snapshot`, `end_time_snapshot`, `price_snapshot`, `duration_snapshot`). This guarantees that historical receipts remain accurate even if catalog prices or slot metadata change in future app versions.

---

## 4. Database & Transaction Handling

- **Parameterized SQL Queries**: All queries in `ServiceRepository`, `TimeSlotRepository`, and `BookingRepository` use parameterized `?` placeholders (`whereArgs` / `rawQuery` bind arguments) to prevent SQL injection.
- **Transactional Creation**: `BookingRepository.createBooking()` runs inside `db.transaction((txn) async { ... })`, verifying active service, active slot, valid future date, absence of conflicting `Upcoming` bookings, and unique `booking_reference` generation before inserting.
- **Partial Unique Index**: `idx_unique_active_booking_slot` enforces at the SQLite engine level that only one `Upcoming` booking can exist for any `(booking_date, time_slot_id)` pair. Once cancelled, the index permits new bookings on that same slot.

---

## 5. Local Storage Implementation

- **SQLite (`sqflite`)**: Primary source of truth for services, time slots, and bookings.
- **SharedPreferences**: Strictly limited to lightweight user preferences (`qs_theme_mode`, `qs_booking_reminders`, `qs_last_opened`).

---

## 6. Dynamic Data Behavior & Cancellation Workflow

1. Confirming a booking inserts a row into `bookings`, refreshes `BookingProvider` and `TimeSlotRepository.getSlotsForDate()`, and immediately marks that slot unavailable.
2. Cancelling an `Upcoming` booking prompts for explicit `AlertDialog` confirmation, runs `BookingRepository.cancelBooking()` inside a transaction setting `status = 'Cancelled'` and `cancelled_at`, refreshes reactive providers, and immediately restores slot availability. Cancelled records remain in the database for audit history.

---

## 7. Persistence & Idempotent Seeding

Seeding executes inside `DatabaseHelper._onCreate` within a single transaction and checks `COUNT(*)` before inserting. Subsequent app launches never duplicate, overwrite, or erase user-created bookings. Users can explicitly clear demo-flagged rows (`is_demo = 1`) or reset the demo environment from `ProfileSettingsScreen`.

---

## 8. Device Permissions

Zero runtime or manifest permissions for sensitive hardware/data are declared. Only standard Flutter launcher configuration is present in `AndroidManifest.xml`.

---

## 9. Testing Coverage & Environment Note

Automated test suites are authored under `test/unit/`, `test/widget/`, and `integration_test/` using `sqflite_common_ffi` for real SQLite database verification:
- `test/unit/service_model_test.dart`
- `test/unit/booking_model_test.dart`
- `test/unit/validation_and_reference_test.dart`
- `test/unit/database_and_repository_test.dart`
- `test/widget/booking_flow_widget_test.dart`
- `integration_test/app_e2e_test.dart`

**Environment Note:** The Flutter/Dart SDK is not installed in the cloud code-generation container, so `flutter analyze`, `flutter test`, and `flutter build apk --debug` were **not** executed inside that container. Run those commands locally on a machine with Flutter installed to verify execution and generate the APK.
