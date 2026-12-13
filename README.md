<div align="center">
  <img src="assets/images/attendra_icon.png" alt="AttendRA Logo" width="110" />
  <h1>AttendRA — Smart Attendance &amp; Semester Planner</h1>
  <p><strong>Track Every Class. Stay Ahead.</strong></p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Platform-Android%20(arm64)-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android" />
    <img src="https://img.shields.io/badge/Offline--First-SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white" alt="SQLite" />
    <img src="https://img.shields.io/badge/APK%20Size-20.49%20MB-6D28D9?style=for-the-badge" alt="APK Size" />
  </p>

  <p>
    <a href="AttendRA.apk"><strong>Download Release APK (20.49 MB)</strong></a> •
    <a href="AttendRA_Demo.mp4"><strong>Watch Walkthrough Video (4 min)</strong></a> •
    <a href="#screenshots"><strong>Screenshots</strong></a> •
    <a href="#build--run"><strong>Build &amp; Run</strong></a>
  </p>
</div>

---

## Overview

**AttendRA** is an **offline-first**, zero-login Android application built with Flutter for engineering students to track lectures, simulate attendance targets, manage batch-wise labs, and export semester reports — without waiting for faculty portal uploads.

Pre-configured with **YCCE Nagpur Even Semester 2026–27** Academic Calendar, **IT &amp; CSD (Sem IV &amp; VI)** batch-aware timetables, dynamic recess periods, and **Maharashtra Government Holidays** (highlighted in red boxes on the calendar), while remaining 100% customizable for any semester or college.

---

## Key Features

### 1. Calendar Dashboard (Main)
- **Live Attendance Summary Card:** Circular attendance percentage ring, **Marks out of 5**, record completeness, and instant counters for **Scheduled**, **Conducted**, **Present**, **Absent**, and **Pending**.
- **Subject Filter:** Filter the entire dashboard, counters, and calendar dots by a single subject or view **All Subjects**.
- **Government Holidays (Red Box):** Preloaded Maharashtra Government Holidays highlighted in crisp red boxes; tap any holiday date to view its name.
- **1-Click Marking &amp; 12-Hour Time:** Mark classes **Present**, **Absent**, or **No Class** directly from the schedule cards, or tap a card to reschedule, toggle `Conducted`, and inspect the **Audit History**.
- **Extra / Special Lectures:** Add Saturday or extra classes cleanly using `+ Add on [Date]`.

### 2. Timetable (Complete Table &amp; Row Grid)
- **Full Grid View (`MON`–`SAT` × `9 AM`–`5 PM`):** Sticky day column, 12-hour AM/PM period headers, and smooth horizontal scrolling.
- **Dynamic Recess:** Automatically renders each section's and weekday's exact recess slot (`12–1 PM` or `1–2 PM`).
- **Batch-Aware Labs (`B1`–`B4`):** Automatically filters labs by roll-number batch (e.g., `B1,B2` vs `B3,B4`), shows 2-hour lab blocks spanning two periods, and includes both weekly **PE-III Lab** sessions.
- **Multi-Section Preview &amp; Edit:** Switch Branch (`IT` / `CSD`), Semester (`IV` / `VI`), Section (`A` / `B` / `C`), or Batch (`ALL`, `B1`–`B4`) to preview any class, or tap cells in your active class to add/remove slots.

### 3. Calculator (What-If Simulator)
- **Safe Sandbox:** Test attending (`YES`) or bunking (`NO`) upcoming lectures without altering your real attendance records.
- **Target Criteria Planner:** Instantly computes consecutive classes required or safe absences available for **75%**, **80%**, **85%**, **90%**, **95%**, or custom targets.

### 4. Details (Lecture Journal &amp; Proof)
- **Searchable History:** Search marked and pending lectures by date, subject code, topic, reason, or attachment filename.
- **Documentation &amp; Proof:** Attach **PDFs**, **Gallery images**, or **Camera photos** along with lecture topics, personal notes, and absence reasons (e.g., Medical, Event).

### 5. Export, Backup &amp; Smart Notifications
- **Reports:** Export clean **PDF**, **Excel (`.xlsx`)**, and **CSV** attendance reports.
- **Full `.ZIP` Backup &amp; Restore:** Save your entire SQLite database + attached PDFs/images into a `.zip` archive so nothing is lost even if you uninstall or switch phones.
- **Exact-Time Daily Reminders:** Schedules Android exact alarms (`SCHEDULE_EXACT_ALARM` + boot receiver) for your chosen reminder time, plus low-attendance alerts.

---

## Screenshots

| Setup &amp; YCCE Presets | Govt Holidays (Red Box) | 1-Click Marking | Table &amp; Row Timetable |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01_onboarding.png" width="190" /> | <img src="docs/screenshots/02_calendar_govt_holiday.png" width="190" /> | <img src="docs/screenshots/03_calendar_marked.png" width="190" /> | <img src="docs/screenshots/04_timetable_grid.png" width="190" /> |

| What-If Simulator | Lecture Journal &amp; Search | Gradient Drawer | Export &amp; .ZIP Backup |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/05_calculator_simulator.png" width="190" /> | <img src="docs/screenshots/06_details_journal.png" width="190" /> | <img src="docs/screenshots/07_drawer_menu.png" width="190" /> | <img src="docs/screenshots/08_export_backup.png" width="190" /> |

---

## Pre-Configured YCCE Presets

| Branch | Semester | Sections | Batch-Aware Labs Included |
| :--- | :---: | :---: | :--- |
| **IT** | IV | A, B, C | `DCM LAB`, `CN LAB`, `S/W LAB`, `APP LAB` |
| **IT** | VI | A, B, C | `DAA LAB`, `AI LAB`, `CRM LAB`, `PE-III LAB` (2x/week) |
| **CSD** | IV | A | `OOPS LAB`, `CN LAB`, `S/W LAB`, `APP LAB` |
| **CSD** | VI | A | `DAIS LAB`, `DAA LAB`, `CD LAB`, `DM LAB`, `PE-III LAB` (2x/week) |

---

## Tech Stack

- **Framework:** Flutter (Material 3) &amp; Dart
- **State Management:** `flutter_riverpod`
- **Local Storage:** `sqflite` (SQLite) + `path_provider`
- **Exports &amp; Backups:** `pdf`, `excel`, `csv`, `archive`, `share_plus`
- **Notifications:** `flutter_local_notifications` + `timezone` (Exact Alarm scheduling)

---

## Build &amp; Run

```bash
# Install dependencies
flutter pub get

# Run static analysis
flutter analyze --no-fatal-infos

# Run unit & widget integration tests
flutter test

# Build size-optimized release APK (arm64)
flutter build apk --release --target-platform android-arm64
```

The release APK is generated at `build/app/outputs/flutter-apk/app-release.apk` (also provided at [`AttendRA.apk`](AttendRA.apk)).
