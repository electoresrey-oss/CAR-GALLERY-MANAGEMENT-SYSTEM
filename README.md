# 🚗 Car Gallery Management System

A Flutter web/mobile application for car enthusiasts to browse, add, and manage the latest car releases.

## Features

- **Browse Cars** - View a gallery of the latest car releases
- **Add Cars** - Add new cars with images, specs, and pricing
- **Edit/Delete** - Full CRUD operations for car management
- **Image Upload** - Upload car images to Supabase Storage
- **Search** - Filter cars by brand, model, or year
- **Responsive** - Works on web, mobile, and tablet

## Tech Stack

- **Flutter** - Cross-platform UI framework
- **Supabase** - Backend (Database + Storage)
- **Dart** - Programming language

## Setup Instructions

### 1. Supabase Setup

1. Create a Supabase project at [supabase.com](https://supabase.com)
2. Run the SQL in `supabase_setup.sql` in the SQL Editor
3. Create a storage bucket named `images` (set to public)
4. Update the Supabase URL and anon key in `lib/main.dart`

### 2. Run Locally

```bash
# Get dependencies
flutter pub get

# Run on web
flutter run -d chrome

# Run on Android
flutter run -d android
```

### 3. Build for Deployment

```bash
# Build for web
flutter build web --release

# Build APK for Android
flutter build apk --release
```

## Project Structure

```
lib/
├── main.dart              # App entry point
├── models/
│   └── car.dart           # Car data model
├── screens/
│   ├── home_screen.dart       # Car gallery grid
│   ├── car_detail_screen.dart # View car details
│   └── car_form_screen.dart   # Add/Edit car form
└── services/
    └── supabase_service.dart  # Supabase CRUD operations
```

## Deployment

- **Web**: Deploy `build/web` folder to Netlify
- **Android**: Generate signed APK with `flutter build apk`

## Team

- Built for Mobile Development Course Project
