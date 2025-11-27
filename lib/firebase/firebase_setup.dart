import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:trenet/controllers/config.dart';
import 'package:trenet/firebase_options.dart';
import 'package:trenet/models/config_model.dart';
import 'package:trenet/models/data_value.dart';
import 'package:trenet/notification/notification_setup.dart';

class FirebaseSetup {
  static Future<void> configFirebase() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    await FirebaseMessaging.instance.requestPermission(provisional: true);

    await _initFirebaseMessagingToken();

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessage.listen(_firebaseMessagingListenHandler);
    FirebaseMessaging.onMessageOpenedApp.listen(_firebaseMessagingOpenHandler);
  }

  static Future<void> setupInteractedMessage() async {
    if (Firebase.apps.isEmpty == false) {
      Timer(
        Duration(seconds: 1),
        () async {
          var message = await FirebaseMessaging.instance.getInitialMessage();
          if (message != null) {
            await _firebaseMessagingOpenHandler(message);
          }
        },
      );
    } else {
      await setupInteractedMessage();
    }
  }

  static Future<void> _initFirebaseMessagingToken() async {
    GetIt getIt = GetIt.instance;
    var config = getIt.get<ConfigModel>();

    if (defaultTargetPlatform == TargetPlatform.android) {
      config.token = await FirebaseMessaging.instance.getToken();
    } else {
      var index = 0;
      String? apnsToken;
      while (apnsToken == null && index < 3) {
        apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        if (apnsToken == null) {
          await Future<void>.delayed(
            const Duration(
              seconds: 1,
            ),
          );
        }

        index++;
      }

      if (apnsToken != null) {
        config.token = await FirebaseMessaging.instance.getToken();
      }
    }
  }

  static Future<void> _firebaseMessagingBackgroundHandler(
      RemoteMessage message) async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    NotificationSetup.showBackgroundFlutterNotification(message);
  }

  static Future<void> _firebaseMessagingListenHandler(
      RemoteMessage message) async {
    NotificationSetup.showFlutterNotification(message);
  }

  static Future<void> _firebaseMessagingOpenHandler(
      RemoteMessage message) async {
    var url = DataValue.fromJson(message.data).value;
    if (url != "") {
      GetIt getIt = GetIt.instance;
      var config = getIt.get<ConfigModel>();

      if (config.isOpen == true) {
        await config.controller?.loadUrl(
          urlRequest: URLRequest(
            url: WebUri(url),
          ),
        );
      } else {
        config.notificationUrl = url;
      }
    }
  }

  // ignore: unused_element
  static Future<void> _cancelNotifications() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    Timer(
      Duration(
        seconds: 1,
      ),
      () async {
        var flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

        var activeNotifications =
            await flutterLocalNotificationsPlugin.getActiveNotifications();

        for (var notification in activeNotifications) {
          var id = notification.id!;

          if (notification.title == null || notification.id != 0) {
            await flutterLocalNotificationsPlugin.cancel(--id,
                tag: notification.tag);
          }
        }
      },
    );
  }

  // ignore: unused_element
  static Future<void> _refreshFirebaseMessagingToken() async {
    GetIt getIt = GetIt.instance;
    var config = getIt.get<ConfigModel>();

    FirebaseMessaging.instance.onTokenRefresh.listen((fcmToken) {
      config.token = fcmToken;
      if (config.controller != null && config.replyProxy != null) {
        var keyValue = Config.getDeviceConnect();
        config.replyProxy!.postMessage(
          WebMessage(
            data: jsonEncode(keyValue),
          ),
        );
      }
    }).onError((err) {});
  }
}
