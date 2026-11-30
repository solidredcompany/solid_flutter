import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:solid_flutter/solid_flutter.dart';

/// Base class for Firebase Cloud Messaging (FCM).
abstract class BaseNotificationService {
  final _log = getLogger('BaseNotificationService');

  /// An instance of [FirebaseMessaging].
  ///
  /// This should be null on unsupported platforms.
  FirebaseMessagingRepository get firebaseMessaging;

  String? get vapidKey;

  bool _setUpDone = false;

  bool _tokenSetUpDone = false;

  /// Handle messages when the app is in the foreground.
  ///
  /// By default, this function does nothing.
  void onForegroundMessage(RemoteMessage message) {}

  /// Get the latest token, and listen for changes to it.
  ///
  /// This function should be called on each app start, but after the user has
  /// been signed in (if [saveNotificationToken] requires the user to be
  /// authenticated).
  ///
  /// This function does not have to run before any other functions in this
  /// service. It only sets up the token management and foreground notification
  /// handling.
  ///
  /// On web, browsers only allow notification permission to be requested from
  /// a user gesture. If permission has not been granted yet, nothing is set up
  /// until [requestPermission] is called.
  Future<void> setUp() async {
    _log.i('Setting up FCM');

    if (_setUpDone) return;

    _setUpDone = true;

    if (kIsWeb && await authorizationStatus != AuthorizationStatus.authorized) {
      _log.i('Notification permission has not been granted. Waiting for requestPermission to be called.');
      return;
    }

    await _setUpToken();
  }

  /// The current notification permission status.
  ///
  /// Returns null on unsupported platforms, or if the status could not be
  /// retrieved.
  Future<AuthorizationStatus?> get authorizationStatus async {
    try {
      return (await firebaseMessaging.getNotificationSettings())?.authorizationStatus;
    } catch (e) {
      _log.w('Notification settings could not be retrieved', error: e, stackTrace: StackTrace.current);
      return null;
    }
  }

  /// Request notification permission, and finish setting up FCM if it was
  /// granted and [setUp] has been called.
  ///
  /// On web, this must be called from a user gesture, such as a button press.
  Future<AuthorizationStatus?> requestPermission() async {
    AuthorizationStatus? status;
    try {
      status = (await firebaseMessaging.requestPermission())?.authorizationStatus;
    } catch (e) {
      _log.w('Notification permission could not be requested', error: e, stackTrace: StackTrace.current);
      return null;
    }

    if (_setUpDone && (status == AuthorizationStatus.authorized || status == AuthorizationStatus.provisional)) {
      await _setUpToken();
    }

    return status;
  }

  Future<void> _setUpToken() async {
    if (_tokenSetUpDone) return;

    _tokenSetUpDone = true;

    String? token;
    try {
      token = await firebaseMessaging.getToken(
        vapidKey: vapidKey,
      );
    } catch (e) {
      if (e is FirebaseException && e.code == 'permission-blocked') {
        _log.i('Notification permission was blocked by the user.');
        return;
      }

      _log.w('Notification token could not be retrieved', error: e, stackTrace: StackTrace.current);
    }

    _log.d('FCM Token: $token');

    try {
      await firebaseMessaging.requestPermission();
    } catch (e) {
      // This will fail if another request is already in progress.
      // This seems to be safe to ignore.
    }

    if (token != null) {
      await saveNotificationToken(token);
    }

    firebaseMessaging.onTokenRefresh?.listen((token) async {
      await saveNotificationToken(token);
    });

    firebaseMessaging.onMessage?.listen((message) async {
      onForegroundMessage(message);
    });
  }

  /// Handle initial notification and listen for future ones that open the app.
  Future<void> onAppStarted() async {
    final message = await firebaseMessaging.getInitialMessage();

    if (message != null) {
      handleMessage(message);
    }

    firebaseMessaging.onMessageOpenedApp?.listen((message) {
      handleMessage(message);
    });
  }

  /// Handle a message when the app is opened from a notification, either from
  /// a terminated state or from the background.
  Future<void> handleMessage(RemoteMessage message);

  /// Upload the notification token to the server.
  Future<void> saveNotificationToken(String token);
}
