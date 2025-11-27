import 'dart:async';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class ConfigModel {
  late String? token;
  late String? deviceId;

  late AndroidNotificationChannel channel;
  bool isFlutterLocalNotificationsInitialized = false;
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
  late StreamController<String?> selectNotificationStream;

  String baseUrl = "http://trenet.com.vn";
  String url = "http://trenet.com.vn";
  String notificationUrl = "";

  late InAppWebViewController? controller;
  late PlatformJavaScriptReplyProxy? replyProxy;

  bool isOpen = true;

  ConfigModel();
}
