# QuickServe

QuickServe is a home service booking application for India, delivered as two companion clients that share the same product model:

- A **web app** (React + Vite + TypeScript + Tailwind CSS) deployed on Vercel.
- A **Flutter Android app** (Flutter + Dart + SQLite) with full offline persistence.

Live web app: **https://quickserve-ashen.vercel.app**

---

## Repository Layout

```text
QUICKServe/
├── index.html                  # Web app entry HTML
├── src/                        # Web app source (React + TypeScript)
│   ├── App.tsx                 # Workspace shell: Live App / Source Files tabs
│   ├── components/
│   │   ├── QuickServeApp.tsx   # Full booking simulator UI
│   │   └── ProjectWorkspaceViews.tsx  # Flutter Project Tree + source viewer
│   ├── data/
│   │   ├── quickserveDb.ts     # Seeded store + localStorage persistence layer
│   │   └── flutterProjectBundle.ts    # Bundles Flutter source text for the explorer
│   └── assets/images/          # Service imagery
├── quickserve_flutter/         # Flutter Android app (see its own README)
├── vercel.json                 # Vercel build configuration
└── package.json
```

---

## Part 1 - Web App

### Tech Stack

| Layer | Technology |
| :--- | :--- |
| Framework | React 19 |
| Build tool | Vite 8 (Rolldown) |
| Language | TypeScript 7 |
| Styling | Tailwind CSS 4 |
| Animation | Motion |
| Icons | Lucide React |
| Persistence | Browser `localStorage` (SQLite-simulated store) |
| Hosting | Vercel (static production build) |

### Features

- **Home dashboard**: welcome banner, featured and popular services, next upcoming booking summary.
- **Services directory**: live search, category filter, sorting (featured, price ascending/descending, A-Z).
- **Service details**: description, price in INR, duration, category, booking entry point.
- **Date selection**: calendar picker plus quick offsets, strict past-date rejection.
- **Time slot selection**: 7 seeded slots with live availability and duplicate-booking protection.
- **Booking review and confirmation**: unique reference in `QS-YYYYMMDD-XXXXX` format, optional notes, edit/cancel actions.
- **Booking success**: confirmed reference and shortcuts to bookings or home.
- **My Bookings**: All / Upcoming / Completed / Cancelled tabs, booking details, cancellation that restores slot availability.
- **Profile and settings**: dark mode, booking reminders preference, clear demo data, reset demo environment.
- **Source Files workspace**: Flutter Project Tree (All, lib/, Tests, Android & Config tabs) with file viewer and copy action.

### Data Model (web)

`quickserveDb.ts` simulates a relational store in `localStorage`:

- `services`: 7 seeded services (Home Cleaning, AC Repair, Plumbing, Electrical Repair, Painting, Appliance Repair, Bathroom Cleaning).
- `time_slots`: 7 seeded slots, `09:00 AM` through `05:00 PM`.
- `bookings`: 6 seeded demo bookings (`QS-DEMO-1001` to `QS-DEMO-1006`) across Upcoming, Completed, and Cancelled.
- Bookings keep snapshot fields (service name, price, duration, slot times) so history stays accurate.
- One active booking per date and slot, same rule as the Flutter SQLite partial unique index.

### Run Locally

```bash
npm install
npm run dev        # http://localhost:3000
```

### Quality Checks

```bash
npm run lint       # TypeScript typecheck (tsc --noEmit)
npm run build      # Production build into dist/
npm run preview    # Serve the production build locally
```

### Deploy to Vercel

The project is preconfigured with `vercel.json` (Vite framework, `npm install`, `npm run build`, output `dist`).

```bash
npx vercel deploy --prod --yes
```

Node.js 24.x is pinned through the `engines` field in `package.json`.

---

## Part 2 - Flutter App

The `quickserve_flutter/` directory contains the offline-first Android application: Flutter, Material Design 3, `sqflite` SQLite persistence, Provider state management, unit/widget/integration tests, and a layered feature architecture.

```bash
cd quickserve_flutter
flutter pub get
flutter test
flutter run
```

Full details, including the SQLite schema, indexes, seed data, permissions, and folder structure: **[quickserve_flutter/README.md](quickserve_flutter/README.md)**.

---

## Part 3 - Both Apps Together

The web app is a faithful interactive companion to the Flutter app, so the two stay aligned:

| Concern | Web App | Flutter App |
| :--- | :--- | :--- |
| Persistence | `localStorage` store | SQLite (`sqflite`) |
| State | React hooks | Provider |
| Booking reference | `QS-YYYYMMDD-XXXXX` | `QS-YYYYMMDD-XXXXX` |
| Statuses | Upcoming, Completed, Cancelled | Upcoming, Completed, Cancelled |
| Seed data | 7 services, 7 slots, 6 demo bookings | 7 services, 7 slots, 6 demo bookings |
| Slot conflict rule | One Upcoming booking per date + slot | Partial unique index on date + slot where status = Upcoming |
| Cancellation | Restores slot availability, keeps history | Restores slot availability, keeps history |
| Connectivity | Fully client-side | Fully offline |

The web "Source Files" workspace reads the Flutter project text files at build time, so the Flutter source shipped in this repository is directly browsable from the deployed website.

---

## Credits

QuickServe MOB-015 home service booking assignment. Web simulator and Flutter Android client maintained together in this repository.

