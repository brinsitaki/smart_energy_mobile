import 'package:firebase_core/firebase_core.dart';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:smart_energy/main.dart';

// ======================================================
// BACKGROUND HANDLER
// ======================================================

@pragma('vm:entry-point')
Future<void> handleBackgroundMessage(RemoteMessage message) async {
  await Firebase.initializeApp();

  if (kDebugMode) {
    print("Background notification:");
    print(message.notification?.title);
    print(message.notification?.body);
  }
}

// ======================================================
// SERVICE
// ======================================================

class FirebaseNotification {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  // local notification plugin
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // ======================================================
  // INIT
  // ======================================================

  Future<void> initNotifications() async {
    // request permission
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // background handler
    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);

    // get token
    final token = await _firebaseMessaging.getToken();

    if (kDebugMode) {
      print("FCM TOKEN:");
      print(token);
    }

    // save token to firestore
    if (token != null) {
      await FirebaseFirestore.instance.collection("users").doc("user1").set({
        "fcmToken": token,
      });
    }

    // android notification channel
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _localNotifications.initialize(settings);

    // foreground notifications
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print("Foreground notification");
      }

      showLocalNotification(message);
    });

    // app opened from notification
    FirebaseMessaging.onMessageOpenedApp.listen(handleMessage);

    // terminated state
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();

    handleMessage(initialMessage);
  }

  // ======================================================
  // LOCAL NOTIFICATION
  // ======================================================

  Future<void> showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'energy_channel',

          'Energy Alerts',

          channelDescription: 'Smart Energy Notifications',

          importance: Importance.max,

          priority: Priority.high,
        );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _localNotifications.show(
      0,

      message.notification?.title,

      message.notification?.body,

      details,
    );
  }

  // ======================================================
  // HANDLE NAVIGATION
  // ======================================================

  void handleMessage(RemoteMessage? message) {
    if (message == null) return;

    navigatorKey.currentState?.pushNamed(
      '/notification_screen',

      arguments: message,
    );
  }
}
