# flutter_application_1

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

thi is the download apk 
cd C:\FlutterProjects\herbavision\frontend
flutter build apk --release --dart-define=API_BASE_URL=http://172.26.109.177:8000


This is the running code for the backend

cd C:\FlutterProjects\herbavision\backend
venv\Scripts\python.exe -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

this is the running code for the frontend

cd C:\FlutterProjects\herbavision\frontend
flutter run -d chrome --release