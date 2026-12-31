import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Starts Firebase, which delivers the push notifications. Does nothing until
/// the FIREBASE_ values are filled in, so the app also runs without a Firebase
/// project.
Future<void> initFirebase() async {
  // passed with --dart-define-from-file
  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const senderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  if (projectId.isEmpty) return;

  await Firebase.initializeApp(
    options: FirebaseOptions(
      projectId: projectId,
      messagingSenderId: senderId,
      apiKey: defaultTargetPlatform == .iOS
          ? const String.fromEnvironment('FIREBASE_IOS_API_KEY')
          : const String.fromEnvironment('FIREBASE_ANDROID_API_KEY'),
      appId: defaultTargetPlatform == .iOS
          ? const String.fromEnvironment('FIREBASE_IOS_APP_ID')
          : const String.fromEnvironment('FIREBASE_ANDROID_APP_ID'),
    ),
  );
}
