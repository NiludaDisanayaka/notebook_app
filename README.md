# Notebook

A clean, modern Flutter note-taking application integrated with **Firebase Authentication** and **Cloud Firestore**. Designed with a Material 3 indigo theme, distraction-free writing canvas, and real-time cloud sync so your notes are securely saved per user account.

## Features

* **User Authentication (Firebase Auth)**
  * Email and password registration and login with form validation.
  * Password visibility toggle and loading indicators.
  * Automatic session persistence—stay logged in across app restarts.
* **Real-Time Cloud Notes (Cloud Firestore)**
  * Create, read, update, and delete notes synced instantly to the cloud.
  * Notes are stored privately under each user's UID (`users/{userId}/notes`).
  * Sorted automatically by last updated time (`updatedAt`).
* **Modern Material 3 UI/UX**
  * Indigo gradient authentication screen.
  * Clean `My Notes` list screen with a custom indigo gradient AppBar bottom border.
  * Distraction-free, borderless note editor featuring a live word and character counter, empty-note validation, save progress spinner, and delete confirmation dialog.
* **Custom Branding**
  * Custom app launcher icon configured using `flutter_launcher_icons`.

## Tech Stack

* **Framework:** Flutter (Dart)
* **Design:** Material 3
* **Backend & Auth:** Firebase Core, Firebase Authentication, Cloud Firestore
* **Tools:** `flutter_launcher_icons`, Git & GitHub

## Project Structure

## Project Structure

```text
notebook_app-main/
├── android/
├── assets/
│   └── icon.png
├── ios/
├── lib/
│   ├── firebase_options.dart
│   └── main.dart
├── screenshots/
│   ├── login.png
│   ├── My_Note.png
│   └── New_Note.png
└── pubspec.yaml
## Screenshots



└── pubspec.yaml
```

## Screenshots

<p align="center">
  <img src="https://raw.githubusercontent.com/NiludaDisanayaka/notebook_app/main/screenshots/login.png" width="220" alt="Login Screen" />
  <img src="https://raw.githubusercontent.com/NiludaDisanayaka/notebook_app/main/screenshots/My_Note.png" width="220" alt="My Notes Screen" />
  <img src="https://raw.githubusercontent.com/NiludaDisanayaka/notebook_app/main/screenshots/New_Note.png" width="220" alt="Note Editor Screen" />
</p>