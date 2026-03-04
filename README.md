# Health App

A patient-care mobile app for medication reminders, pre-surgery fasting instructions and patient/doctor chat, with its Node.js backend.

## Structure

| Folder | Description |
| --- | --- |
| `health_front/` | Flutter app (Android / iOS) |
| `health_back/` | Node.js REST + Socket.IO API |

## Features

- Authentication (JWT, secure token storage) with patient and doctor profiles
- Medication tracking with scheduled local notifications
- Fasting instructions before surgery: creation by doctors, fasting timer and reminders
- Real-time chat (Socket.IO) with typing indicators and online status, plus a chatbot screen
- Push notifications with Firebase Cloud Messaging
- Offline support (Hive cache, connectivity detection), localization (EN / FR / AR), light/dark theme

## Tech stack

- **Mobile:** Flutter, Dart, Provider, Dio/http, socket_io_client, Hive, flutter_local_notifications, Firebase Core/Messaging, flutter_dotenv
- **Backend:** Node.js, Express 5, MongoDB (Mongoose), Socket.IO, JWT, bcryptjs, Firebase Admin SDK

## Getting started

### Backend

```bash
cd health_back
cp .env.example .env   # set MONGODB_URI, JWT_SECRET, Firebase credentials
npm install
npm run dev            # or: npm start
```

### Mobile app

```bash
cd health_front
cp .env.example .env   # set BASE_URL to the backend URL
flutter pub get
flutter run
```

Firebase: replace `android/app/google-services.json` and `lib/firebase_options.dart` with your own project's configuration if needed.
