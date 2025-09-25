// ========================================
// FIREBASE NOTIFICATION TEMPLATE
// ========================================
// Copy this file to any Flutter project and follow the setup steps below

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:io';

// ========================================
// 1. REQUIRED DEPENDENCIES (add to pubspec.yaml)
// ========================================
/*
dependencies:
  firebase_core: ^4.1.1
  firebase_messaging: ^16.0.2
  flutter_local_notifications: ^19.4.2
*/

// ========================================
// 2. GLOBAL VARIABLES
// ========================================
final FlutterLocalNotificationsPlugin notificationsPlugin =
    FlutterLocalNotificationsPlugin();

// ========================================
// 3. BACKGROUND MESSAGE HANDLER
// ========================================
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('Handling background message: ${message.messageId}');
  print('Title: ${message.notification?.title}');
  print('Body: ${message.notification?.body}');
}

// ========================================
// 4. NOTIFICATION INITIALIZATION
// ========================================
Future<void> initializeNotifications() async {
  // Android settings
  const androidSettings = AndroidInitializationSettings(
    '@mipmap/launcher_icon', // Change this to your app's launcher icon
  );

  // iOS settings
  const iosSettings = DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  // Initialize with both platform settings
  const initSettings = InitializationSettings(
    android: androidSettings,
    iOS: iosSettings,
  );

  await notificationsPlugin.initialize(initSettings);
}

// ========================================
// 5. FCM TOKEN MANAGEMENT
// ========================================
Future<String?> getFCMToken() async {
  try {
    // Request permissions
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    // Get token
    String? token = await FirebaseMessaging.instance.getToken();

    if (token != null) {
      print('FCM Token: $token');
      return token;
    } else {
      print('Failed to get FCM token');
      return null;
    }
  } catch (e) {
    print('Error getting FCM token: $e');
    return null;
  }
}

// ========================================
// 6. FOREGROUND MESSAGE LISTENERS
// ========================================
void setupForegroundListeners() {
  // Listen for messages when app is in foreground
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('Got a message whilst in the foreground!');
    print('Message data: ${message.data}');

    if (message.notification != null) {
      print('Message also contained a notification: ${message.notification}');
      showNotification(message);
    }
  });

  // Listen for notification taps when app is in background
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print('A new onMessageOpenedApp event was published!');
    print('Message data: ${message.data}');
    print('Message notification: ${message.notification}');
  });

  // Check if app was opened from a notification when it was terminated
  FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
    if (message != null) {
      print('App opened from notification: ${message.data}');
    }
  });
}

// ========================================
// 7. SHOW NOTIFICATION FUNCTION
// ========================================
Future<void> showNotification(RemoteMessage message) async {
  const androidDetails = AndroidNotificationDetails(
    'channel_id',
    'channel_name',
    channelDescription: 'channel_description',
    importance: Importance.max,
    priority: Priority.high,
  );

  const iosDetails = DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );

  const notificationDetails = NotificationDetails(
    android: androidDetails,
    iOS: iosDetails,
  );

  await notificationsPlugin.show(
    message.hashCode,
    message.notification?.title ?? 'New Message',
    message.notification?.body ?? 'You have a new message',
    notificationDetails,
  );
}

// ========================================
// 8. TEST LOCAL NOTIFICATION
// ========================================
Future<void> testLocalNotification() async {
  const androidDetails = AndroidNotificationDetails(
    'test_channel',
    'Test Notifications',
    channelDescription: 'Channel for testing notifications',
    importance: Importance.max,
    priority: Priority.high,
  );

  const iosDetails = DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );

  const notificationDetails = NotificationDetails(
    android: androidDetails,
    iOS: iosDetails,
  );

  await notificationsPlugin.show(
    0,
    'Test Notification',
    'This is a test notification from your app!',
    notificationDetails,
  );
}

// ========================================
// 9. MAIN FUNCTION SETUP
// ========================================
/*
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);

  // Initialize notifications
  await initializeNotifications();

  // Get FCM token
  await getFCMToken();

  // Set up foreground listeners
  setupForegroundListeners();

  runApp(const MyApp());
}
*/

// ========================================
// 10. UI WIDGET FOR TESTING
// ========================================
class NotificationTestWidget extends StatefulWidget {
  const NotificationTestWidget({super.key});

  @override
  State<NotificationTestWidget> createState() => _NotificationTestWidgetState();
}

class _NotificationTestWidgetState extends State<NotificationTestWidget> {
  String? fcmToken;

  @override
  void initState() {
    super.initState();
    _getTokenForUI();
  }

  Future<void> _getTokenForUI() async {
    String? token = await getFCMToken();
    setState(() {
      fcmToken = token;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('FCM Token:', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              fcmToken ?? 'Loading...',
              style: const TextStyle(fontSize: 12),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: testLocalNotification,
            child: const Text('Test Local Notification'),
          ),
          const SizedBox(height: 16),
          const Text(
            'To test FCM notifications:\n'
            '1. Copy the FCM token above\n'
            '2. Go to Firebase Console > Cloud Messaging\n'
            '3. Send a test message using the token',
            style: TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }
}

// ========================================
// SETUP STEPS FOR NEW PROJECTS:
// ========================================
/*
1. ADD DEPENDENCIES to pubspec.yaml:
   - firebase_core: ^4.1.1
   - firebase_messaging: ^16.0.2
   - flutter_local_notifications: ^19.4.2

2. ADD FIREBASE CONFIGURATION:
   - Add google-services.json to android/app/
   - Add GoogleService-Info.plist to ios/Runner/
   - Configure firebase_options.dart

3. ADD ANDROID PERMISSIONS to android/app/src/main/AndroidManifest.xml:
   Add these permissions inside <manifest> tag:
   
   <!-- Internet permission for FCM -->
   <uses-permission android:name="android.permission.INTERNET" />
   
   <!-- Notification permissions -->
   <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
   <uses-permission android:name="android.permission.WAKE_LOCK" />
   <uses-permission android:name="android.permission.VIBRATE" />
   
   <!-- Optional: For high priority notifications -->
   <uses-permission android:name="android.permission.USE_FULL_SCREEN_INTENT" />
   
   Add this service inside <application> tag:
   
   <!-- Firebase Cloud Messaging Service -->
   <service
       android:name="io.flutter.plugins.firebase.messaging.FlutterFirebaseMessagingService"
       android:exported="false">
       <intent-filter>
           <action android:name="com.google.firebase.MESSAGING_EVENT" />
       </intent-filter>
   </service>

4. ENABLE CORE LIBRARY DESUGARING in android/app/build.gradle.kts:
   Add this to compileOptions:
   isCoreLibraryDesugaringEnabled = true
   
   Add this to dependencies:
   coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")

5. COPY THIS FILE to your project as notification_service.dart

6. IMPORT AND USE in main.dart:
   import 'notification_service.dart';

7. ADD TO main() function:
   - Call initializeNotifications()
   - Call setupForegroundListeners()
   - Call getFCMToken()

8. ADD TO YOUR UI:
   - Use NotificationTestWidget for testing
   - Or integrate the functions into your existing UI

9. TEST:
   - Run flutter pub get
   - Run the app
   - Test local notifications
   - Test FCM notifications via Firebase Console
*/
