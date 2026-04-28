import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class FirebaseMessagingRepository {
  FirebaseMessaging? get _instance => defaultTargetPlatform == TargetPlatform.linux ? null : FirebaseMessaging.instance;

  Future<String?> getToken({String? vapidKey}) async {
    return _instance?.getToken();
  }

  Future<NotificationSettings?> requestPermission() async {
    return _instance?.requestPermission();
  }

  Future<RemoteMessage?>? getInitialMessage() {
    return _instance?.getInitialMessage();
  }

  Stream<String>? get onTokenRefresh {
    return _instance?.onTokenRefresh;
  }

  Stream<RemoteMessage>? get onMessage {
    return FirebaseMessaging.onMessage;
  }
  
  Stream<RemoteMessage>? get onMessageOpenedApp {
    return FirebaseMessaging.onMessageOpenedApp;
  }
}
