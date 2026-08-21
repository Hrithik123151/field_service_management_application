# Field Service Management Application

A Flutter-based Field Service Management application for managing jobs, job status workflows, field location tracking, image capture, and job attachments.

## Features

* User authentication
* Splash screen and authentication flow
* Job listing and job management
* Job details screen
* Job status workflow

  * Pending
  * Active
  * Completed
* Current device location tracking
* Location permission handling
* Image capture using device camera
* Image upload with progress tracking and retry
* Offline connectivity banner
* Persistent Light/Dark theme
* Local theme preference storage
* Push/local notification initialization
* REST API integration using Dio
* BLoC state management

## Tech Stack

* Flutter
* Dart
* BLoC / flutter_bloc
* Dio
* Geolocator
* SharedPreferences
* Secure Storage
* Material 3

## Requirements

Before running the project, make sure you have:

* Flutter SDK installed
* Dart SDK
* Android Studio or VS Code
* Android SDK
* A connected Android device or emulator

Check your Flutter installation:

```bash
flutter doctor
```

## Getting Started

### 1. Clone the repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

Move into the project directory:

```bash
cd field-service-management-application
```

### 2. Install dependencies

```bash
flutter pub get
```



Make sure the required location permissions are also configured.

### 3. Run the application

```bash
flutter run
```

## Authentication Flow

The application follows this authentication flow:

```text
App Launch
    ↓
Splash Screen
    ↓
Check Authentication
    ↓
 ┌───────────────────────┐
 │                       │
Authenticated       Not Authenticated
 │                       │
 ↓                       ↓
Home Screen          Login Screen
```

When the application is opened again with a valid saved authentication state, the user is taken directly to the Home Screen after the splash/authentication check.

## Theme

The application supports Light and Dark themes.

The selected theme is stored locally using `SharedPreferences`.

The theme can be changed from the application UI and remains persistent after restarting the application.

## Location

The Job Details screen fetches the device's current location using `Geolocator`.

The application:


2. Checks location permission.
3. Requests permission when required.
4. Fetches the current latitude and longitude.
5. Displays the current position on Google Maps.


If location permission is denied, the application displays an appropriate error and provides a retry option.

## Job Status Workflow

Job status can only move forward:

```text
Pending → Active → Completed
```

Invalid status transitions are rejected.

## Image Capture & Upload

The Job Details screen allows the user to:

1. Capture an image using the device camera.
2. Preview the captured image.
3. Upload the image.
4. View upload progress.
5. Retry the upload if it fails.

## Offline Connectivity

The application includes an offline connectivity banner to inform the user when network connectivity is unavailable.

## Project Structure

```text
lib/
│
├── core/
│   ├── services/
│   └── storage/
│
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
│
├── domain/
│   └── repositories/
│
└── presentation/
    ├── bloc/
    │   ├── auth/
    │   └── jobs/
    │
    ├── screens/
    └── widget/
```

## API

The application uses Dio for HTTP communication.

The current API base URL is configured in the application as:

```text
https://dummyjson.com
```

## Build Release APK

To generate a release APK:

```bash
flutter clean
flutter pub get
flutter build apk --release
```



## Permissions

The application may require the following Android permissions depending on enabled features:

* Location
* Camera
* Internet

Users must grant the required permissions when prompted.

## Development

After cloning the repository, run:

```bash
flutter pub get
flutter run
```

For checking code issues:

```bash
flutter analyze
```

## License

This project is intended for demonstration/development purposes.
