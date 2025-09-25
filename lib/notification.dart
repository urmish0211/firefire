// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:firefire/main.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// class Notificationscreen extends StatefulWidget {
//   const Notificationscreen({super.key});

//   @override
//   State<Notificationscreen> createState() => _NotificationscreenState();
// }

// class _NotificationscreenState extends State<Notificationscreen> {
//   String? _messageTitle;
//   String? _messageBody;

//   @override
//   void initState() {
//     super.initState();
//     _initFCM();
//   }

//   void _initFCM() async {
//     String? token = await FirebaseMessaging.instance.getToken();
//     print("📱 FCM Token: $token");

//     await FirebaseMessaging.instance.requestPermission();

//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       print("📩 FG Notification: ${message.notification?.title}");

//       setState(() {
//         _messageTitle = message.notification?.title;
//         _messageBody = message.notification?.body;
//       });

//       _showNotification(message);
//     });

//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       print("📲 App Opened from Notification: ${message.notification?.title}");
//     });
//   }

//   void _showNotification(RemoteMessage message) async {
//     const androidDetails = AndroidNotificationDetails(
//       'channel_id',
//       'Basic Notifications',
//       importance: Importance.max,
//       priority: Priority.high,
//     );
//     const notificationDetails = NotificationDetails(android: androidDetails);
//     await notificationsPlugin.show(
//       0,
//       message.notification?.title ?? "No Title",
//       message.notification?.body ?? "No Body",
//       notificationDetails,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Notifications"),
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
//           onPressed: () {
//             if (Navigator.canPop(context)) Navigator.pop(context);
//           },
//         ),
//       ),
//       body: Center(
//         child: _messageTitle != null && _messageBody != null
//             ? Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: Colors.blue.shade50,
//                     border: Border.all(color: Colors.blueAccent),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         _messageTitle!,
//                         style: const TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(_messageBody!, style: const TextStyle(fontSize: 16)),
//                     ],
//                   ),
//                 ),
//               )
//             : const Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     Icons.notifications_on_outlined,
//                     color: Colors.brown,
//                     size: 150,
//                   ),
//                   Text(
//                     'No yet notification',
//                     style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                   ),
//                 ],
//               ),
//       ),
//     );
//   }
// }
