# QuickServe – Academic Presentation Deck (MOB-015)

Use the 10-slide structure below to build your PowerPoint (`.pptx`) submission deck.

---

## Slide 1: Project Title
**Title:** QuickServe – Offline-First Home Service Booking App  
**Subtitle:** Assessment MOB-015 | Individual Mobile Application Development Assignment  
**Visual Suggestion:** Clean deep-navy title slide with QuickServe app icon badge and tagline *"Reliable Services, Right on Time."*  
**Speaker Notes:** Introduce QuickServe as a standalone Android mobile application engineered with Flutter and local SQLite persistence, designed to work reliably without internet connectivity.

---

## Slide 2: Problem Statement
**Heading:** Challenges in Everyday Home Service Scheduling  
**Bullet Points:**
- Fragmented booking workflows with inconsistent pricing and unclear time windows.
- Heavy reliance on constant internet connectivity and intrusive device permissions.
- Double-booking conflicts when time slot availability is not tracked transactionally.
- Loss of booking history or inconsistent pricing records when service details change.  
**Speaker Notes:** Explain why a deterministic, offline-capable local architecture solves reliability and privacy concerns for an academic service-booking prototype.

---

## Slide 3: Project Objectives
**Heading:** Engineering Goals & Assignment Scope  
**Bullet Points:**
- Deliver an end-to-end 11-screen Material Design 3 Android booking experience.
- Persist services, time slots, and bookings in a normalized SQLite database.
- Enforce dynamic time-slot availability and prevent duplicate active bookings.
- Support instant cancellation with slot restoration while preserving history.
- Maintain strict minimal device permissions and full offline operation.  
**Speaker Notes:** Highlight that every user action mutates SQLite directly rather than relying on hardcoded UI arrays.

---

## Slide 4: Technology Stack
**Heading:** Clean, Lightweight Mobile Stack  
**Bullet Points:**
- **Framework & Language:** Flutter + Dart (Null-safe, Material Design 3).
- **Local Relational Database:** SQLite (`sqflite`) with foreign keys, indexes, and transactions.
- **Preferences Storage:** `shared_preferences` for Light/Dark theme & local reminder toggle.
- **State Management:** `provider` (`ServiceProvider`, `BookingProvider`, `ThemeProvider`).
- **Testing:** `flutter_test`, `integration_test`, `sqflite_common_ffi`.  
**Speaker Notes:** Emphasize why `sqflite` is used for structured relational state while `SharedPreferences` is restricted solely to lightweight UI preferences.

---

## Slide 5: Application Features
**Heading:** Complete 11-Screen Feature Set  
**Bullet Points:**
- **Discovery:** Animated Splash, Home Dashboard, Search, Category Filters, Sortable Catalog.
- **Booking Journey:** Service Details, Calendar Date Picker (past-date validation), Live Time Slots, Review Screen, Animated Confirmation with unique `QS-YYYYMMDD-XXXXX` ID.
- **Management:** Tabbed My Bookings (`All`, `Upcoming`, `Completed`, `Cancelled`), Booking Details with confirmation-protected cancellation, and Settings (Dark Mode, Demo Reset).  
**Speaker Notes:** Walk through the customer journey from opening the app to managing completed and cancelled appointments.

---

## Slide 6: Application Screens Showcase
**Heading:** Material Design 3 UI & Responsiveness  
**Content Instructions:** Insert real captured emulator/device screenshots after running `flutter run` locally:
- Left: Home Dashboard (Light Mode) showing Featured & Popular services.
- Center: Time Slot Selection showing Available vs. Unavailable states.
- Right: Booking Success & My Bookings (including Dark Mode example).  
**Speaker Notes:** Point out the clean white, deep navy, and soft blue palette, clear typographic hierarchy, and responsive layout on both compact (320px) and large Android screens.

---

## Slide 7: Booking Workflow & Validation
**Heading:** End-to-End Transactional Flow  
**Flow Diagram:**
`Select Service` → `Pick Valid Future Date` → `Choose Available Slot` → `Review & Confirm` → `SQLite Transaction` → `Success & Slot Locked`  
**Validation Rules:**
- Past dates rejected automatically.
- Unavailable slots blocked from selection.
- Partial unique index prevents duplicate active bookings for the same date and slot.
- Cancelling an upcoming booking transitions status to `Cancelled` and frees the slot.  
**Speaker Notes:** Explain how validation happens both in the UI and inside SQLite transactions so data integrity is guaranteed.

---

## Slide 8: Database & Local Storage Architecture
**Heading:** Normalized SQLite Schema (`quickserve_app.db`)  
**Bullet Points:**
- **`services` table:** 7 idempotently seeded services (`₹349` to `₹1,499`).
- **`time_slots` table:** 7 daily one-hour windows (`09:00 AM` to `05:00 PM`).
- **`bookings` table:** Foreign keys to `services` & `time_slots` + price/duration/time snapshots + `idx_unique_active_booking_slot`.
- **Persistence:** Closing and restarting the app preserves all bookings and cancellations.  
**Speaker Notes:** Highlight the snapshot pattern, which preserves accurate historical billing even if catalog prices change later.

---

## Slide 9: Testing Strategy & Verification Plan
**Heading:** Automated Unit, Widget & Integration Suites  
**Bullet Points:**
- **Unit Tests:** Model serialization, booking reference generation, date validation, SQLite transactions, duplicate prevention, and restart persistence (`sqflite_common_ffi`).
- **Widget Tests:** Full UI booking & cancellation flow plus 320px small-screen and 800px tablet layout checks.
- **Integration Test:** 14-step end-to-end verification scenario (`integration_test/app_e2e_test.dart`).
- **Verification Commands:** `flutter analyze`, `flutter test`, `flutter build apk --debug`.  
**Speaker Notes:** Be transparent: present the automated test suite architecture and report the exact pass/fail output observed when executed on your local Flutter environment.

---

## Slide 10: Conclusion
**Heading:** Summary & Key Takeaways  
**Bullet Points:**
- Delivered a complete, offline-first, database-driven Android app for MOB-015.
- Achieved clean separation of concerns across Models, Repositories, Providers, and Features.
- Guaranteed zero-permission privacy and deterministic booking state persistence.
- Ready for local APK compilation, device demonstration, and academic submission.  
**Speaker Notes:** Thank the evaluator and offer to demonstrate the live booking, slot locking, cancellation, and app-restart persistence workflow.
