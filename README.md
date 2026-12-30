
# TAU-CSC 307 — Mobile App Development Holiday Practical

## Student Information

- **Full Name:** Kolajo Matthan Olaoluwa
- **Matriculation Number:** 24/10MSS065
- **Department:** Software Engineering
- **Course:** TAU-CSC 307
- **Flutter Version:** 3.50.4
- **Dart Version:** 3.14.4

## Selected Applications

As a Software Engineering student, this repository contains my two selected applications:

1. App 2 — Smart Unit & CGPA Calculator
2. App 4 — Offline Notes & Task Manager

---

# APP 2 — Smart Unit & CGPA Calculator

## Description

A student utility application developed with Flutter to perform unit conversions and calculate academic GPA.

### Features

**Unit Converter**
- Temperature conversion: Celsius and Fahrenheit.
- Length conversion: metres, centimetres and feet.
- Weight conversion: kilograms, grams and pounds.
- Unit swapping.
- Input validation and error handling.
- Clear conversion results.

**CGPA Calculator**
- Add courses using course codes or titles.
- Enter course credit units.
- Select grades from A to F.
- Automatically calculate GPA.
- Display total courses, credit units and quality points.
- Remove individual courses.
- Validate course entries.

### Grading System

The implemented five-point grading scale is:

| Grade | Grade Point |
|---|---:|
| A | 5 |
| B | 4 |
| C | 3 |
| D | 2 |
| E | 1 |
| F | 0 |

*The grading scale should be interpreted according to the university's applicable academic regulations.*

### Technologies

- Flutter and Dart
- Material UI
- StatefulWidget
- TextEditingController
- TabBar and DropdownButtonFormField
- Git and GitHub

### Screenshots

**Unit Converter**

![Unit Converter](app2_unit_converter/screenshots/unit%20converter.png)

**CGPA Calculator**

![CGPA Calculator](app2_unit_converter/screenshots/cgpa%20calculator.png)

### Run App 2

```bash
cd app2_unit_converter
flutter pub get
flutter run
```

### Test App 2

```bash
flutter test
flutter analyze
```

**Automated tests:** 6 passed.

---

# APP 4 — Offline Notes & Task Manager

## Description

A Flutter-based offline notes and task management application that allows users to create, organize, search, edit and manage personal notes and tasks.

### Features

**Note and Task Management**
- Create notes and tasks.
- View saved entries.
- Edit existing entries.
- Delete entries.
- Pin and unpin important entries.
- Mark tasks as completed or incomplete.
- Record creation and update timestamps.

**Search and Filtering**
- Real-time search by title.
- Real-time search by note content.
- Filter entries by All, Notes and Tasks.
- Display pinned entries before other entries.

**Local Data Persistence**
- Store notes locally using shared_preferences.
- Convert note data to JSON using toJson().
- Restore stored notes using fromJson().
- Preserve notes after application restarts.

### Technologies

- Flutter and Dart
- Material UI
- shared_preferences
- JSON serialization
- StatefulWidget
- Navigator
- Future and async/await
- Git and GitHub

### Screenshots

**Notes Dashboard**

![Notes Dashboard](app4_notes_app/screenshots/notes_dashboard.png)

**Note Editor**

![Note Editor](app4_notes_app/screenshots/note_editor.png)

### Run App 4

```bash
cd app4_notes_app
flutter pub get
flutter run
```

### Test App 4

```bash
flutter test
flutter analyze
```

**Automated tests:** 17 passed.

---

# Repository Structure

```text
tau-csc307-holiday-24.10mss065/
│
├── README.md
│
├── app2_unit_converter/
│   ├── lib/
│   ├── test/
│   ├── screenshots/
│   ├── android/
│   ├── pubspec.yaml
│   └── .gitignore
│
└── app4_notes_app/
    ├── lib/
    │   ├── models/
    │   ├── screens/
    │   ├── services/
    │   └── main.dart
    ├── test/
    ├── screenshots/
    ├── android/
    ├── pubspec.yaml
    └── .gitignore
```

## Version Control

The project uses Git for version control and GitHub for public repository hosting.

Development was recorded through meaningful incremental commits covering project setup, feature implementation, UI improvements, automated testing and documentation.

## GitHub Repository

https://github.com/olaoluwakolajo-dev/tau-csc307-holiday-24.10mss065

---

**Course:** TAU-CSC 307 — Mobile App Development with Flutter

**Academic Submission:** Holiday Practical Assignment
