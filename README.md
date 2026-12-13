# AttendRA — Smart Attendance & Semester Planner

**Track Every Class. Stay Ahead.**

AttendRA is an offline-first Android Flutter application designed for engineering students (pre-configured with YCCE Nagpur Even Semester 2026–27 Academic Calendar and IT/CSD Timetable presets, all fully editable).

## Features
- **Page 1 — Calendar (Main)**: Subject filter, attendance summary (Scheduled TT, Conducted, Present, Absent, Pending, Extra, Attendance %, Marks out of 5, Record completeness), interactive monthly grid with color-coded indicators, selected-date quick insights, Samsung Calendar-style `+ Add on [Date]` extra/special lectures, and lecture rescheduling/cancellation with audit history.
- **Page 2 — Calculator (What-If Simulator)**: Isolated simulation mode (never modifies Page 1 records) with YES/NO/Unselected future lecture cards, target attendance calculator (75%/80%/85%/90%/95%/custom), consecutive classes needed, max future absences, and target-achievability detection.
- **Page 3 — Details (Lecture Journal & Proof)**: Vertical lecture history feed for Present, Absent, and Pending records with topics, descriptions, personal notes, absence reasons, local image/PDF attachments (gallery, camera, file picker), real SQLite search, and PDF/XLSX/CSV export & sharing.
- **Hamburger Drawer**: Attendance Overview, Upcoming Events, Attendance Alerts, Notifications (10 PM daily reminder, low-attendance alerts), Theme Settings (Light/Dark/System), Academic Calendar editor, Subject Settings, Timetable Editor, Session Settings, Export Data, App Settings (editable marks thresholds), and About AttendRA.

## Running & Building

```bash
# Run static analysis
flutter analyze --no-fatal-infos

# Run unit & widget integration tests
flutter test

# Build Android debug APK
flutter build apk --debug
```

The debug APK is output to:
`build/app/outputs/flutter-apk/app-debug.apk`
